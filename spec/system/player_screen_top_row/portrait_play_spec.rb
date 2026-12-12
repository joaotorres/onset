require "rails_helper"

# SPEC §8 Player screen, Top row: in portrait during play "Room CODE" and the
# settings button sit in a row under the color strip, above the scoreboard, the
# footer gone, at 375x667 with 8 players and 18 cards. The menu:
# portrait_play_menu_spec.rb.
RSpec.describe "Player screen top row during play, portrait", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 375, 667

  it "sits above the scoreboard in every play state, nothing under SET!'s pill slot, the board as before" do
    play_states.each do |name|
      play_state!(name)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-card-id]", count: 18)
      expect_top_row(name, right: 8)
      expect(settings_rect["bottom"]).to be <= rect("[data-scoreboard]")["top"]
      expect(lowest_bottom).to be <= rect("[data-pill-slot]")["bottom"] + 1
      expect(board_overflow).to eq([0, 0])
      expect_card_size_unchanged(name)
    end
  end
end
