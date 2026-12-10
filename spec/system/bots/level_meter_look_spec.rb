require "rails_helper"

# DESIGN v21, Components > Level control, Roster variant: spot checks on the host's computer roster in both themes. At rest
# a 1px strong border, no fill, filled bars in body text and empty bars a step dimmer; on hover the raised borderless fill
# and filled bars in primary text, the border and empty bars unchanged; keyboard focus the 2px blue-500 outline at 2px.
RSpec.describe "The level meter's look", type: :system do
  include_context "big screen theme"

  let(:transparent) { "rgba(0, 0, 0, 0)" }

  def bar_fill(bot, kind)
    page.evaluate_script("getComputedStyle(document.querySelector('#bot-level-#{bot.id} [data-level-bar=#{kind}]')).fill")
  end

  def check_look(theme, border:, filled:, empty:, hover_fill:, hover_filled:)
    game = host_joins
    bot = game.add_bot!("medium")
    theme_cookie!(theme)
    visit game_controller_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all, count: 2)
    control = find("#bot-level-#{bot.id}")

    expect(style_of(control, "background-color")).to eq(transparent)
    expect(style_of(control, "border-top-color")).to eq(color(border))
    expect(style_of(control, "border-top-width")).to eq("1px")
    expect(bar_fill(bot, "filled")).to eq(color(filled))
    expect(bar_fill(bot, "empty")).to eq(color(empty))

    control.hover
    expect(style_of(control, "background-color")).to eq(color(hover_fill))
    expect(style_of(control, "border-top-color")).to eq(color(border))
    expect(bar_fill(bot, "filled")).to eq(color(hover_filled))
    expect(bar_fill(bot, "empty")).to eq(color(empty))

    find("body").send_keys(:tab) until page.evaluate_script("document.activeElement.id") == "bot-level-#{bot.id}"
    expect(style_of(control, "outline-color")).to eq(color("blue-500"))
    expect(style_of(control, "outline-width")).to eq("2px")
    expect(style_of(control, "outline-offset")).to eq("2px")
  end

  before { resize(1280, 800) }

  it "takes the dark values" do
    check_look("dark", border: "gray-700", filled: "gray-300", empty: "gray-600", hover_fill: "gray-800", hover_filled: "gray-50")
  end

  it "takes the light values" do
    check_look("light", border: "gray-300", filled: "gray-700", empty: "gray-400", hover_fill: "gray-200", hover_filled: "gray-900")
  end
end
