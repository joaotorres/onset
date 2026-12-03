class AddHideScoresToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :hide_scores, :boolean, default: false, null: false
  end
end
