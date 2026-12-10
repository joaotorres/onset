require "rails_helper"

# DESIGN v10, Components > Remove control and Shared: Rules added in v10: spot checks in both themes, on the big screen
# and on the host's player screen: transparent at rest in secondary text, a raised borderless fill and primary glyph on
# hover, the 2px blue-500 outline at 2px offset on keyboard focus, never red or green.
RSpec.describe "The remove control's look", type: :system do
  include_context "big screen theme"

  let(:transparent) { "rgba(0, 0, 0, 0)" }

  def control(bot) = find("#remove_bot_#{bot.id}")

  def focus_by_keyboard(bot)
    find("body").send_keys(:tab) until page.evaluate_script("document.activeElement.id") == "remove_bot_#{bot.id}"
  end

  # Every computed color of the control with any opacity, none of them in the red or green hues of the palette
  # (Tailwind only defines the color variables a page uses, so the hue is read off the painted pixel).
  def expect_never_red_or_green(element, state)
    hues = page.evaluate_script(<<~JS, element)
      (() => {
        const style = getComputedStyle(arguments[0])
        const canvas = document.createElement("canvas")
        canvas.width = canvas.height = 1
        const ctx = canvas.getContext("2d", {willReadFrequently: true})
        const out = {}
        for (const property of ["color", "background-color", "outline-color", "border-top-color", "border-bottom-color", "border-left-color", "border-right-color"]) {
          ctx.clearRect(0, 0, 1, 1)
          ctx.fillStyle = "#000"
          ctx.fillStyle = style.getPropertyValue(property)
          ctx.fillRect(0, 0, 1, 1)
          const [r, g, b, a] = ctx.getImageData(0, 0, 1, 1).data
          const max = Math.max(r, g, b), min = Math.min(r, g, b)
          let hue = 0
          if (max !== min) {
            const d = max - min
            hue = max === r ? ((g - b) / d + 6) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4
            hue *= 60
          }
          out[property] = {a, hue, saturated: (max - min) / 255 > 0.25}
        }
        return out
      })()
    JS
    hues.each do |property, c|
      next if c["a"].zero? || !c["saturated"]
      expect(c["hue"]).to be_between(180, 330), "#{property} is red or green (hue #{c["hue"]}) #{state}"
    end
  end

  def check_look(open_screen, theme, hover_fill:, hover_glyph:, rest_glyph:)
    bot = open_screen.call
    theme_cookie!(theme)
    open_screen.call
    element = control(bot)

    expect(style_of(element, "background-color")).to eq(transparent)
    expect(style_of(element, "color")).to eq(color(rest_glyph))
    expect_never_red_or_green(element, "at rest")

    focus_by_keyboard(bot)
    element = control(bot)
    expect(style_of(element, "outline-color")).to eq(color("blue-500"))
    expect(style_of(element, "outline-width")).to eq("2px")
    expect(style_of(element, "outline-offset")).to eq("2px")
    expect_never_red_or_green(element, "focused")
    page.execute_script("document.activeElement.blur()")

    element = control(bot)
    element.hover
    expect(style_of(element, "background-color")).to eq(color(hover_fill))
    expect(style_of(element, "color")).to eq(color(hover_glyph))
    expect(style_of(element, "border-top-width")).to eq("0px")
    expect_never_red_or_green(element, "hovered")
  end

  let(:big_screen) do
    lambda do
      @game ||= host_big_screen
      @bot ||= @game.add_bot!("easy")
      visit game_path(@game.code)
      expect(page).to have_css("#remove_bot_#{@bot.id}")
      expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
      @bot
    end
  end

  let(:player_screen) do
    lambda do
      @game ||= host_joins
      @bot ||= @game.add_bot!("easy")
      visit game_controller_path(@game.code)
      expect(page).to have_css("#remove_bot_#{@bot.id}")
      expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all, count: 2)
      @bot
    end
  end

  before { resize(1280, 800) }

  it "takes the dark values on the big screen" do
    check_look(big_screen, "dark", hover_fill: "gray-800", hover_glyph: "white", rest_glyph: "gray-400")
  end

  it "takes the light values on the big screen" do
    check_look(big_screen, "light", hover_fill: "gray-200", hover_glyph: "gray-900", rest_glyph: "gray-600")
  end

  it "takes the dark values on the host's player screen" do
    check_look(player_screen, "dark", hover_fill: "gray-800", hover_glyph: "gray-50", rest_glyph: "gray-400")
  end

  it "takes the light values on the host's player screen" do
    check_look(player_screen, "light", hover_fill: "gray-200", hover_glyph: "gray-900", rest_glyph: "gray-600")
  end
end
