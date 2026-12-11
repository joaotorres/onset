require "rails_helper"

# SPEC §8 Big screen, Small windows; DESIGN v22, Shared: Rules added in v22: under 1280x720 the viewport alone picks
# a portrait or a landscape layout, every part shows and nothing scrolls.
RSpec.describe "Big screen on small windows, layout", type: :system do
  include_context "small big screen"

  before { play_long_names }

  %w[dark light].each do |theme|
    it "fits 8 long names and 18 cards at every small window in #{theme}" do
      emulate_color_scheme(theme)
      visit_big_screen
      (SMALL_PORTRAIT + SMALL_LANDSCAPE).each do |width, height|
        at(width, height)
        expect(small_misfits).to eq([]), "at #{width}x#{height}"
        expect(page).to have_css("#scoreboard > li:not([data-scores-note])", count: 8)
      end
    end
  end

  it "picks portrait or landscape by the viewport alone, and keeps the rail from 1280x720" do
    visit_big_screen

    at(375, 667)
    expect_portrait
    at(500, 500)
    expect_portrait

    at(667, 375)
    expect_landscape

    at(1280, 720)
    expect_wide
  end

  it "cuts a 20-character scoreboard name on one line with an ellipsis" do
    at(375, 667)
    visit_big_screen
    name = page.evaluate_script(<<~JS)
      (() => {
        const e = document.querySelector("#scoreboard [data-score-name]")
        const s = getComputedStyle(e)
        return [e.scrollWidth > e.clientWidth, s.textOverflow, s.whiteSpace, e.getBoundingClientRect().height <= parseFloat(s.lineHeight) + 0.5]
      })()
    JS
    expect(name).to eq([true, "ellipsis", "nowrap", true])
  end

  it "changes layout live from a phone to 1280x720 and back, with no reload" do
    at(375, 667)
    visit_big_screen
    mark_window
    expect_portrait

    at(1280, 720)
    expect_wide
    at(667, 375)
    expect_landscape
    expect(small_misfits).to eq([])
    expect_same_window
  end

  # Portrait: the scoreboard on top, then the board, the band and the footer with the room tile and the button.
  def expect_portrait
    players = rect("#scoreboard")
    board = rect("#board")
    band = rect("#announcement")
    room = rect("#room_tile")
    button = rect('button[aria-label="Settings"]')
    expect(players["bottom"]).to be <= board["top"]
    expect(board["bottom"]).to be <= band["top"]
    expect(band["bottom"]).to be <= room["top"]
    expect(room["right"]).to be <= button["left"]
    expect(button["top"]).to be >= band["bottom"]
  end

  # Landscape: the play area at the left, the right column holding the room tile, the scoreboard and the button.
  def expect_landscape
    board = rect("#board")
    band = rect("#announcement")
    room = rect("#room_tile")
    players = rect("#scoreboard")
    button = rect('button[aria-label="Settings"]')
    [room, players, button].each { |part| expect(part["left"]).to be >= [board["right"], band["right"]].max }
    expect(room["bottom"]).to be <= players["top"]
    expect(players["bottom"]).to be <= button["top"]
    expect(band["top"]).to be >= board["bottom"]
  end

  def expect_wide
    aside = rect("main > aside")
    expect(aside["width"]).to be_within(0.5).of(416)
    expect(aside["left"]).to be >= rect("#board")["right"]
    expect(style("main", "padding-top")).to eq("40px")
  end
end
