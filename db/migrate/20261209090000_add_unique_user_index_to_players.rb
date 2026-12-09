# SPEC §4, `Player` (`user_id`): one account is one player in a room (ticket 133). Additive: an index only,
# partial so guests and bots (no user_id) are unconstrained.
class AddUniqueUserIndexToPlayers < ActiveRecord::Migration[8.1]
  def change
    add_index :players, [:game_id, :user_id], unique: true, where: "user_id IS NOT NULL", name: "index_players_on_game_id_and_user_id"
  end
end
