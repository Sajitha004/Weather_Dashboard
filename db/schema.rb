# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_09_27_170003) do
  create_table "forecasts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "fetched_at", null: false
    t.date "forecast_date", null: false
    t.integer "humidity_pct"
    t.integer "location_id", null: false
    t.decimal "rainfall_mm", precision: 6, scale: 1
    t.decimal "temp_max_c", precision: 4, scale: 1
    t.decimal "temp_min_c", precision: 4, scale: 1
    t.datetime "updated_at", null: false
    t.index ["location_id", "forecast_date"], name: "index_forecasts_on_location_id_and_forecast_date", unique: true
    t.index ["location_id"], name: "index_forecasts_on_location_id"
  end

  create_table "locations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "latitude", precision: 8, scale: 4, null: false
    t.decimal "longitude", precision: 8, scale: 4, null: false
    t.string "name", null: false
    t.string "state", limit: 3, null: false
    t.string "timezone", default: "Australia/Perth", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "state"], name: "index_locations_on_name_and_state", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "forecasts", "locations"
  add_foreign_key "sessions", "users"
end
