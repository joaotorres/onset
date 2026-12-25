# SPEC §4 `Game` and TV screen > Who hosts it (ticket 268): true in a room created on the TV screen that nobody
# has joined yet, whose first person to join becomes its host. Additive only.
class AddFirstJoinerHostsToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :first_joiner_hosts, :boolean, default: false, null: false
  end
end
