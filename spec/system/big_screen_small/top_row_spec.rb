require "rails_helper"

# DESIGN v25, Shared: Rules added in v25 (small windows): the settings button at the top right; in portrait the room
# tile and the button share the first row above the Players heading, at the v22 footer row's height and gap; in
# landscape the button heads the right column with the room tile beside it, 180px on L1, 224px on L2, 256px on L3,
# and nothing is reserved at the column's foot.
RSpec.describe "Big screen on small windows, the settings button's row", type: :system do
  include_context "small big screen"

  before { play_long_names }

  def button = rect('button[aria-label="Settings"]')

  it "puts the room tile beside the button at the head of the landscape column, 180, 224 and 256px wide" do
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
