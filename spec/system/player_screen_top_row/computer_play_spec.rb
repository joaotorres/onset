require "rails_helper"

# SPEC §8 Player screen, Top row: on a computer during play "Room CODE" and the
# settings button sit at the right end of a row across the top of the screen,
# the deck line the last thing under the board, at 1024x640 and 1280x800.
RSpec.describe "Player screen top row during play, computer", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 1024, 640

  def expect_computer_top_row(name)
    expect_top_row(name, right: 16, size: [40, 32])
    board = rect("[data-board]")
    expect(settings_rect["bottom"]).to be <= rect("[data-scoreboard]")["top"]
    expect(settings_rect["bottom"]).to be <= board["top"]
    expect(lowest_bottom(left: board["left"], right: board["right"])).to be_within(1).of(visible_deck_line["bottom"])
    expect(board_overflow).to eq([0, 0])
  end

  it "sits at the top right in every play state, the board's cards as before" do
    play_states.each do |name|
      play_state!(name)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-card-id]", count: 18)
      expect_computer_top_row(name)
      width, height = card_size
      expect(width).to be_within(3).of(106)
      expect(height).to be_within(3).of(148)
    end
    expect_menu_below("play")
  end

  it "sits at the top right at 1280x800" do
    resize(1280, 800)
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-card-id]", count: 18)
    expect_computer_top_row("idle")
  end
end
