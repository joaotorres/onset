require "rails_helper"

# DESIGN v25, Shared: Rules added in v25 and Screens > Settings button placement (Big screen, small windows): the menu
# opens below the top-right button, its right edge on the button's, 8px under it, whole inside the window, over the
# board, never moving it.
RSpec.describe "Big screen on small windows, settings menu", type: :system do
  include_context "small big screen"

  before { play_long_names }

  {[844, 390] => nil, [640, 360] => nil, [375, 667] => 64, [667, 375] => 56}.each do |(width, height), top|
    it "opens the menu whole below the button over the board at #{width}x#{height}, no card moving" do
      at(width, height)
      visit_big_screen
      cards = rects_of("#board [data-board-card]")
      open_settings
      menu = rect("#settings_menu")
      button = rect('button[aria-label="Settings"]')
      board = rect("#board")
      expect(menu["top"]).to be >= 0
      expect(menu["left"]).to be >= 0
      expect(menu["bottom"]).to be <= height
      expect(menu["right"]).to be_within(0.5).of(button["right"])
      expect(menu["top"] - button["bottom"]).to be_within(0.5).of(8)
      expect(menu["top"]).to be_within(0.5).of(top) if top
      expect(menu["left"] < board["right"] && menu["bottom"] > board["top"]).to be(true)
      expect(rects_of("#board [data-board-card]")).to eq(cards)
      expect_no_page_scroll
    end
  end
end
