class PerseveranceScraper
  require "open-uri"
  require "json"
  BASE_URL = "https://mars.nasa.gov/rss/api/?feed=raw_images&category=mars2020&feedtype=json"
  # NASA keeps receiving images for a sol after newer sols appear, so recent sols are re-read
  LOOKBACK_SOLS = 7
  MAX_ATTEMPTS = 3

  attr_reader :rover
  def initialize
    @rover = Rover.find_by(name: "Perseverance")
  end

  def scrape
    puts "🚀 Starting scrape for Perseverance..."
    create_photos
    puts "✅ Finished scraping Perseverance."
  end

  # Returns the sols that could not be fully loaded
  def backfill(sols)
    sols.reject { |sol| scrape_sol(sol) }
  end

  def latest_sol
    fetch_json("#{BASE_URL}&latest=true")["latest_sol"].to_i
  end

  def collect_sols
    begin
      latest_sol_available = latest_sol
      latest_sol_scraped = rover.photos.maximum(:sol).to_i

      puts "📡 Latest sol available: #{latest_sol_available}, last scraped sol: #{latest_sol_scraped}"

      first_sol = [latest_sol_scraped - LOOKBACK_SOLS, 0].max
      sols_to_scrape = (first_sol..latest_sol_available).to_a
      puts "🪐 Scraping sols: #{sols_to_scrape.join(', ')}"

      sols_to_scrape
    rescue StandardError => e
      puts "❌ Error fetching sol info: #{e.message}"
      []
    end
  end

  private

  def create_photos
    failed = backfill(collect_sols)
    puts "⚠️ Perseverance sols not fully loaded: #{failed.join(', ')}" if failed.any?
  end

  def scrape_sol(sol)
    data = fetch_json("#{BASE_URL}&sol=#{sol}")
    puts "🧩 Processing sol #{sol} (#{data['images'].size} images)..."

    complete = true
    data['images'].each do |image|
      next unless image['sample_type'] == 'Full'
      complete = false if create_photo(image) == false
    end

    complete
  rescue StandardError => e
    puts "Error occurred: #{e.message} for Perseverance sol #{sol}. Skipping."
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
    sol = image['sol']
    earth_date = image['date_taken_utc']
    camera = camera_from_json(image)
    link = image.dig('image_files', 'large')

    if camera.is_a?(String)
      puts "⚠️ Camera not found: #{camera}"
      return
    end

    photo = Photo.find_or_initialize_by(sol: sol, camera: camera, img_src: link, rover: rover)
    if photo.new_record?
      photo.log_and_save_if_new
      puts "🪐 Added new photo → Sol #{sol}, Earth date #{earth_date}, Camera #{camera.name}"
    end
  rescue => e
    puts "❌ Error creating photo for sol #{sol}: #{e.message}"
    false
  end

  def camera_from_json(image)
    camera_name = image.dig('camera', 'instrument')
    camera = rover.cameras.find_by(name: camera_name) || rover.cameras.find_by(full_name: camera_name)

    if camera.nil?
      puts "⚙️ Adding new camera to database: #{camera_name}"
      camera = rover.cameras.create(name: camera_name, full_name: camera_name)

      if camera.persisted?
        puts "✅ Camera added: #{camera_name}"
      else
        puts "❌ Failed to add camera: #{camera_name}"
      end
    end

    camera
  end
end
