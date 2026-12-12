require "rails_helper"

# DESIGN v24, Settings button placement: on the player screen on a computer the
# open menu sits 8px under the top row's button, right-aligned to it: 16px from
# the right and 56px down during play, 32px from the right and 60px down while
# waiting and at game over.
RSpec.describe "Settings menu offsets on the player screen, computer", type: :system do
  include_context "player screen theme"
  include_context "player screen with 8 players and 18 cards", 1024, 640

  it "opens 16px from the right and 56px down during play" do
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-card-id]", count: 18)
    expect_menu_offsets("play", right: 16, top: 56)
  end

  it "opens 32px from the right and 60px down while waiting and at game over" do
    waiting!
    visit game_controller_path(game.code)
    expect(page).to have_content("You're in")
    expect_menu_offsets("waiting", right: 32, top: 60)

    game_over!
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-rank]")
    expect_menu_offsets("game over", right: 32, top: 60)
  end
end
