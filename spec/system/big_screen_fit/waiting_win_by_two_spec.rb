require "rails_helper"

# SPEC §8 Big screen, Waiting, and DESIGN v28: with all three option lines on and 8 players with long
# names, the hero takes its compact steps and everything still fits.
RSpec.describe "Big screen waiting fit with Win by 2", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }
  let(:game) { Game.create!(mode: :quick, win_by_two: true, deck_levels: true, hide_scores: true) }

  def text_and_qr_columns
    page.evaluate_script(<<~JS)
      (() => {
        const rect = e => { const r = e.getBoundingClientRect(); return {top: r.top, bottom: r.bottom} }
        return {text: rect(document.querySelector("[data-hero-text]")), qr: rect(document.querySelector("[data-qr-column]"))}
      })()
    JS
  end

  def option_tops
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-hero-text] > p:not(:first-child)")].map(p => p.getBoundingClientRect())
        .map((r, i, all) => i === 0 ? null : Math.round(r.top - all[i - 1].bottom))
    JS
  end

  [[1280, 720], [1280, 800], [1366, 768], [1920, 1080]].each do |w, h|
    it "fits at #{w}x#{h} with the text column within the QR column's height where it is compact" do
      resize(w, h)
      visit_big_screen
      expect(page).to have_css("[data-hero-text] p", text: "First to 5, and a win needs a 2-point lead")
      expect(page).to have_css("[data-hero-text] svg[data-win-by-two-mark][aria-hidden=true]")
      expect_waiting_fits
      cols = text_and_qr_columns
      expect(cols["text"]["bottom"] - cols["text"]["top"]).to be <= (cols["qr"]["bottom"] - cols["qr"]["top"]) + 0.5 if h < 900
    end
  end

  # The host and the device's font set the scan line's width: production's host is wider than the test server's.
  it "keeps the text column within the QR column's height for hosts of different widths" do
    resize(1280, 720)
    visit_big_screen
    expect(page).to have_css("[data-hero-text] p", text: "First to 5, and a win needs a 2-point lead")
    [[1280, 720], [1280, 800], [1366, 768], [1280, 899]].each do |w, h|
      resize(w, h)
      ["127.0.0.1:11111", "127.0.0.1:50000", "onset.joaotorr.es"].each do |host|
        page.execute_script("document.querySelector('[data-hero-scan] span').textContent = arguments[0]", host)
        cols = text_and_qr_columns
        expect(cols["text"]["bottom"] - cols["text"]["top"]).to be <= (cols["qr"]["bottom"] - cols["qr"]["top"]) + 0.5, "#{host} at #{w}x#{h}"
      end
    end
  end

  it "puts the option lines 4px from the line above at 1280x720 and 1280x800" do
    [[1280, 720], [1280, 800]].each do |w, h|
      resize(w, h)
      visit_big_screen
      expect(page).to have_css("[data-hero-text] p", text: "First to 5, and a win needs a 2-point lead")
      expect(option_tops.compact.last(3)).to all(eq(4))
    end
  end

  context "with one option line" do
    let(:game) { Game.create!(mode: :quick, win_by_two: true) }

    it "keeps the built sizes" do
      resize(1280, 720)
      visit_big_screen
      expect(page).to have_css("[data-hero-text] p", text: "First to 5, and a win needs a 2-point lead")
      expect(page.evaluate_script('getComputedStyle(document.querySelector("[data-room-code]")).fontSize')).not_to eq("52px")
    end
  end
end
