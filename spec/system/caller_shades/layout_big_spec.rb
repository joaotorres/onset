require "rails_helper"

# SPEC §8 Big screen, Announcement band: the Claiming band in the caller's color stays 9rem
# tall and moves nothing on the big screen.
RSpec.describe "Claiming band keeps the big screen's rectangles", type: :system do
  include_context "caller shades"

  def rects_now = ["#announcement", "#board"].map { |s| rect(s).values_at("left", "top", "width", "height") }

  [[1920, 1080], [1280, 720]].each do |width, height|
    it "keeps the band 9rem tall and the board in place at #{width}x#{height}" do
      resize(width, height)
      people = Array.new(3) { create_player(game, last_seen_at: Time.current) }
      game.start!
      game.update!(board: (0..11).to_a, deck: (12..80).to_a)
      visit_big_screen
      expect(page).to have_css("#board [data-board-card]", count: 12)
      before = rects_now
      game.try_claim!(people.first)
      visit_big_screen
      expect(page).to have_css(band)
      expect(rect("#announcement")["height"]).to eq(144)
      expect(rect(band)["height"]).to eq(144)
      expect(rects_now).to eq(before)
    end
  end
end
