# Seed data for the Weather Dashboard. Run with: bin/rails db:seed
# The script is idempotent: running it twice does not create duplicates,
# because find_or_create_by! only inserts rows that are missing.

DEMO_PASSWORD = "Password123!" # demo accounts only - never reuse in production

{ "admin@weather.test" => :admin, "viewer@weather.test" => :viewer }.each do |email, role|
  User.find_or_create_by!(email_address: email) do |user|
    user.password = DEMO_PASSWORD
    user.role = role
  end
end

# The eight capital cities plus ECU's Joondalup campus.
[
  { name: "Perth",         state: "WA",  latitude: -31.9523, longitude: 115.8613, timezone: "Australia/Perth" },
  { name: "Joondalup",     state: "WA",  latitude: -31.7519, longitude: 115.7697, timezone: "Australia/Perth" },
  { name: "Darwin",        state: "NT",  latitude: -12.4634, longitude: 130.8456, timezone: "Australia/Darwin" },
  { name: "Adelaide",      state: "SA",  latitude: -34.9285, longitude: 138.6007, timezone: "Australia/Adelaide" },
  { name: "Brisbane",      state: "QLD", latitude: -27.4698, longitude: 153.0251, timezone: "Australia/Brisbane" },
  { name: "Sydney",        state: "NSW", latitude: -33.8688, longitude: 151.2093, timezone: "Australia/Sydney" },
  { name: "Canberra",      state: "ACT", latitude: -35.2809, longitude: 149.1300, timezone: "Australia/Sydney" },
  { name: "Melbourne",     state: "VIC", latitude: -37.8136, longitude: 144.9631, timezone: "Australia/Melbourne" },
  { name: "Hobart",        state: "TAS", latitude: -42.8821, longitude: 147.3272, timezone: "Australia/Hobart" }
].each do |attributes|
  Location.find_or_create_by!(name: attributes[:name], state: attributes[:state]) do |location|
    location.assign_attributes(attributes)
  end
end

puts "Seeded #{User.count} users and #{Location.count} locations."
puts "Next: bin/rails forecasts:refresh  (downloads the weather from Open-Meteo)"
