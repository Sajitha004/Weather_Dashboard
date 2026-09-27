# The home page: charts and a daily table for one selected location.
# Available to every signed-in user (admins and viewers).
class DashboardController < ApplicationController
  # GET /  or  GET /?location_id=3
  def show
    @locations = Location.order(:name)
    # Use the location chosen in the drop-down, or fall back to the first one.
    @location  = @locations.find_by(id: params[:location_id]) || @locations.first
    @forecasts = @location ? @location.forecasts.window.to_a : []
    @today     = @location&.local_date
  end
end
