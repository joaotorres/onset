# SPEC §4 `Game` and §10 Animations keep their clock (ticket 191): when the cards in `last_dealt`
# were dealt, so the arrival outline runs from that moment on every redraw. Additive only.
class AddLastDealtAtToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :last_dealt_at, :datetime
  end
end
