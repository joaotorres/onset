require "rails_helper"

# SPEC §8 Player screen, Top row: in portrait at Game over "Room CODE" and the
# settings button sit at the right end of the header, the score right after the
# name, every standings row and the link on screen, at 375x667 with 8 players.
RSpec.describe "Player screen top row at Game over, portrait", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 375, 667

  it "sits at the header's right end at Game over, every standings row and the link on screen" do
    game_over!
    me.update!(name: "W" * 20)
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-rank]")
    expect_top_row("game over", right: 8)
    expect_score_after_name("game over", truncated: true)
    expect(page).to have_css("[data-standings] li", count: 8)
    rows = page.evaluate_script("[...document.querySelectorAll('[data-standings] li')].map(li => li.getBoundingClientRect().bottom)")
    expect(rows.max).to be <= rect("[data-standings]")["bottom"] + 1
    expect(rect("#main_screen_link")["bottom"]).to be <= page.evaluate_script("window.innerHeight")
    expect_menu_below("game over")
  end
end
