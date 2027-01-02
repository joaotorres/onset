require "rails_helper"

# SPEC, Leaving a shared screen, and §8 Big screen, Fit; DESIGN v32, Components > Back to the main screen link: from
# 1280x720 up the link sits in the 40px above the play area, in one place while the room waits and plays.
RSpec.describe "Big screen way out, from 1280x720 up", type: :system do
  include_context "waiting fit"
  include_context "leave link"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }
  let(:game) { Game.create!(mode: :quick, win_by_two: true, deck_levels: true, hide_scores: true) }

  # From 1010px tall: 20px text on a 28px line, y 6. Under it: 16px on 24px, y 8.
  # As wide as its words, whatever the system's font, and 4px on each side.
  let(:small) { {box: [36, 8, 24], text: %w[16px 24px 3px]} }
  let(:large) { {box: [36, 6, 28], text: %w[20px 28px 4px]} }
  let(:sizes) { {[1280, 720] => small, [1366, 768] => small, [1280, 800] => small, [1920, 1009] => small, [1920, 1010] => large, [1920, 1080] => large} }

  def expect_in_place
    sizes.each do |(width, height), want|
      emulate_viewport(width, height)
      window = "at #{width}x#{height}"
      left, top, wide, tall = leave_link_place
      expect([left, top, tall]).to eq(want[:box]), window
      expect(wide).to be_within(0.5).of(leave_link_words_width + 8), window
      expect(leave_link_text).to eq(want[:text]), window
      expect(top + tall + 4).to be <= 40, window
      expect_leave_link_fits(window)
      expect(overflow).to eq([0, 0, 0]), window

      expect([rect("[data-play-column]")["left"], rect("[data-play-column]")["top"]]).to eq([40, 40]), window
      expect([rect("main > aside")["right"], rect("main > aside")["top"]]).to eq([width - 40, 40]), window
      settings = rect('button[aria-label="Settings"]')
      expect(settings.values_at("right", "top", "width")).to eq([width - 40, 40, 56]), window
    end
  end

  %w[dark light].each do |theme|
    it "sits above the play area, waiting and playing, and moves nothing in #{theme}" do
      emulate_color_scheme(theme)
      visit_big_screen
      expect(page).to have_css("[data-hero-option]", count: 3)
      expect_in_place

      game.start!
      game.update!(board: (0...18).to_a, deck: (18..80).to_a)
      visit_big_screen
      expect(page).to have_css("#board [data-board-card]", count: 18)
      expect_in_place
    end
  end
end
