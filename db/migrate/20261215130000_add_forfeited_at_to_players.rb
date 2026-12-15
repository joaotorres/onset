# SPEC Forfeit and §4 `Player` (ticket 246): when a person stopped playing the current game, nil while in play. Additive only.
class AddForfeitedAtToPlayers < ActiveRecord::Migration[8.1]
  def change
    add_column :players, :forfeited_at, :datetime
  end
end
