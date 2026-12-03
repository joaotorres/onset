require "rails_helper"

# SPEC §8 Big screen, Waiting, and DESIGN v13: in a room with an option line the hero's text lines
# after the code take 16px on a 22px line; a room without one keeps the built hero.
RSpec.describe "Big screen waiting fit with Hide scores", type: :system do
  include_context "waiting fit"

  context "with the option on" do
    let(:game) { Game.create!(hide_scores: true) }

    it "steps the rules and option lines to 16px on 22px at 1280x800 and fits with 8 players" do
      resize(1280, 800)
      visit_big_screen
      expect(page).to have_css("[data-hero-text] p", text: "Scores are hidden until the game ends")
      lines = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[data-hero-text] > p:not([data-room-code]):not(:first-child)")].map(p => {
          const s = getComputedStyle(p)
          return [s.fontSize, s.lineHeight]
        })
      JS
      expect(lines.size).to eq(2)
      expect(lines).to all(eq(["16px", "22px"]))
      expect(height_of("#start_button button")).to eq(80)
      expect_waiting_fits
    end
  end

  context "with the option off" do
    it "keeps the built 20px rules line at 1280x800" do
      resize(1280, 800)
      visit_big_screen
      expect(page).to have_no_content("Scores are hidden")
      lines = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[data-hero-text] > p:not([data-room-code]):not(:first-child)")].map(p => getComputedStyle(p).fontSize)
      JS
      expect(lines).to eq(["20px"])
    end
  end
end
