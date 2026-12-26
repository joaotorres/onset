require "rails_helper"

# SPEC.md, Leaving a shared screen: the big screen's link stands outside every hook root, so the room's updates come
# and go without a reload and without taking its focus.
RSpec.describe "Keyboard focus on the big screen's way out", type: :system do
  include_context "keyboard focus"
  include_context "theme"

  before { resize(1440, 900) }

  let(:game) { Game.create! }

  def expect_still_focused = expect(focused_id).to(eq("leave_room_link"))

  it "comes by Tab, not on opening, and stays through a join, a vote, the start, a claim and its result" do
    alice = create_player(game, name: "Alice", last_seen_at: Time.current)
    visit game_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    mark_window
    expect(focused_label).to eq("body")
    page.driver.browser.action.send_keys(:tab).perform
    expect_still_focused
    outline = %w[outline-style outline-width outline-offset].map { |property| style("#leave_room_link", property) }
    expect(outline).to eq(%w[solid 2px 2px])
    expect(style("#leave_room_link", "outline-color")).to eq(color("blue-500"))

    bob = create_player(game, name: "Bob", last_seen_at: Time.current)
    expect(page).to have_css("#board li", text: "Bob")
    expect_still_focused

    game.vote_start!(alice)
    expect(page).to have_content("1 of 2 ready")
    expect_still_focused

    game.vote_start!(bob)
    expect(page).to have_css("[data-playing-board]")
    expect_still_focused

    claim = game.reload.try_claim!(alice)
    expect(page).to have_css("#announcement [data-band-panel]")
    expect_still_focused

    claim.submit!(set_ids(game))
    expect(page).to have_css("#scoreboard [data-score-value]", text: "1")
    expect_still_focused
    expect_same_window
  end

  it "goes when the game ends, for the one under Play again, and is back after Play again, with no reload" do
    2.times { |i| create_player(game, name: "P#{i}", score: i, last_seen_at: Time.current) }
    game.start!
    visit game_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    mark_window
    expect(page).to have_css("#leave_room_link")

    game.update!(status: :ended)
    expect(page).to have_css("[data-ended-board] #main_screen_link")
    expect(page).to have_no_css("#leave_room_link")
    expect(page).to have_link("Back to the main screen", count: 1)

    game.restart!
    expect(page).to have_no_css("[data-ended-board]")
    expect(page).to have_css("#leave_room_link")
    expect(page).to have_link("Back to the main screen", count: 1)
    expect_same_window
  end
end
