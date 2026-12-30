class OpportunitySpiritScraper
  require "open-uri"

  # NASA's Planetary Data System archive. Both missions have ended, so this is a one-time import.
  BASE_URL = "https://planetarydata.jpl.nasa.gov/img/data/mer"
  ROVER_NUMBERS = { "Spirit" => 2, "Opportunity" => 1 }
  # Archive volumes: descent camera, hazcams, microscopic imager, navcam, pancam
  VOLUMES = %w[do ho mo no po]
  CAMERAS = {
    "e" => ["ENTRY", "Entry, Descent, and Landing Camera"],
    "f" => ["FHAZ", "Front Hazard Avoidance Camera"],
    "r" => ["RHAZ", "Rear Hazard Avoidance Camera"],
    "m" => ["MI", "Microscopic Imager"],
    "n" => ["NAVCAM", "Navigation Camera"],
    "p" => ["PANCAM", "Panoramic Camera"]
  }
  # eff = full frame, esf = subframe, edn = downsampled. Thumbnails (eth) and reference pixels (erp) are left out.
  IMAGE_NAME = /\A[12]([efmnpr])(\d{9})(?:eff|esf|edn)\S*\.img\.jpg\z/i
  # The nine digits in a file name are the spacecraft clock, in seconds since this moment
  CLOCK_START = Time.utc(2000, 1, 1, 12)
  MAX_ATTEMPTS = 3

  attr_reader :rover

  def initialize(rover_name)
    @rover = Rover.find_by(name: rover_name)
  end

  def scrape
    puts "🚀 Starting import for #{rover.name}..."
    failed = backfill(0..latest_sol)
    puts "⚠️ #{rover.name} sols not fully loaded: #{failed.join(', ')}" if failed.any?
    puts "✅ Finished importing #{rover.name}."
  end

  def latest_sol
    rover.final_sol
  end

  # Returns the sols that could not be fully loaded
  def backfill(sols)
    rover.update(status: "complete")
    volume_sols
    sols.reject { |sol| scrape_sol(sol) }
  end

  private

  def volume_url(volume)
    "#{BASE_URL}/#{rover.name.downcase}/mer#{ROVER_NUMBERS.fetch(rover.name)}#{volume}_0xxx/browse/"
  end

  # Which sols each volume has, so that missing directories are not requested
  def volume_sols
    @volume_sols ||= VOLUMES.map do |volume|
      sols = list(volume_url(volume)).map { |entry| entry[/\Asol(\d+)\/\z/, 1] }.compact.map(&:to_i)
      [volume, sols.to_set]
    end.to_h
  end

  def scrape_sol(sol)
    complete = true

    volume_sols.each do |volume, sols|
      next unless sols.include?(sol)

      directory = "#{volume_url(volume)}sol#{sol.to_s.rjust(4, '0')}/edr/"
      images = latest_versions(list(directory))
      puts "🧩 Processing sol #{sol}, volume #{volume} (#{images.size} images)..."

      images.each do |file|
        complete = false if create_photo(sol, directory, file) == false
      end
    end

    complete
  rescue StandardError => e
    puts "Error occurred: #{e.message} for #{rover.name} sol #{sol}. Skipping."
    false
  end

  # The character before ".img.jpg" is the product version; only the newest one is kept
  def latest_versions(files)
    files.grep(IMAGE_NAME)
      .group_by { |file| file[0...-9].downcase }
      .values
      .map { |versions| versions.max_by { |file| file[-9].downcase } }
  end

  def list(url)
    fetch(url).scan(/href="([^"?\/][^"]*)"/).flatten.uniq
  rescue OpenURI::HTTPError => e
    raise unless e.io.status.first == "404"
    []
  end

  def fetch(url)
    attempts = 0
    begin
      URI.open(url).read
    rescue StandardError
      attempts += 1
      raise if attempts >= MAX_ATTEMPTS
      sleep attempts * 2
      retry
    end
  end

  def create_photo(sol, directory, file)
    code, clock = file.match(IMAGE_NAME).captures
    camera_name, full_name = CAMERAS.fetch(code.downcase)
    camera = rover.cameras.find_by(name: camera_name) || rover.cameras.create(name: camera_name, full_name: full_name)

    photo = Photo.find_or_initialize_by(sol: sol, camera: camera, img_src: "#{directory}#{file}", rover: rover)
    if photo.new_record?
      photo.log_and_save_if_new
      # Replaces the date Photo estimates from the sol with the date the image was taken
      photo.update_column(:earth_date, (CLOCK_START + clock.to_i).to_date) if photo.persisted?
    end
  rescue => e
    puts "❌ Error creating photo for sol #{sol}: #{e.message}"
    false
  end
end
