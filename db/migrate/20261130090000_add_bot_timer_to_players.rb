class AddBotTimerToPlayers < ActiveRecord::Migration[8.1]
  def change
    # A bot's draw count (SPEC §4, `Player`): BotMoveJob acts only for the latest draw. Always 0 for a person.
    add_column :players, :bot_timer, :integer, default: 0, null: false
  end
end
