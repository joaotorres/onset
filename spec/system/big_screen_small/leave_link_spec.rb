require "rails_helper"

# SPEC, Leaving a shared screen, and §8 Big screen, Small windows; DESIGN v32, Components > Back to the main screen
# link: in portrait the link is in the Players line, after the label; in landscape it heads the right column, beside
# the settings button. One place while the room waits and plays.
RSpec.describe "Big screen way out on small windows", type: :system do
  include_context "small waiting"
  include_context "leave link"

  # Each window's font size and line, and the padding, the row above and the gap that give the link its place.
  let(:portrait) do
    {[375, 667] => ["12px", 12, 44, 12], [360, 640] => ["12px", 12, 44, 12], [390, 844] => ["12px", 12, 44, 12],
     [768, 1024] => ["14px", 24, 56, 16]}
  end
  # The font size, the page padding, the settings button's size and the right column's width.
  let(:landscape) do
    {[667, 375] => ["13px", 12, 36, 224], [640, 360] => ["13px", 12, 36, 224], [844, 390] => ["13px", 12, 36, 224],
     [1280, 600] => ["15px", 20, 56, 288], [1024, 768] => ["15px", 24, 56, 320]}
  end

  def expect_portrait_places
    portrait.each do |(width, height), (font, pad, row, gap)|
      at(width, height)
      window = "at #{width}x#{height}"
      left, top, _, tall = leave_link_place
      line = pad + row + gap
      expect([left, top, tall]).to eq([pad + 76, line - 6, 24]), window
      expect(leave_link_text).to eq([font, "16px", "2px"]), window
      expect(rect("[data-players] > h2").values_at("top", "height")).to eq([line, 20]), window
      expect(rect("#scoreboard")["top"]).to eq(line + 24), window
      expect_leave_link_fits(window)
      expect(small_misfits).to eq([]), window
    end
  end

  def expect_landscape_places
    landscape.each do |(width, height), (font, pad, button, column)|
      at(width, height)
      window = "at #{width}x#{height}"
      left, top, wide, tall = leave_link_place
      expect([left, top, tall]).to eq([width - pad - column + 4, pad + (button - 24) / 2, 24]), window
      expect(leave_link_text).to eq([font, "24px", "3px"]), window
      expect(left + wide + 4).to be < rect('button[aria-label="Settings"]')["left"], window
      expect_leave_link_fits(window)
      expect(small_misfits).to eq([]), window
    end
  end

  %w[dark light].each do |theme|
    it "keeps its place waiting, playing and with the scores hidden in #{theme}" do
      emulate_color_scheme(theme)
      wait_long_names
      game.update!(mode: :quick, win_by_two: true)
      visit_big_screen
      expect(page).to have_css("[data-hero-option]", count: 3)
      expect_portrait_places
      expect_landscape_places

      game.start!
      game.update!(board: (0...18).to_a, deck: (18..80).to_a)
      visit_big_screen
      expect(page).to have_css("[data-scores-note]", text: "Scores hidden")
      expect_portrait_places
      expect_landscape_places

      game.update!(hide_scores: false)
      visit_big_screen
      expect(page).to have_no_css("[data-scores-note]")
      expect_portrait_places
    end
  end
end
