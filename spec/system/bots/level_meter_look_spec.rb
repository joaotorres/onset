require "rails_helper"

# DESIGN v23, Components > Level control, Roster variant: spot checks on the host's computer roster in both themes. At rest
# the raised bordered fill of Copy link, filled bars in body text, empty bars a step dimmer and the cycle arrow in secondary
# text; on hover the hover fill and border, filled bars and the arrow in primary text, the empty bars unchanged; keyboard
# focus the 2px blue-500 outline at 2px.
RSpec.describe "The level meter's look", type: :system do
  include_context "big screen theme"

  def bar_fill(bot, kind)
    page.evaluate_script("getComputedStyle(document.querySelector('#bot-level-#{bot.id} [data-level-bar=#{kind}]')).fill")
  end

  def arrow_color(bot)
    page.evaluate_script("getComputedStyle(document.querySelector('#bot-level-#{bot.id} [data-level-arrow]')).color")
  end

  def check_look(theme, rest:, hover:, empty:)
    game = host_joins
    bot = game.add_bot!("medium")
    theme_cookie!(theme)
    visit game_controller_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all, count: 2)
    control = find("#bot-level-#{bot.id}")

    [[rest, -> {}], [hover, -> { control.hover }]].each do |look, act|
      act.call
      expect(style_of(control, "background-color")).to eq(color(look[:fill]))
      expect(style_of(control, "border-top-color")).to eq(color(look[:border]))
      expect(style_of(control, "border-top-width")).to eq("1px")
      expect(bar_fill(bot, "filled")).to eq(color(look[:filled]))
      expect(bar_fill(bot, "empty")).to eq(color(empty))
      expect(arrow_color(bot)).to eq(color(look[:arrow]))
    end

    find("body").send_keys(:tab) until page.evaluate_script("document.activeElement.id") == "bot-level-#{bot.id}"
    expect(style_of(control, "outline-color")).to eq(color("blue-500"))
    expect(style_of(control, "outline-width")).to eq("2px")
    expect(style_of(control, "outline-offset")).to eq("2px")
  end

  before { resize(1280, 800) }

  it "takes the dark values" do
    check_look("dark", empty: "gray-600",
      rest: {fill: "gray-800", border: "gray-700", filled: "gray-300", arrow: "gray-400"},
      hover: {fill: "gray-700", border: "gray-600", filled: "gray-50", arrow: "gray-50"})
  end

  it "takes the light values" do
    check_look("light", empty: "gray-400",
      rest: {fill: "gray-100", border: "gray-300", filled: "gray-700", arrow: "gray-600"},
      hover: {fill: "gray-200", border: "gray-300", filled: "gray-900", arrow: "gray-900"})
  end
end
