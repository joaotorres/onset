require "rails_helper"

# SPEC.md, Leaving after the game; DESIGN v15, Back to the main screen link: a visible focus outline on both screens.
RSpec.describe "Keyboard focus on the Back to the main screen link", type: :system do
  include_context "keyboard focus"

  let(:game) { Game.create! }

  def outline = page.evaluate_script("(() => { const s = getComputedStyle(document.querySelector('#main_screen_link')); return [s.outlineStyle, s.outlineWidth, s.outlineOffset, s.outlineColor]; })()")

  def tab_to_link
    page.driver.browser.action.send_keys(:tab).perform until focused_label == "Back to the main screen"
  end

  it "shows a 2px blue-500 outline offset 2px on the big screen" do
    create_player(game, name: "Ada", score: 3)
    create_player(game, name: "Bob", score: 1)
    game.update!(status: :ended)
    resize(1440, 900)
    visit game_path(game.code)
    expect(page).to have_link("Back to the main screen")
    tab_to_link
    expect(outline).to eq(["solid", "2px", "2px", "oklch(0.623 0.214 259.815)"]).or eq(["solid", "2px", "2px", "rgb(43, 127, 255)"])
  end

  it "shows it on the player screen" do
    visit join_game_players_path(game.code)
    fill_in "player[name]", with: "Ada"
    click_button "Join"
    expect(page).to have_current_path(game_controller_path(game.code))
    create_player(game, name: "Bob")
    game.update!(status: :ended)
    resize(375, 667)
    expect(page).to have_link("Back to the main screen")
    tab_to_link
    style, width, offset = outline
    expect([style, width, offset]).to eq(["solid", "2px", "2px"])
  end
end
