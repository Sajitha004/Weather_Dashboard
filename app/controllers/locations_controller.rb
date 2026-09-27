# Manages locations. Everyone can see the list; only administrators can add,
# edit, delete or refresh locations.
class LocationsController < ApplicationController
  before_action :require_admin, except: :index
  before_action :set_location, only: %i[ edit update destroy refresh ]

  # GET /locations
  def index
    @locations = Location.order(:state, :name)
  end

  # GET /locations/new
  def new
    @location = Location.new(state: "WA", timezone: "Australia/Perth")
  end

  # POST /locations
  def create
    @location = Location.new(location_params)
    if @location.save
      redirect_to locations_path, notice: "#{@location} was added. Use Refresh to download its weather."
    else
      render :new, status: :unprocessable_content   # re-show the form with error messages
    end
  end

  # GET /locations/:id/edit
  def edit
  end

  # PATCH /locations/:id
  def update
    if @location.update(location_params)
      redirect_to locations_path, notice: "#{@location} was updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /locations/:id
  def destroy
    @location.destroy!
    redirect_to locations_path, notice: "#{@location} was removed.", status: :see_other
  end

  # POST /locations/:id/refresh - download fresh data for one location.
  def refresh
    forecasts = ForecastFetcher.new(@location).call
    redirect_to root_path(location_id: @location), notice: "#{@location}: #{forecasts.size} days updated from Open-Meteo."
  rescue ForecastFetcher::Error => e   # method-level rescue: no begin/end needed
    redirect_to root_path(location_id: @location), alert: "Could not refresh #{@location}: #{e.message}"
  end

  # POST /locations/refresh_all - refresh every location concurrently.
  def refresh_all
    results  = ForecastFetcher.refresh_all
    failures = results.select { |_location, result| result.is_a?(ForecastFetcher::Error) }

    if failures.empty?
      redirect_to locations_path, notice: "All #{results.size} locations refreshed."
    else
      redirect_to locations_path, alert: "Refresh failed for: #{failures.keys.join(", ")}"
    end
  end

  private
    def set_location
      @location = Location.find(params[:id])
    end

    # Strong parameters: only these fields may be set from a submitted form.
    def location_params
      params.expect(location: [ :name, :state, :latitude, :longitude, :timezone ])
    end
end
