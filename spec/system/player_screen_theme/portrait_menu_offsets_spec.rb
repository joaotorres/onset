require "rails_helper"

# DESIGN v24, Settings button placement: on the player screen in portrait the
# open menu sits 8px from the right, 8px under the top row's button: 42px down
# during play, 56px while waiting and at game over.
RSpec.describe "Settings menu offsets on the player screen, portrait", type: :system do
  include_context "player screen theme"
  include_context "player screen with 8 players and 18 cards", 375, 667

  it "opens 8px from the right, 42px down during play and 56px while waiting and at game over" do
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-card-id]", count: 18)
    expect_menu_offsets("play", right: 8, top: 42)

    waiting!
    visit game_controller_path(game.code)
    expect(page).to have_content("You're in")
    expect_menu_offsets("waiting", right: 8, top: 56)

    game_over!
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-rank]")
    expect_menu_offsets("game over", right: 8, top: 56)
  end
end
