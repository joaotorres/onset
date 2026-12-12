require "rails_helper"

# SPEC §8 Settings menu and Player screen: the menu opening below the top row's
# settings button turns the screen light with no reload, at 375x667. Where the
# button sits: spec/system/player_screen_top_row/.
RSpec.describe "Settings button on the player screen, portrait", type: :system do
  include_context "player screen theme"
  include_context "player screen with 8 players and 18 cards", 375, 667

  it "opens the menu below the button and turns the screen light with no reload" do
    emulate_color_scheme("dark")
    visit game_controller_path(game.code)
    expect(page_background).to eq(color("gray-950"))
    mark_window
    open_settings
    menu = rect("#settings_menu")
    button = rect('button[aria-label="Settings"]')
    expect(menu["top"] - button["bottom"]).to be_within(1).of(8)
    expect(menu["right"]).to be_within(1).of(button["right"])
    expect(menu["bottom"]).to be <= page.evaluate_script("window.innerHeight")

    find("label", text: "Light").click
    expect(page_background).to eq(color("gray-50"))
    expect_same_window
    expect(overflow).to eq([0, 0, 0])
  end
end
