require "rails_helper"

# Checks role-based access control end to end: routing, controller and session.
RSpec.describe "Locations", type: :request do
  let(:password) { "Password123!" }
  let(:admin)  { User.create!(email_address: "admin@weather.test", password: password, role: :admin) }
  let(:viewer) { User.create!(email_address: "viewer@weather.test", password: password) }
  let(:new_location) do
    { location: { name: "Joondalup", state: "WA", latitude: -31.7519, longitude: 115.7697,
                  timezone: "Australia/Perth" } }
  end

  def sign_in(user)
    post session_path, params: { email_address: user.email_address, password: password }
  end

  it "sends visitors who are not signed in to the sign-in page" do
    get locations_path
    expect(response).to redirect_to(new_session_path)
  end

  it "lets a viewer see the list but not add locations" do
    sign_in(viewer)

    get locations_path
    expect(response).to have_http_status(:ok)

    expect { post locations_path, params: new_location }.not_to change(Location, :count)
    expect(response).to redirect_to(root_path)
  end

  it "lets an admin add a location" do
    sign_in(admin)

    expect { post locations_path, params: new_location }.to change(Location, :count).by(1)
    expect(response).to redirect_to(locations_path)
  end
end
