require "rails_helper"

# DESIGN v25, Shared: Rules added in v25 (small windows), and v32: the settings button at the top right; in portrait
# the room tile and the button share the first row above the Players heading, at the v22 footer row's height and gap;
# in landscape the button heads the right column, the room tile under it at the column's width, 224px on L1, 288px on
# L2, 320px on L3, and once ended beside it, 180, 224 and 256px; nothing is reserved at the column's foot.
RSpec.describe "Big screen on small windows, the settings button's row", type: :system do
  include_context "small big screen"

  before { play_long_names }

  def button = rect('button[aria-label="Settings"]')

  it "puts the room tile under the button at the landscape column's width while playing" do
    visit_big_screen
    {[667, 375] => [224, 12], [640, 360] => [224, 12], [844, 390] => [224, 12], [1280, 600] => [288, 20], [1024, 768] => [320, 24]}.each do |(width, height), (tile, pad)|
      at(width, height)
      room = rect("#room_tile")
      window = "at #{width}x#{height}"
      expect(rect("[data-room-panel]")["width"]).to be_within(0.5).of(tile), window
      expect(button["top"]).to be_within(0.5).of(pad), window
      expect(room["top"] - button["bottom"]).to be_within(0.5).of(8), window
      expect(room["right"]).to be_within(0.5).of(button["right"]), window
      expect(rect("#scoreboard")["top"]).to be >= room["bottom"], window
    end
  end

  it "puts the room tile beside the button once ended, 180, 224 and 256px wide" do
    game.update!(status: :ended)
    visit_big_screen
    {[667, 375] => [180, 12], [640, 360] => [180, 12], [1280, 600] => [224, 20], [1024, 768] => [256, 24]}.each do |(width, height), (tile, pad)|
      at(width, height)
      room = rect("#room_tile")
      window = "at #{width}x#{height}"
      expect(room["width"]).to be_within(1).of(tile), window
      expect(room["top"]).to be_within(0.5).of(pad), window
      expect(button["top"]).to be_within(0.5).of(pad), window
      expect(button["left"] - room["right"]).to be_within(0.5).of(8), window
      expect(room["left"]).to be >= rect("#board")["right"], window
      expect(rect("#scoreboard")["top"]).to be >= [room["bottom"], button["bottom"]].max, window
      expect(style("main > aside", "padding-bottom")).to eq("0px")
    end
  end

  it "puts the room tile and the button in the first row above the Players heading in portrait" do
    visit_big_screen
    {[375, 667] => [44, 12, 12], [390, 844] => [44, 12, 12], [768, 1024] => [56, 24, 16]}.each do |(width, height), (row, pad, gap)|
      at(width, height)
      room = rect("#room_tile")
      window = "at #{width}x#{height}"
      expect([room["top"], room["height"]]).to eq([pad, row]), window
      expect(button["top"]).to be_within(0.5).of(pad), window
      expect(button["left"] - room["right"]).to be_within(0.5).of(gap), window
      expect(room["bottom"] + gap).to be_within(0.5).of(rect("[data-players]")["top"]), window
    end
  end
end
