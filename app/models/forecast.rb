# One day of weather for one location, as downloaded from Open-Meteo.
#
# Temperatures and rainfall are DECIMAL columns, so Rails returns them as
# BigDecimal (exact base-10 numbers) instead of Float (binary approximations).
class Forecast < ApplicationRecord
  belongs_to :location

  validates :forecast_date, presence: true, uniqueness: { scope: :location_id }
  validates :humidity_pct, numericality: { only_integer: true, in: 0..100 }, allow_nil: true
  validates :rainfall_mm, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :minimum_not_above_maximum

  # Forecasts from `from` onwards (default: the last 7 days plus the forecast horizon).
  scope :window, ->(from: Date.current - 7) { where(forecast_date: from..).order(:forecast_date) }

  # Daily temperature range in degrees C. Open-Meteo can send null for a value it
  # does not have, so either temperature may be nil. Without the guard clause this
  # method would crash at run time with NoMethodError or TypeError.
  def range_c
    return nil if temp_min_c.nil? || temp_max_c.nil?

    temp_max_c - temp_min_c
  end

  # Converts forecasts into { date => number } pairs for a Chartkick chart.
  # `attribute` is a Symbol naming a column, e.g. :temp_max_c. `&.` (safe
  # navigation) calls to_f only when the value is not nil.
  def self.series(forecasts, attribute)
    forecasts.to_h { |forecast| [ forecast.forecast_date, forecast.public_send(attribute)&.to_f ] }
  end

  private
    # Custom validation: a day's minimum cannot be higher than its maximum.
    def minimum_not_above_maximum
      return if temp_min_c.nil? || temp_max_c.nil? || temp_min_c <= temp_max_c

      errors.add(:temp_min_c, "cannot be higher than the maximum temperature")
    end
end
