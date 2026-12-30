namespace :rovers do
  desc "Fetch latest Mars Rover images from NASA"
  task fetch_latest: :environment do
    puts "🚀 Starting Rover scrape..."
    PerseveranceScraper.new.scrape
    puts "✅ Perseverance scrape complete."

    CuriosityScraper.new.scrape
    puts "✅ Curiosity scrape complete."

    # Optional: Include older rovers if desired
    # OpportunitySpiritScraper.new("Opportunity").scrape
    # OpportunitySpiritScraper.new("Spirit").scrape

    puts "🪐 All scrapers finished."
  end

  desc "Fill missing photos: ROVER=curiosity|perseverance, optional FROM and TO sols"
  task backfill: :environment do
    scrapers = { "curiosity" => CuriosityScraper, "perseverance" => PerseveranceScraper }
    scraper = scrapers.fetch(ENV.fetch("ROVER").downcase).new

    from = ENV.fetch("FROM", 0).to_i
    to = ENV.fetch("TO") { scraper.latest_sol }.to_i
    failed = scraper.backfill(from..to)

    puts "🪐 Backfill of sols #{from}-#{to} finished."
    puts "⚠️ Sols not fully loaded: #{failed.join(', ')}" if failed.any?
  end
end
