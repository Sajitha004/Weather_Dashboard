require "rails_helper"

RSpec.describe Location do
  def perth(**overrides)
    Location.new({ name: "Perth", state: "WA", latitude: -31.9523, longitude: 115.8613,
                   timezone: "Australia/Perth" }.merge(overrides))
  end

  it "is valid with Australian coordinates" do
    expect(perth).to be_valid
  end

  it "rejects coordinates outside Australia" do
    london = perth(name: "London", latitude: 51.5, longitude: -0.12)
    expect(london).not_to be_valid
    expect(london.errors[:latitude]).to be_present
  end

  it "rejects an unknown state" do
    expect(perth(state: "XX")).not_to be_valid
  end

  it "prints as name and state" do
    expect(perth.to_s).to eq("Perth, WA")
  end

  it "does not allow the same place twice" do
    perth.save!
    expect(perth).not_to be_valid
  end
end
