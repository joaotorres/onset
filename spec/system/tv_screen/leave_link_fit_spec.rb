require "rails_helper"

# DESIGN v32, TV status row: the way out in one place in every state, inside the 5% margin with its focus ring, and it
# and the line after it clear of the deck line.
RSpec.describe "TV screen way out fit", type: :system do
  include_context "tv screen"

  let(:game) { Game.create!(mode: :quick, hide_scores: true, deck_levels: true, win_by_two: true) }

  def fill_room
    LONG_NAMES.each_with_index do |name, i|
      create_player(game, name: name, last_seen_at: Time.current, bot_level: (:easy if i >= 5))
    end
  end

  # The whole focus ring, against the margin and the parts of the room.
  def ring_misfits(parts)
    page.evaluate_script(<<~JS)
      (parts => {
        const out = []
        const w = window.innerWidth, h = window.innerHeight, reach = h * 0.011
        const box = document.querySelector("#tv_start_page").getBoundingClientRect()
        const l = {left: box.left - reach, right: box.right + reach, top: box.top - reach, bottom: box.bottom + reach}
        if (l.left < w * 0.05 - 0.5 || l.top < h * 0.05 - 0.5) out.push("the ring leaves the margin")
        parts.forEach(s => document.querySelectorAll(s).forEach(e => {
          const r = e.getBoundingClientRect()
          if (l.left < r.right - 0.5 && r.left < l.right - 0.5 && l.top < r.bottom - 0.5 && r.top < l.bottom - 0.5) out.push(`the ring touches ${s}`)
        }))
        return out
      })(#{parts.to_json})
    JS
  end

  def expect_in_place(*parts)
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_room_path(game.code)
      window = "#{width}x#{height}"
      link = rect("#tv_start_page")
      expect(link["left"]).to be_within(0.5).of(width * 0.05 + vh(1.1)), window
      expect(link["top"]).to be_within(0.5).of(vh(6.1)), window
      expect(link["height"]).to be_within(0.5).of(vh(3.4)), window
      expect(css("#tv_start_page", "font-size").to_f).to be_within(0.1).of(vh(2.4)), window
      expect(ring_misfits(parts)).to eq([]), window
      expect(tv_misfits(["#tv_start_page", *parts])).to eq([]), window
      expect_no_page_scroll
    end
  end

  it "keeps its place waiting, playing and ended, at the four TV windows" do
    fill_room
    expect_in_place(".tv-hero", ".tv-pill", ".tv-vote", "[data-score-row]")

    game.start!
    game.update!(board: (27..44).to_a, deck: (45..80).to_a)
    expect_in_place(".tv-deck", ".tv-board", "[data-score-row]", ".tv-tile")

    game.update!(status: :ended, board: [], deck: [], discard: [])
    expect_in_place(".tv-over", ".tv-ended-headline", ".tv-podium-column", ".tv-tile")
  end

  # The no-JavaScript line is the longer of the two that can follow the link.
  it "leaves the deck line clear of the line after it at 1280x720, with the count and with each level" do
    fill_room
    game.start!
    resize(1280, 720)
    bridge = page.driver.browser
    rooms = [{deck_levels: false, deck: (69..80).to_a}] + [60, 36, 6].map { |left| {deck_levels: true, deck: ((81 - left)..80).to_a} }
    rooms.each do |room|
      game.update!(room)
      bridge.execute_cdp("Emulation.setScriptExecutionDisabled", value: true)
      visit tv_room_path(game.code)
      expect(page).to have_css(".tv-line-long")
      bridge.execute_cdp("Emulation.setScriptExecutionDisabled", value: false)
      expect(rect(".tv-deck")["left"] - rect(".tv-line-long")["right"]).to be >= 24, room.to_s
      expect(rect(".tv-line-long")["height"]).to be_within(0.5).of(vh(3))
    end
  ensure
    bridge.execute_cdp("Emulation.setScriptExecutionDisabled", value: false)
  end

  it "wears the design's blue and underline" do
    visit tv_room_path(game.code)
    expect(css("#tv_start_page", "color")).to eq("rgb(96, 165, 250)")
    expect(css("#tv_start_page", "font-weight")).to eq("600")
    expect(css("#tv_start_page > span", "background-size")).to match(/\A100% /)
    page.driver.browser.action.move_to(find("#tv_start_page").native).perform
    expect(css("#tv_start_page", "color")).to eq("rgb(147, 197, 253)")
  end
end
