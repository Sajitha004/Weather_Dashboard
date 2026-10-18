# Creates the forecasts table (one row per location per day).
class CreateForecasts < ActiveRecord::Migration[8.1]
  def change
    create_table :forecasts do |t|
      t.references :location, null: false, foreign_key: true
      t.date :forecast_date, null: false
      t.decimal :temp_min_c, precision: 4, scale: 1
      t.decimal :temp_max_c, precision: 4, scale: 1
      t.decimal :rainfall_mm, precision: 6, scale: 1
      t.integer :humidity_pct
      t.datetime :fetched_at, null: false
      t.timestamps
    end
    # A location can have only one forecast per day.
    add_index :forecasts, [ :location_id, :forecast_date ], unique: true
  end
end
