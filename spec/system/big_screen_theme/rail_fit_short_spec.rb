require "rails_helper"

# SPEC §8 Big screen, Scoreboard: the under-800px rail at 1366x768 and in the light theme.
RSpec.describe "Big screen rail fit under 800px tall", type: :system do
  include_context "rail fit"

  it "clears the button in play at 1366x768" do
    resize(1366, 768)
    add_players(8)
    visit_big_screen
    start_with_claim_and_lock
    expect_rail_clear
  end

  it "clears the button in play at 1280x720 in the light theme" do
    resize(1280, 720)
    add_players(8)
    visit_big_screen
    light!
    visit_big_screen
    start_with_claim_and_lock
    expect_rail_clear
    expect(rows.map { |r| r["height"] }).to all(be < 52)
  end
end
