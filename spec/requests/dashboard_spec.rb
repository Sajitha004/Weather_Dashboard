require "rails_helper"

# Checks that the dashboard downloads missing or out-of-date weather by itself.
# ForecastFetcher is replaced by a test double, so no real request is sent.
RSpec.describe "Dashboard", type: :request do
  let(:password) { "Password123!" }
  let(:viewer) { User.create!(email_address: "viewer@weather.test", password: password) }
  let!(:location) do
    Location.create!(name: "Perth", state: "WA", latitude: -31.9523, longitude: 115.8613,
                     timezone: "Australia/Perth")
  end
  let(:fetcher) { instance_double(ForecastFetcher, call: []) }

  before do
    post session_path, params: { email_address: viewer.email_address, password: password }
    allow(ForecastFetcher).to receive(:new).and_return(fetcher)
  end

  it "downloads the weather for a location that has never been refreshed" do
    get root_path

    expect(response).to have_http_status(:ok)
    expect(fetcher).to have_received(:call)
  end

  it "does not download again while the stored weather is recent" do
    location.forecasts.create!(forecast_date: location.local_date, fetched_at: 1.hour.ago)

    get root_path

    expect(fetcher).not_to have_received(:call)
  end

  it "still shows the page with a warning when Open-Meteo cannot be reached" do
    allow(fetcher).to receive(:call).and_raise(ForecastFetcher::UnavailableError, "offline")

    get root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Could not download the latest weather")
  end
end
