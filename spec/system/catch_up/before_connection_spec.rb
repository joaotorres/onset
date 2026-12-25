require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up: what happened before the page's streams were confirmed.
RSpec.describe "Catching up on what happened before the streams were up", type: :system do
  include_context "catch up"

  it "shows SET!, No Set and the board of a game started by a tap the streams missed" do
    hold_streams
    visit root_path
    pick_radio "Easy"
    click_button "Start a game"
    fill_in "player[name]", with: "Alice"
    click_button "Join"
    expect(page).to have_content("You're in")
    expect_streams_down
    click_button "I'm ready"

    expect(page).to have_css("#set_button", wait: 6)
    expect(page).to have_no_css("#ready_button")
    expect(page).to have_button("No Set")
    expect(page).to have_css("[data-card-id]", count: 12)
  end

  it "shows a join and a start the big screen's stream missed" do
    room = Game.create!
    hold_streams
    visit game_path(room.code)
    expect(page).to have_css("[data-waiting-board]")
    expect_streams_down
    create_player(room, name: "Alice", last_seen_at: Time.current)
    create_player(room, name: "Bob", last_seen_at: Time.current)
    room.start!

    expect(page).to have_css("[data-playing-board]", wait: 6)
    expect(page).to have_css("#scoreboard", text: "Bob")
  end
end
