require "rails_helper"

# SPEC §8 Big screen, Small windows (Waiting); DESIGN v22, Screens > Big screen, Small windows, the parts (Waiting
# hero, Waiting pills) and Fit, waiting: 8 players of 20-character names with 3 bots, Hide scores and Deck levels on,
# no page scroll, nothing over anything, every pill part whole, the QR at 160px or more, no word broken.
RSpec.describe "Big screen on small windows, waiting", type: :system do
  include_context "small waiting"

  before { wait_long_names }

  %w[dark light].each do |theme|
    it "fits the hero, 8 pills and Start game at every small window in #{theme}" do
      emulate_color_scheme(theme)
      visit_big_screen
      (SMALL_PORTRAIT + SMALL_LANDSCAPE).each do |width, height|
        at(width, height)
        misfits = small_misfits + waiting_small_misfits
        expect(misfits).to eq([]), "at #{width}x#{height}: #{misfits}"
        expect(page).to have_css("#board li", count: 8)
        expect(page).to have_css("#board li [data-bot-mark]", count: 3)
      end
    end
  end

  it "draws the hero at v22's sizes: a 168px QR tile, the 12px link on one line, the rules wrapping between words" do
    at(375, 667)
    visit_big_screen
    tile = rect("[data-qr-tile]")
    expect([tile["width"], tile["height"]]).to eq([168, 168])
    expect(rect("[data-qr-tile] svg")["width"]).to eq(160)
    expect(style("[data-join-here]", "font-size")).to eq("12px")
    expect(style("[data-join-here]", "white-space")).to eq("nowrap")
    rules = "[data-hero-text] > p:nth-of-type(3)"
    expect(style(rules, "overflow-wrap")).to eq("normal")
    expect(style(rules, "font-size")).to eq("12px")
    expect(style("[data-room-code]", "letter-spacing")).to eq("2.4px")
  end

  it "cuts a 20-character pill name on one line with an ellipsis, 2 pills a row" do
    at(375, 667)
    visit_big_screen
    pills = rects_of("#board li")
    expect(pills.map { |p| p["top"].round }.tally.values).to all(eq(2))
    expect(pills.map { |p| (p["bottom"] - p["top"]).round }.uniq).to eq([24])
    name = page.evaluate_script(<<~JS)
      (() => {
        const e = document.querySelector("#board [data-pill-name]")
        const s = getComputedStyle(e)
        return [e.scrollWidth > e.clientWidth, s.textOverflow, s.whiteSpace]
      })()
    JS
    expect(name).to eq([true, "ellipsis", "nowrap"])
  end

  it "keeps the waiting state from 1280x720 up as built" do
    at(1280, 720)
    visit_big_screen
    expect(rect("[data-qr-tile] svg")["width"]).to eq(160)
    expect(style("[data-join-here]", "font-size")).to eq("13.8px")
    expect(rect("#start_game_button")["height"]).to eq(64)
    expect(rect("#board li")["height"]).to eq(34)
  end
end
