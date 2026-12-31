class Photo < ActiveRecord::Base
  belongs_to :rover
  belongs_to :camera

  after_create :set_earth_date

  validates :img_src, uniqueness: true

  SECONDS_PER_SOL = 88775.244
  SECONDS_PER_DAY = 86400

  def self.search(params, rover)
    photos = search_by_date params
    if params[:camera]
      if photos.any?
        photos = photos.search_by_camera params, rover
      end
    end
    photos
  end

  def self.search_by_date(params)
    if params[:sol]
      where sol: params[:sol]
    elsif params[:earth_date]
      where earth_date: Date.strptime(params[:earth_date])
    else
      none
    end
  end

  # Documented camera names that NASA's feed splits into several cameras
  CAMERA_GROUPS = {
    "FHAZ" => %w[FHAZ_LEFT_A FHAZ_RIGHT_A FHAZ_LEFT_B FHAZ_RIGHT_B],
    "RHAZ" => %w[RHAZ_LEFT_A RHAZ_RIGHT_A RHAZ_LEFT_B RHAZ_RIGHT_B],
    "NAVCAM" => %w[NAV_LEFT_A NAV_RIGHT_A NAV_LEFT_B NAV_RIGHT_B],
    "MAST" => %w[MAST_LEFT MAST_RIGHT],
    "CHEMCAM" => %w[CHEMCAM_RMI]
  }.freeze

  def self.search_by_camera(params, rover)
    name = params[:camera].upcase
    where camera: rover.cameras.where(name: [name] + CAMERA_GROUPS.fetch(name, []))
  end

  def log
    Rails.logger.info "Photo with id #{id} created from #{rover.name}"
    Rails.logger.info "img_src: #{img_src}, sol: #{sol}, camera: #{camera}"
  end

  def log_and_save_if_new
    if new_record?
      log
      save
    end
  end

  private

  def set_earth_date
    update earth_date: calculate_earth_date
  end

  def calculate_earth_date
    rover.landing_date + earth_days_since_landing
  end

  def earth_days_since_landing
    sol.to_i * SECONDS_PER_SOL / SECONDS_PER_DAY
  end
end
