require "rails_helper"

# SPEC §8 Big screen, Fit: the pill steps down by the number of players and the window's height, whatever the names.
RSpec.describe "Big screen waiting pills", type: :system do
  include_context "waiting fit"

  context "with 8 short names" do
    it "takes 20px text at 1280x800" do
      resize(1280, 800)
      visit_big_screen
      expect(pills.map { |pill| pill["font"] }.uniq).to eq(["20px"])
    end
  end

  context "with 6 short names" do
    let(:player_names) { Array.new(6) { |i| "Player #{i + 1}" } }

    it "keeps 24px text at 1280x800" do
      resize(1280, 800)
      visit_big_screen
      expect(pills.map { |pill| pill["font"] }.uniq).to eq(["24px"])
    end
  end

  context "with a name too wide for its pill" do
    # The wide name is ready (a start voter) and a bot's pill carries its mark.
    let(:player_names) { ["W" * 20] + LONG_NAMES.first(7) }
    let(:bot_count) { 3 }

    it "ends the name in an ellipsis and keeps the dot, the check and the bot mark whole" do
      resize(1280, 800)
      visit_big_screen
      expect_pills_capped
      wide = pills.find { |p| p["name"] == "W" * 20 }
      expect(wide["scroll"]).to be > wide["client"]
      expect(wide["overflow"]).to eq("ellipsis")
      expect(wide["parts"].size).to eq(2)
      bot = pills.last
      expect(bot["parts"].size).to be >= 2
      [wide, bot].each do |pill|
        pill["parts"].each do |part|
          expect(part["left"]).to be >= pill["box"]["left"]
          expect(part["right"]).to be <= pill["box"]["right"]
          expect(part["width"]).to be > 0
        end
      end
    end
  end
end
