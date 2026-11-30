require "rails_helper"

# SPEC §8 Big screen, Fit: the same long-name room at 1440x900 and 1920x1080, in the light theme, and a whole name.
RSpec.describe "Big screen waiting fit, long names, other windows", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }

  it "takes the 44px pill with 24px text at 1440x900" do
    resize(1440, 900)
    visit_big_screen
    expect_waiting_fits
    expect_pills_capped
    pills.each do |pill|
      expect(pill["box"]["height"]).to be <= 44
      expect(pill["font"]).to eq("24px")
    end
  end

  it "takes at most three rows at 1920x1080" do
    resize(1920, 1080)
    visit_big_screen
    expect_waiting_fits
    expect_pills_capped
    expect(pills.map { |pill| pill["box"]["top"].round }.uniq.size).to be <= 3
  end

  it "fits in the light theme at 1280x800 and 1280x720" do
    resize(1280, 800)
    visit_big_screen
    light!
    visit_big_screen
    expect_waiting_fits
    resize(1280, 720)
    expect_waiting_fits
  end

  it "shows Bartholomew Nakamura whole at 1280x800" do
    resize(1280, 800)
    visit_big_screen
    pill = pills.find { |p| p["name"] == "Bartholomew Nakamura" }
    expect(pill["scroll"]).to be <= pill["client"]
  end
end
