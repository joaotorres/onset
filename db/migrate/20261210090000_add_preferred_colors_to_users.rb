# SPEC §4, Account tables and Accounts, Name and colors: the account's preferred player colors, in order
# (ticket 145). Additive only.
class AddPreferredColorsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :preferred_colors, :json, null: false, default: []
  end
end
