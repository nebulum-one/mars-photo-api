class CuriosityScraper
  require "open-uri"
  require "json"
  BASE_URL = "https://mars.nasa.gov/api/v1/raw_image_items/"
  PAGE_SIZE = 200
  # NASA keeps receiving images for a sol after newer sols appear, so recent sols are re-read
  LOOKBACK_SOLS = 7
  MAX_ATTEMPTS = 3

  attr_reader :rover

  def initialize
    @rover = Rover.find_by(name: "Curiosity")
  end

  def scrape
    puts "🚀 Starting scrape for Curiosity..."
    create_photos
    latest_photo = rover.photos.order(created_at: :desc).first
    if latest_photo
      puts "🛰️ Latest Curiosity photo → Sol #{latest_photo.sol}, Earth date #{latest_photo.created_at}, Camera #{latest_photo.camera.name}"
    end
    puts "✅ Finished scraping Curiosity."
  end

  # Returns the sols that could not be fully loaded
  def backfill(sols)
    sols.reject { |sol| scrape_sol(sol) }
  end

  def latest_sol
    response = fetch_json("#{BASE_URL}?order=sol%20desc&per_page=1&page=0&condition_1=msl:mission")
    response["items"].first["sol"].to_i
  end

  def collect_sols
    begin
      latest_sol_available = latest_sol
      latest_sol_scraped = rover.photos.maximum(:sol).to_i

      puts "📡 Curiosity → Latest sol available: #{latest_sol_available}, last scraped sol: #{latest_sol_scraped}"

      first_sol = [latest_sol_scraped - LOOKBACK_SOLS, 0].max
      sols_to_scrape = (first_sol..latest_sol_available).to_a
      puts "🪐 Scraping sols: #{sols_to_scrape.join(', ')}"

      sols_to_scrape
    rescue StandardError => e
      puts "❌ Error in collect_sols: #{e.message}"
      []
    end
  end

  private

  def create_photos
    failed = backfill(collect_sols)
    puts "⚠️ Curiosity sols not fully loaded: #{failed.join(', ')}" if failed.any?
  end

  def scrape_sol(sol)
    page = 0
    complete = true

    loop do
      response = fetch_json("#{BASE_URL}?order=sol%20desc,instrument_sort%20asc,sample_type_sort%20asc,%20date_taken%20desc&per_page=#{PAGE_SIZE}&page=#{page}&condition_1=msl:mission&condition_2=#{sol}:sol:in")
      puts "🧩 Processing sol #{sol}, page #{page} (#{response['items'].size} items)..."

      response["items"].each do |image|
        next unless image["https_url"]

        # Accept both full and subframe images
        sample_type = image.dig("extended", "sample_type")
        next unless %w[full subframe].include?(sample_type)

        complete = false if create_photo(image) == false
      end

      break unless response["more"]
      page += 1
    end

    complete
  rescue StandardError => e
    puts "Error occurred: #{e.message} for Curiosity sol #{sol}. Skipping."
    false
  end

  def fetch_json(url)
    attempts = 0
    begin
      JSON.parse(URI.open(url).read)
    rescue StandardError
      attempts += 1
      raise if attempts >= MAX_ATTEMPTS
      sleep attempts * 2
      retry
    end
  end

  def create_photo(image)
    sol = image["sol"]
    earth_date = image["date_taken"]
    camera = camera_from_json(image)
    link = image["https_url"]

    if camera.is_a?(String)
      puts "⚠️ Camera not found: #{camera}"
      return
    end

    photo = Photo.find_or_initialize_by(sol: sol, camera: camera, img_src: link, rover: rover)
    if photo.new_record?
      photo.log_and_save_if_new
      puts "🪐 Added → Sol #{sol}, Earth date #{earth_date}, Camera #{camera.name}"
    end
  rescue => e
    puts "❌ Error creating photo for sol #{sol}: #{e.message}"
    false
  end

  def camera_from_json(image)
    camera_name = image["instrument"]
    camera = rover.cameras.find_by(name: camera_name) || rover.cameras.find_by(full_name: camera_name)

    if camera.nil?
      puts "⚙️ Adding new camera: #{camera_name}"
      camera = rover.cameras.create(name: camera_name, full_name: camera_name)
      puts(camera.persisted? ? "✅ Camera added: #{camera_name}" : "❌ Failed to add camera: #{camera_name}")
    end

    camera
  end
end
