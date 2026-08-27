require "rails_helper"

RSpec.describe "environment" do
  it "runs on the expected Ruby version" do
    expect(RUBY_VERSION).to start_with("4.0")
  end
end
