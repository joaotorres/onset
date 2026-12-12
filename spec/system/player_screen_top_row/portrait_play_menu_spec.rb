require "rails_helper"

# SPEC §8 Settings menu, Opening it: in portrait during play the menu opens
# below the top row's button and ends above SET!, a room update leaves it open
# and a tap on SET! only closes it, at 375x667 with 8 players and 18 cards.
RSpec.describe "Player screen top row menu during play, portrait", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 375, 667

  it "opens the menu below the button, ending above SET!" do
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-card-id]", count: 18)
    expect_menu_below("idle") do |menu|
      expect(menu["bottom"]).to be < rect("[data-set-slot]")["top"]
    end
  end

  it "keeps the menu open through a room update, and a tap on SET! only closes it" do
    visit game_controller_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", count: 2, visible: :all)
    open_settings
    game.try_claim!(other)
    expect(page).to have_content("is calling SET!")
    expect(menu_open?).to be(true)

    game.release_claim!
    expect(page).to have_button("SET!")
    expect(menu_open?).to be(true)
    tap_on find("[data-set-slot] button")
    expect(page).to have_no_css("#settings_menu", visible: true)
    expect(Claim.count).to eq(1)
    expect(page).to have_button("SET!")
  end
end
