require "rails_helper"

RSpec.describe ForecastFetcher do
  # A fake HTTP response. Data.define creates a small immutable value class.
  FakeResponse = Data.define(:code, :body)

  let(:location) do
    Location.create!(name: "Perth", state: "WA", latitude: -31.9523, longitude: 115.8613,
                     timezone: "Australia/Perth")
  end

  # Two days of data in Open-Meteo's JSON format. Day 1 has one missing (null)
  # humidity reading and day 2 has no minimum temperature.
  let(:payload) do
    hours = %w[2026-09-27 2026-09-28].flat_map { |day| (0..23).map { |h| format("%sT%02d:00", day, h) } }
    humidity = Array.new(24) { 70 } + Array.new(24) { 50 }
    humidity[5] = nil
    {
      daily: { time: %w[2026-09-27 2026-09-28], temperature_2m_min: [ 12.3, nil ],
               temperature_2m_max: [ 24.1, 22.0 ], precipitation_sum: [ 0.0, 3.4 ] },
      hourly: { time: hours, relative_humidity_2m: humidity }
    }
  end

  # Returns a client lambda that always answers with the given status and body.
  def client_returning(code, body)
    ->(_uri) { FakeResponse.new(code: code, body: body) }
  end

  it "saves one forecast per day with the daily mean humidity" do
    fetcher = described_class.new(location, client: client_returning("200", payload.to_json), pause: 0)

    expect { fetcher.call }.to change(Forecast, :count).by(2)

    first, second = location.forecasts.to_a
    expect(first.temp_max_c).to eq(BigDecimal("24.1"))
    expect(first.humidity_pct).to eq(70)   # the null reading is skipped, not counted as 0
    expect(second.temp_min_c).to be_nil    # a missing value is stored as NULL
    expect(second.rainfall_mm).to eq(BigDecimal("3.4"))
  end

  it "updates existing days instead of duplicating them" do
    fetcher = described_class.new(location, client: client_returning("200", payload.to_json), pause: 0)
    fetcher.call

    expect { fetcher.call }.not_to change(Forecast, :count)
  end

  it "retries a timeout and then succeeds" do
    calls = 0
    flaky = lambda do |_uri|
      calls += 1
      raise Net::ReadTimeout if calls < 3

      FakeResponse.new(code: "200", body: payload.to_json)
    end

    described_class.new(location, client: flaky, pause: 0).call
    expect(calls).to eq(3)
  end

  it "gives up after three failed attempts" do
    fetcher = described_class.new(location, client: client_returning("503", ""), pause: 0)

    expect { fetcher.call }.to raise_error(ForecastFetcher::UnavailableError, /after 3 attempts/)
  end

  it "reports the reason when Open-Meteo rejects the request" do
    body = { error: true, reason: "Latitude must be in range of -90 to 90°." }.to_json
    fetcher = described_class.new(location, client: client_returning("400", body), pause: 0)

    expect { fetcher.call }.to raise_error(ForecastFetcher::ResponseError, /Latitude must be/)
  end

  it "publishes a refresh event that subscribers can react to" do
    events = []
    callback = ->(event) { events << event.payload }
    fetcher = described_class.new(location, client: client_returning("200", payload.to_json), pause: 0)

    ActiveSupport::Notifications.subscribed(callback, "refresh.forecast_fetcher") { fetcher.call }

    expect(events).to eq([ { location: "Perth, WA", days: 2 } ])
  end
end
