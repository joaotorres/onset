require "rails_helper"

# SPEC §8 Big screen, Fit: the level control always shows in full on a pill; DESIGN v20, Screens > Big screen
# (28px on the small pill, between the ✓ and the remove control). 8 players with 20-character names, 3 of them bots.
RSpec.describe "Big screen waiting fit, level controls", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }

  def expect_level_controls_whole(height)
    expect(page).to have_css("[id^=bot-level-]", count: 3)
    pill_boxes = pills.map { |pill| pill["box"] }
    levels = rects_of("[id^=bot-level-]")
    removes = rects_of("[id^=remove_bot_]")
    levels.zip(removes).each do |r, remove|
      expect(r["bottom"] - r["top"]).to eq(height)
      expect(r["right"]).to be <= remove["left"] + 0.5
      expect(pill_boxes).to(be_any { |b| r["left"] >= b["left"] - 0.5 && r["right"] <= b["right"] + 0.5 && r["top"] >= b["top"] - 0.5 && r["bottom"] <= b["bottom"] + 0.5 })
    end
  end

  it "keeps each level control whole, 28px tall, before its remove control inside its pill at 1280x720" do
    resize(1280, 720)
    visit_big_screen
    expect_waiting_fits
    expect_level_controls_whole(28)
  end

  it "takes the 36px controls and half-row pills on a window 1080px tall but under 1440px wide" do
    resize(1280, 1080)
    visit_big_screen
    expect_waiting_fits
    expect_pills_capped
    expect_level_controls_whole(36)
  end
end
