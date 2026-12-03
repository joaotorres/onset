require "rails_helper"

# SPEC §8 Player screen, states 3 and 4; DESIGN v12, Components > players/controller/_status_panel:
# the caller's color changes no rectangle on a computer, and the claimer's own bar stays yellow.
RSpec.describe "Someone else claiming keeps the computer's rectangles", type: :system do
  include_context "player screen theme"
  include_context "player screen with 3 players and 12 cards", 375, 667

  it_behaves_like "keeps the player screen's rectangles", [1024, 640]

  it "keeps the claimer's own bar yellow-400 in both themes" do
    emulate_color_scheme("dark")
    play_state("claiming (mine)")
    visit game_controller_path(game.code)
    bar = "[data-status-slot] [role=status]"
    expect(page).to have_css(bar, text: "Your SET!")
    expect(style(bar, "background-color")).to eq(color("yellow-400"))
    page.execute_script("document.documentElement.dataset.theme = 'light'")
    expect(style(bar, "background-color")).to eq(color("yellow-400"))
    expect(page).to have_no_css("[data-caller]")
  end
end
