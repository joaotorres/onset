require "rails_helper"

# SPEC §8 Big screen, Waiting, and DESIGN v14: either option makes the hero's text lines 16px on 22px
# at 1280x800 and shorter; with both options on and 8 players with long names everything still fits.
RSpec.describe "Big screen waiting fit with Deck levels", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }

  def option_line_styles
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-hero-text] > p:not([data-room-code]):not(:first-child)")].map(p => {
        const s = getComputedStyle(p)
        return [s.fontSize, s.lineHeight]
      })
    JS
  end

  context "with both options on" do
    let(:game) { Game.create!(deck_levels: true, hide_scores: true) }

    [[1280, 800], [1280, 720]].each do |w, h|
      it "steps three lines to 16px on 22px and fits at #{w}x#{h}" do
        resize(w, h)
        visit_big_screen
        expect(page).to have_css("[data-hero-text] p", text: "The deck shows as beginning, middle or end")
        expect(option_line_styles).to eq([["16px", "22px"]] * 3)
        expect_waiting_fits
      end
    end
  end

  context "with Deck levels alone" do
    let(:game) { Game.create!(deck_levels: true) }

    it "steps the lines to 16px on 22px at 1280x800 and shows no Hide scores line" do
      resize(1280, 800)
      visit_big_screen
      expect(page).to have_no_content("Scores are hidden")
      expect(option_line_styles).to eq([["16px", "22px"]] * 2)
      expect(height_of("#start_button button")).to eq(80)
      expect_waiting_fits
    end
  end

  context "with neither option" do
    let(:game) { Game.create! }

    it "keeps the built 20px rules line" do
      resize(1280, 800)
      visit_big_screen
      expect(page).to have_no_content("The deck shows as")
      expect(option_line_styles.map(&:first)).to eq(["20px"])
    end
  end
end
