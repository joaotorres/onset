# SPEC §4, Account tables and Game: the start of the current game and one logged-in player's result in a
# finished game (ticket 134). Additive only.
class CreateGameResults < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :started_at, :datetime

    create_table :game_results do |t|
      t.references :user, null: false, foreign_key: true, index: true
      t.string :mode, null: false
      t.boolean :hide_scores, null: false, default: false
      t.boolean :deck_levels, null: false, default: false
      t.integer :player_count, null: false
      t.integer :bot_count, null: false, default: 0
      t.integer :sets_found, null: false, default: 0
      t.boolean :won, null: false, default: false
      t.boolean :tied, null: false, default: false
      t.integer :fastest_claim_ms
      t.datetime :finished_at, null: false
      t.timestamps
    end
  end
end
