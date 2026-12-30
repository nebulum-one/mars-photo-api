class Rover < ActiveRecord::Base
  has_many :photos
  has_many :cameras

  # Sol of the last contact, for missions that have ended
  FINAL_SOLS = { "Spirit" => 2210, "Opportunity" => 5111 }.freeze

  def final_sol
    FINAL_SOLS[name]
  end

  def max_sol
    photos.maximum :sol
  end

  def max_date
    photos.maximum :earth_date
  end

  def total_photos
    photos.count
  end

  def photo_manifest
    PhotoManifest.new(self)
  end

  def active?
    status == "active"
  end
end
