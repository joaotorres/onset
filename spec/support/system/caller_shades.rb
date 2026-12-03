# Shared by spec/system/caller_shades/layout_*_spec.rb, in a "player screen" context: someone
# else's claim moves neither the status slot, the SET! ring nor the board.
RSpec.shared_examples "keeps the player screen's rectangles" do |*sizes|
  def rects_now = ["[data-status-slot]", "[data-set-slot]", "[data-board]"].map { |s| rect(s).values_at("left", "top", "width", "height") }

  sizes.each do |width, height|
    it "keeps the status slot, the SET! ring and the board in place at #{width}x#{height}" do
      resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-card-id]", count: 12)
      before = rects_now
      play_state("someone else claiming")
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-status-slot] [data-caller]")
      expect(rects_now).to eq(before)
    end
  end
end

# Shared by spec/system/caller_shades/: the caller's shades (DESIGN v12, Shared: Tokens,
# Caller shades) as the page computes them, and the contrast the design holds them to
# (SPEC §10, Visual system). The preset tables are CallerShadeTables.
RSpec.shared_context "caller shades" do
  include_context "pick ring"

  def band = "#announcement [data-caller]"

  def panel = "[data-status-slot] [data-caller]"

  def set_slot = "[data-set-slot][data-caller]"

  # Paints each CSS color in turn on a 1px canvas and returns the result as [r, g, b]: one
  # color reads it as drawn, a ground then a tint composites the tint on that ground.
  def paint(*colors)
    page.evaluate_script(<<~JS)
      (() => {
        const canvas = document.createElement("canvas")
        canvas.width = canvas.height = 1
        const ctx = canvas.getContext("2d", {willReadFrequently: true})
        for (const c of #{colors.to_json}) { ctx.fillStyle = "#000"; ctx.fillStyle = c; ctx.fillRect(0, 0, 1, 1) }
        return [...ctx.getImageData(0, 0, 1, 1).data].slice(0, 3)
      })()
    JS
  end

  def rgb_of(selector, property) = paint(style(selector, property))

  # The first color of a background-image gradient: the tint laid over a panel's surface.
  def gradient_color(selector)
    page.evaluate_script(<<~JS)
      ((s) => {
        const inner = s.slice(s.indexOf("(") + 1, -1)
        let depth = 0
        for (let i = 0; i < inner.length; i++) {
          if (inner[i] === "(") depth++
          else if (inner[i] === ")") depth--
          else if (inner[i] === "," && depth === 0) return inner.slice(0, i).trim()
        }
        return inner.trim()
      })(getComputedStyle(document.querySelector(#{selector.to_json})).backgroundImage)
    JS
  end

  # The 2px inset edge of a ring-2 ring-inset panel.
  def edge_rgb(selector) = shadows(selector).find { |s| s["spread"] == 2 }["rgb"]

  def page_ground = style("body > main", "background-color")

  # The band's fill over the page, and the panel's tint over its own surface.
  def band_fill = paint(page_ground, style(band, "background-color"))

  def panel_fill = paint(style(panel, "background-color"), gradient_color(panel))

  def expect_near(actual, expected, by: 2)
    expected = hex_rgb(expected) if expected.is_a?(String)
    expect(actual.zip(expected).map { |a, e| (a - e).abs }.max).to be <= by, "expected #{actual} to be near #{expected}"
  end

  # The formula of Shared: Tokens, Caller shades, in sRGB, for any hex.
  def blend(rgb, other, share) = rgb.zip(other).map { |a, b| (a * share + b * (1 - share)).round }

  def shade(hex, name, theme)
    c = hex_rgb(hex)
    case [name, theme]
    in [:ring, :dark] then c
    in [:ring, :light] then blend(c, [0, 0, 0], 0.7)
    in [:strong, :dark] then blend(c, [255, 255, 255], 0.7)
    in [:strong, :light] then blend(c, [0, 0, 0], 0.55)
    end
  end

  def tinted(hex, ground, theme) = blend(hex_rgb(hex), ground, (theme == :dark) ? 0.10 : 0.12)

  # WCAG contrast of two [r, g, b].
  def contrast(a, b)
    l1, l2 = [luminance(a), luminance(b)].sort.reverse
    (l1 + 0.05) / (l2 + 0.05)
  end

  def luminance(rgb)
    r, g, b = rgb.map do |v|
      s = v / 255.0
      (s <= 0.04045) ? s / 12.92 : ((s + 0.055) / 1.055)**2.4
    end
    0.2126 * r + 0.7152 * g + 0.0722 * b
  end

  # Sets --caller on every caller element on the page, as a claim by that color would.
  def caller_everywhere!(hex)
    page.execute_script("document.querySelectorAll('[data-caller]').forEach(e => e.style.setProperty('--caller', #{hex.to_json}))")
  end

  # The theme switched on the open page as the settings menu does, no new render.
  def switch_theme!(theme) = page.execute_script("document.documentElement.dataset.theme = #{theme.to_json}")

  # Every value the band shows, for one hex, checked against the shades of the theme.
  def expect_band_shades(hex, theme, strong:, ring:)
    ground = paint(page_ground)
    fill = band_fill
    expect_near(fill, tinted(hex, ground, theme))
    expect_near(edge_rgb(band), ring)
    name = rgb_of("#{band} p.font-display > span", "color")
    seconds = rgb_of("#{band} [data-countdown-target=display]", "color")
    progress = rgb_of("#{band} [data-countdown-target=ring]", "stroke")
    track = rgb_of("#{band} svg circle:first-child", "stroke")
    [name, seconds, progress].each { |c| expect_near(c, strong) }
    expect_rgb(track, page_rgb((theme == :dark) ? "gray-700" : "gray-300"))

    expect(contrast(name, fill)).to be >= 4.5, "#{hex} #{theme}: name #{contrast(name, fill).round(2)}"
    expect(contrast(edge_rgb(band), ground)).to be >= 3, "#{hex} #{theme}: edge on page"
    expect(contrast(edge_rgb(band), fill)).to be >= 3, "#{hex} #{theme}: edge on tint"
    expect(contrast(progress, track)).to be >= 3, "#{hex} #{theme}: progress on track"
  end

  # Every value the status panel and the SET! ring show, for one hex.
  def expect_panel_shades(hex, theme, strong:, ring:)
    surface = paint(style(panel, "background-color"))
    expect_rgb(surface, page_rgb((theme == :dark) ? "gray-900" : "white"))
    fill = panel_fill
    expect_near(fill, tinted(hex, surface, theme))
    border = rgb_of(panel, "border-top-color")
    expect(style(panel, "border-top-width")).to eq("2px")
    expect_near(border, ring)
    name = rgb_of("#{panel} p > span.font-bold", "color")
    expect_near(name, strong)
    expect_rgb(rgb_of("#{panel} > p:last-child", "color"), page_rgb((theme == :dark) ? "gray-300" : "gray-700"))
    progress = rgb_of("#{set_slot} [data-countdown-target=ring]", "stroke")
    track = rgb_of("#{set_slot} svg circle:first-child", "stroke")
    expect_near(progress, strong)
    expect_rgb(track, page_rgb((theme == :dark) ? "gray-800" : "gray-300"))

    ground = paint(page_ground)
    expect(contrast(name, fill)).to be >= 4.5, "#{hex} #{theme}: name #{contrast(name, fill).round(2)}"
    expect(contrast(border, ground)).to be >= 3, "#{hex} #{theme}: border on page"
    expect(contrast(border, fill)).to be >= 3, "#{hex} #{theme}: border on tint"
    expect(contrast(progress, track)).to be >= 3, "#{hex} #{theme}: progress on track"
  end
end
