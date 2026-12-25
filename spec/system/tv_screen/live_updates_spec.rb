require "rails_helper"

# SPEC, TV screen > How it updates: the TV follows its room by polling, at the page's real speed.
RSpec.describe "TV screen live updates", type: :system do
  include_context "tv polls"

  let(:game) { Game.create! }

  # Gone from the window after a load of any page.
  def mark_page = page.execute_script("window.samePage = true")

  def same_page? = page.evaluate_script("window.samePage === true")

  it "shows a join, a ready tap and the start with no reload, and nothing on it starts the room" do
    visit tv_room_path(game.code)
    mark_page
    expect(page).to have_text("Need at least 2 players")

    on(:phone) { join_as("Alex", code: game.code) }
    expect(page).to have_css(".tv-pill", text: "Alex", wait: 3)

    sam = create_player(game, name: "Sam", last_seen_at: Time.current)
    expect(page).to have_text("0 of 2 ready", wait: 3)

    on(:phone) { click_button "I'm ready" }
    expect(page).to have_text("1 of 2 ready", wait: 3)
    expect(page).to have_css(".tv-pill", text: /Alex.*✓/m)

    game.reload.vote_start!(sam)
    expect(page).to have_css(".tv-tile", wait: 3)
    expect(page).to have_no_css(".tv-wait")
    expect(same_page?).to be(true)
  end
end
