require "rails_helper"

# SPEC §8 Player screen, Top row: on a computer on Waiting and Game over "Room
# CODE" and the settings button sit at the right end of the header, the score
# right after the name, the footer gone, at 1024x640 and 1280x800.
RSpec.describe "Player screen top row, computer", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 1024, 640

  it "sits at the header's right end on the host's Waiting screen with bots, at 1024x640 and 1280x800" do
    host_waiting!
    [[1024, 640], [1280, 800]].each do |width, height|
      resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_content("You're in")
      expect(page).to have_css('[aria-label="Add a bot"]')
      expect_top_row("waiting #{width}", right: 32, size: [40, 32])
      expect_score_after_name("waiting #{width}", truncated: false)
    end
    expect_menu_below("waiting")
  end

  it "sits at the header's right end at Game over" do
    game_over!
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-rank]")
    expect_top_row("game over", right: 32, size: [40, 32])
    expect_score_after_name("game over", truncated: false)
    expect_menu_below("game over")
  end
end
