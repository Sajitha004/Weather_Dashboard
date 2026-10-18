require "rails_helper"

RSpec.describe Forecast do
  let(:location) do
    Location.create!(name: "Hobart", state: "TAS", latitude: -42.8821, longitude: 147.3272,
                     timezone: "Australia/Hobart")
  end

  def forecast(**attributes)
    location.forecasts.new({ forecast_date: Date.new(2026, 9, 27), fetched_at: Time.current }.merge(attributes))
  end

  it "returns the temperature range as a BigDecimal" do
    range = forecast(temp_min_c: 8.2, temp_max_c: 17.5).range_c
    expect(range).to be_a(BigDecimal)
    expect(range).to eq(BigDecimal("9.3"))
  end

  it "returns nil instead of crashing when a temperature is missing" do
    expect(forecast(temp_min_c: nil, temp_max_c: 17.5).range_c).to be_nil
  end

  it "rejects a minimum above the maximum" do
    expect(forecast(temp_min_c: 20, temp_max_c: 10)).not_to be_valid
  end

  it "rejects humidity above 100 percent" do
    expect(forecast(humidity_pct: 120)).not_to be_valid
  end

  it "builds chart series keyed by date" do
    rows = [ forecast(temp_max_c: 17.5), forecast(forecast_date: Date.new(2026, 9, 28), temp_max_c: nil) ]
    expect(Forecast.series(rows, :temp_max_c)).to eq(Date.new(2026, 9, 27) => 17.5, Date.new(2026, 9, 28) => nil)
  end
end
