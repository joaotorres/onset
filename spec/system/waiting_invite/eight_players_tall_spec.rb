require "rails_helper"

# SPEC §8, state 1 Waiting; DESIGN v23: at 1280x800 all 8 rows show with no scroll inside the roster, and on
# computer the list is capped at 456px wide.
RSpec.describe "Player screen waiting roster on a tall computer window", type: :system do
  include_context "waiting invite"

  it "shows all 8 rows with no scroll inside the roster at 1280x800, the list at most 456px wide" do
    join_as("Bartholomew Ashworth", code: game.code)
    add_players(7)
    resize(1280, 800)
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-roster] li", count: 8)
    expect_no_page_scroll
    expect(roster_scrolls?).to be(false)
    expect(rect("[data-roster]")["width"]).to be <= 456
  end
end
