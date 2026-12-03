class AddDeckLevelsToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :deck_levels, :boolean, default: false, null: false
  end
end
