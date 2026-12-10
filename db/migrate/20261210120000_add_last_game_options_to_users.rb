# SPEC §4, Account tables and Accounts, Last game options: the options of the last room the User started
# (ticket 195). Additive only.
class AddLastGameOptionsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :last_game_options, :json, null: false, default: {}
  end
end
