require "rails_helper"

# SPEC §8 Player screen, Top row: in landscape on Waiting and Game over "Room
# CODE" and the settings button sit at the top of the right-hand column (the
# invite, the standings), the Room line gone, at 667x375 with 8 players.
RSpec.describe "Player screen top row, landscape", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 667, 375

  it "sits at the top of the invite column on the host's Waiting screen with bots" do
    host_waiting!
    visit game_controller_path(game.code)
    expect(page).to have_content("You're in")
    expect(page).to have_css('[aria-label="Add a bot"]')
    expect_top_row("waiting", right: 8)
    expect(room_rect["left"]).to be >= rect('[aria-label="Invite"]')["left"] - 1
    expect(settings_rect["bottom"]).to be <= rect('[aria-label="Invite"]')["top"]
    expect_menu_below("waiting")
  end

  it "sits at the top of the standings column at Game over, no Room line on the left" do
    game_over!
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-rank]")
    expect_top_row("game over", right: 8)
    standings = rect("[data-standings]")
    expect(room_rect["left"]).to be >= standings["left"] - 1
    expect(settings_rect["bottom"]).to be <= standings["top"]
    expect(lowest_bottom(right: standings["left"] - 2)).to be_within(1).of(rect("#main_screen_link")["bottom"])
    expect_menu_below("game over")
  end
end
