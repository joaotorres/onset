require "rails_helper"

# SPEC §8 Big screen, Scoreboard: under 800px tall the rail shrinks again, so 8 rows clear the settings button at 1280x720.
RSpec.describe "Big screen rail fit at 1280x720", type: :system do
  include_context "rail fit"

  before do
    resize(1280, 720)
    add_players(8)
    visit_big_screen
  end

  it "clears the button in waiting" do
    expect(page).to have_css("section[aria-label='Add a bot']")
    expect_rail_clear
  end

  it "clears the button in play" do
    start_with_claim_and_lock
    expect_rail_clear
  end

  it "clears the button once ended" do
    game.update!(status: :ended)
    expect(page).to have_button("Play again")
    expect_rail_clear
  end

  it "takes rows shorter than the compact ones" do
    expect(rows.map { |r| r["height"] }).to all(be < 52)
  end
end
