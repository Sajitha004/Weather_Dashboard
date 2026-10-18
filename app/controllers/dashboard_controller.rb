# The home page: charts and a daily table for one selected location.
# Available to every signed-in user (admins and viewers).
class DashboardController < ApplicationController
  # GET /  or  GET /?location_id=3
  def show
    @locations = Location.order(:name)
    # Use the location chosen in the drop-down, or fall back to the first one.
    @location  = @locations.find_by(id: params[:location_id]) || @locations.first
    refresh_if_stale(@location) if @location
    @forecasts = @location ? @location.forecasts.window.to_a : []
    @today     = @location&.local_date
  end

  private
    # Downloads fresh weather when the stored data is missing or out of date, so
    # every user (viewers included) sees current data without an administrator
    # pressing Refresh. If Open-Meteo cannot be reached, the page still loads
    # with whatever data is stored, plus a warning message.
    def refresh_if_stale(location)
      return unless location.stale?

      ForecastFetcher.new(location).call
    rescue ForecastFetcher::Error => e
      flash.now[:alert] = "Could not download the latest weather for #{location}: #{e.message}"
    end
end
