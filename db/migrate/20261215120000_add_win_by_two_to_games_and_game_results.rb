# SPEC Win by 2 and §4 (ticket 242): the room's option and the stats row's copy of it. Additive only.
class AddWinByTwoToGamesAndGameResults < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :win_by_two, :boolean, default: false, null: false
    add_column :game_results, :win_by_two, :boolean, default: false, null: false
  end
end
