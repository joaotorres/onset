require "rails_helper"

# DESIGN v22, Components > Settings button and Screens > Settings button placement (Big screen, small windows): the
# button at the bottom right at its step's size; the menu above it, 12px from the window's right, 8px above the
# button, over the board, never moving it.
RSpec.describe "Big screen on small windows, settings", type: :system do
  include_context "small big screen"

  before { play_long_names }

  it "sits at the bottom right at its step's size" do
    visit_big_screen
    {[375, 667] => [44, 12], [640, 800] => [56, 24], [768, 1024] => [56, 24], [667, 375] => [36, 12], [844, 390] => [36, 12],
     [1280, 600] => [56, 20], [1024, 768] => [56, 24], [1280, 720] => [56, 40]}.each do |(width, height), (size, inset)|
      at(width, height)
      button = rect('button[aria-label="Settings"]')
      expect([button["width"], button["height"]]).to eq([size, size]), "at #{width}x#{height}"
      expect(width - button["right"]).to be_within(0.5).of(inset), "at #{width}x#{height}"
      expect(height - button["bottom"]).to be_within(0.5).of(inset), "at #{width}x#{height}"
    end
    at(667, 375)
    expect(style('button[aria-label="Settings"]', "border-top-left-radius")).to eq("10px")
    expect(style('button[aria-label="Settings"] svg', "width")).to eq("18px")
  end

  [[844, 390], [640, 360], [375, 667]].each do |width, height|
    it "opens the menu whole over the board at #{width}x#{height}, no card moving" do
      at(width, height)
      visit_big_screen
      cards = rects_of("#board [data-board-card]")
      open_settings
      menu = rect("#settings_menu")
      button = rect('button[aria-label="Settings"]')
      board = rect("#board")
      expect(menu["top"]).to be >= 0
      expect(menu["left"]).to be >= 0
      expect(width - menu["right"]).to be_within(0.5).of(12)
      expect(button["top"] - menu["bottom"]).to be_within(0.5).of(8)
      expect(menu["left"] < board["right"] && menu["top"] < board["bottom"]).to be(true)
      expect(rects_of("#board [data-board-card]")).to eq(cards)
      expect_no_page_scroll
    end
  end
end
