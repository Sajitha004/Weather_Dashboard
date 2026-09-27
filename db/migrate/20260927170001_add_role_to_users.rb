# Adds the role used for role-based access control: 0 = viewer (default), 1 = admin.
class AddRoleToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :role, :integer, null: false, default: 0
  end
end
