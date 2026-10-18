# Creates the locations table (one row per tracked Australian place).
class CreateLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :locations do |t|
      t.string :name, null: false
      t.string :state, null: false, limit: 3
      t.decimal :latitude, precision: 8, scale: 4, null: false
      t.decimal :longitude, precision: 8, scale: 4, null: false
      t.string :timezone, null: false, default: "Australia/Perth"
      t.timestamps
    end
    add_index :locations, [ :name, :state ], unique: true
  end
end
