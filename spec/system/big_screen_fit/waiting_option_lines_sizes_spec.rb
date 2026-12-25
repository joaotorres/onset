require "rails_helper"

# SPEC §8 Big screen, Waiting: only a room with an option line steps the hero's text down, and only on windows where
# the lines would run past the play area. DESIGN, Shared: Rules added in v13 and v28.
RSpec.describe "Big screen waiting hero text sizes with option lines", type: :system do
  include_context "waiting fit"

  # Font size and line height of the scan line, the rules line and each option line.
  def hero_text
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-hero-scan], [data-hero-rules], [data-hero-option]")].map(p => {
        const s = getComputedStyle(p)
        return [s.fontSize, s.lineHeight]
      })
    JS
  end

  def hero_text_at(width, height)
    emulate_viewport(width, height)
    hero_text
  end

  def mark_heights = rects_of("[data-hero-option] > :first-child").map { |r| r["bottom"] - r["top"] }

  {1 => {deck_levels: true}, 2 => {deck_levels: true, hide_scores: true},
   3 => {deck_levels: true, hide_scores: true, mode: :quick, win_by_two: true}}.each do |lines, options|
    context "with #{lines} on" do
      let(:game) { Game.create!(**options) }

      it "steps the text down on narrow windows and keeps 1920x1080 as built" do
        visit_big_screen
        [[1280, 900], [1440, 900], [1280, 1024], [1280, 1080]].each do |w, h|
          expect(hero_text_at(w, h)).to eq([["24px", "32px"]] + [["16px", "22px"]] * (lines + 1)), "at #{w}x#{h}"
          expect(mark_heights).to all(eq(18)), "marks at #{w}x#{h}"
        end
        expect(hero_text_at(1920, 1080)).to eq([["30px", "36px"]] + [["24px", "32px"]] * (lines + 1))
      end
    end
  end

  context "with none on" do
    it "keeps the built sizes at every window" do
      visit_big_screen
      [[1280, 800], [1440, 820]].each { |w, h| expect(hero_text_at(w, h)).to eq([["24px", "32px"], ["20px", "28px"]]), "at #{w}x#{h}" }
      [[1280, 900], [1280, 1024], [1280, 1080], [1920, 1080]].each do |w, h|
        expect(hero_text_at(w, h)).to eq([["30px", "36px"], ["24px", "32px"]]), "at #{w}x#{h}"
      end
    end
  end
end
