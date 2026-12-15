require "rails_helper"

# SPEC.md §8 Join page: a free swatch shows a blue-500 outline when keyboard focus reaches it.
RSpec.describe "Keyboard focus on the join page's color swatches", type: :system do
  include_context "keyboard focus"

  let(:game) { Game.create! }

  def label_outline(selector)
    page.evaluate_script("(() => { const s = getComputedStyle(document.querySelector('#{selector}').closest('label')); return [s.outlineStyle, s.outlineWidth]; })()")
  end

  it "draws a 2px solid outline on the focused swatch's label and none with focus on the name field" do
    resize(375, 667)
    visit join_game_players_path(game.code)
    expect(page).to have_field("Your name")
    page.driver.browser.action.send_keys(:tab).perform
    expect(page.evaluate_script("document.activeElement.name")).to eq("player[color]")
    expect(label_outline("input[id^=color_]:checked")).to eq(["solid", "2px"])
    expect(page.evaluate_script("document.activeElement.checked")).to be(true)
    focus("#player_name")
    expect(page.evaluate_script("document.activeElement.id")).to eq("player_name")
    expect(label_outline("input[id^=color_]:checked").first).to eq("none")
  end
end
