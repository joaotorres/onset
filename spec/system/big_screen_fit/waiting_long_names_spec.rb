require "rails_helper"

# SPEC §8 Big screen, Fit: 8 players with names of up to 20 characters, 3 of them bots, stay inside the play area
# on laptops under 820px tall, with the small pill.
RSpec.describe "Big screen waiting fit, long names", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }

  [[1280, 800], [1366, 768], [1280, 720]].each do |w, h|
    it "fits at #{w}x#{h} with small pills" do
      resize(w, h)
      visit_big_screen
      expect_waiting_fits
      expect_pills_capped
      pills.each do |pill|
        expect(pill["box"]["height"]).to be <= 34
        expect(pill["font"]).to eq("20px")
      end
    end
  end
end
