require "rails_helper"

# SPEC §8 Player screen, Top row: in landscape during play "Room CODE" and the
# settings button sit at the top of the scores column, the board keeping its
# top, the deck line at the column's foot, at 667x375 with 8 players and 18 cards.
RSpec.describe "Player screen top row during play, landscape", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 667, 375

  it "sits at the top of the scores column in every play state, the deck line last in it" do
    play_states.each do |name|
      play_state!(name)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-card-id]", count: 18)
      expect_top_row(name, right: 8)
      scores = rect("[data-scoreboard]")
      expect(rect("[data-board]")["top"]).to be <= 24
      expect(room_rect["left"]).to be >= scores["left"] - 1
      expect(settings_rect["bottom"]).to be <= scores["top"]
      deck = visible_deck_line
      expect(deck["left"]).to be >= scores["left"] - 1
      expect(deck["top"]).to be >= scores["bottom"]
      expect(lowest_bottom(left: scores["left"], right: scores["right"])).to be_within(1).of(deck["bottom"])
      expect(board_overflow).to eq([0, 0])
      expect_card_size_unchanged(name)
    end
    visit game_controller_path(game.code)
    expect_menu_below("play")
  end
end
