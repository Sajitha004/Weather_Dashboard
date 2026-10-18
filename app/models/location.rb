# A place in Australia whose weather the dashboard tracks.
class Location < ApplicationRecord
  STATES = %w[ ACT NSW NT QLD SA TAS VIC WA ].freeze
  TIMEZONES = %w[
    Australia/Perth Australia/Darwin Australia/Adelaide Australia/Brisbane
    Australia/Sydney Australia/Melbourne Australia/Hobart
  ].freeze

  # Weather older than this is downloaded again automatically when the dashboard is opened.
  STALE_AFTER = 6.hours

  # One location has many daily forecasts; deleting a location deletes them too.
  has_many :forecasts, -> { order(:forecast_date) }, dependent: :destroy

  validates :name, presence: true, length: { maximum: 60 },
                   uniqueness: { scope: :state, case_sensitive: false }
  validates :state, inclusion: { in: STATES }
  validates :timezone, inclusion: { in: TIMEZONES }
  # Rough bounding box of mainland Australia and Tasmania.
  validates :latitude, numericality: { in: -44..-10 }
  validates :longitude, numericality: { in: 112..154 }

  # "Perth, WA" - Ruby calls to_s whenever an object is interpolated into a string.
  def to_s = "#{name}, #{state}"

  def coordinates = format("%.4f, %.4f", latitude, longitude)

  # Today's date where the location is. Perth is UTC+8, so at 7am in Perth it is
  # still "yesterday" in UTC; comparing against the server date would be wrong.
  def local_date = Time.current.in_time_zone(timezone).to_date

  # The Forecast for today, or nil if the location has not been refreshed yet.
  def today_forecast = forecasts.find_by(forecast_date: local_date)

  # When the data was last downloaded (nil if never).
  def last_refreshed_at = forecasts.maximum(:fetched_at)

  # True when the weather has never been downloaded or is older than STALE_AFTER.
  def stale? = last_refreshed_at.nil? || last_refreshed_at < STALE_AFTER.ago
end
