require "rails_helper"

# SPEC, Leaving a shared screen: the TV screen's one link, by a remote's keys, and with scripts off.
RSpec.describe "TV screen way out", type: :system do
  include_context "tv polls"

  let(:tv_speed) { 10 }
  let(:game) { Game.create! }

  def nothing_focused? = page.evaluate_script("document.activeElement === document.body")

  # Where the page would send Enter, without leaving it.
  def open_room
    visit tv_room_path(game.code)
    expect(page).to have_link("Back to the start page", count: 1)
  end

  it "opens with nothing focused, so Enter does nothing" do
    open_room
    mark_page
    expect(nothing_focused?).to be(true)
    keys(:enter)
    wait_for_polls(1)
    expect(page).to have_current_path(tv_room_path(game.code))
    expect(same_page?).to be(true)
  end

  %i[arrow_up arrow_down arrow_left arrow_right tab].each do |key|
    it "takes the focus on the first #{key}, with the TV's focus ring" do
      open_room
      expect(ring("#tv_start_page")).to be_nil
      keys(key)
      expect(focused_id).to eq("tv_start_page")
      expect_ring("#tv_start_page", "rgb(3, 7, 18)")
      expect(css("#tv_start_page", "outline-style")).to eq("none")
    end
  end

  it "keeps the focus when a poll swaps the room, and Enter opens the start page, the room as it was" do
    2.times { |i| create_player(game, name: "P#{i}", last_seen_at: Time.current) }
    open_room
    keys(:arrow_down)
    game.start!
    expect(page).to have_css(".tv-tile")
    expect(focused_id).to eq("tv_start_page")

    keys(:arrow_down)
    expect(focused_id).to eq("tv_start_page")
    keys(:enter)
    expect(page).to have_current_path(tv_path)
    expect(page).to have_button("Create a room")
    expect(game.reload).to be_playing
  end

  it "works by Tab and Enter with scripts off" do
    bridge = page.driver.browser
    bridge.execute_cdp("Emulation.setScriptExecutionDisabled", value: true)
    visit tv_room_path(game.code)
    expect(page).to have_link("Back to the start page", count: 1)
    keys(:tab, :enter)
    expect(page).to have_current_path(tv_path)
  ensure
    bridge.execute_cdp("Emulation.setScriptExecutionDisabled", value: false)
  end
end
