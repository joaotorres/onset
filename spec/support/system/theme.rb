# Generic theme helpers for system specs (SPEC §10 Themes and Palette, §8
# Settings menu): the browser, computed styles and colors, the theme and
# card_colors cookies, the theme-color metas and a no-reload marker.
module ThemeHelpers
  # "#RRGGBB" to the computed "rgb(r, g, b)". Also ThemeHelpers.rgb, for
  # constants built at load time.
  def rgb(hex) = "rgb(#{hex.delete("#").scan(/../).map(&:hex).join(", ")})"
  module_function :rgb
  public :rgb
end

RSpec.shared_context "theme" do
  include ThemeHelpers

  before { driven_by :selenium, using: :headless_chrome }
  # Leave the next spec on the suite's default, light (chrome_driver.rb).
  after { emulate_color_scheme("light") }

  # "light" or "dark". Chrome cannot emulate a device with no preference: any
  # other value, "" included, falls back to the host's own appearance, dark on
  # one machine and light on another. See expect_dark_without_preference.
  def emulate_color_scheme(value)
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", media: "", features: [{name: "prefers-color-scheme", value: value}])
  end

  # A device with no preference gets dark (SPEC §10) when the page's styles
  # switch to light only under (prefers-color-scheme: light): a device that
  # does not report light keeps the dark values the "dark" examples check.
  def expect_dark_without_preference
    expect(color_scheme_queries).to eq(["(prefers-color-scheme: light)"])
  end

  # Every distinct media condition on the page's same-origin stylesheets that
  # names prefers-color-scheme, nested rules included.
  def color_scheme_queries
    page.evaluate_script(<<~JS)
      (() => {
        const found = new Set()
        const walk = rules => {
          for (const rule of rules) {
            if (rule.media && /prefers-color-scheme/.test(rule.media.mediaText)) found.add(rule.media.mediaText)
            if (rule.cssRules) walk(rule.cssRules)
          }
        }
        for (const sheet of document.styleSheets) {
          let rules
          try { rules = sheet.cssRules } catch { continue } // a cross-origin sheet, not the app's own
          walk(rules)
        }
        return [...found].sort()
      })()
    JS
  end

  # The computed value of a Tailwind color, through a probe on the page.
  def color(name)
    page.evaluate_script(<<~JS)
      (() => {
        const probe = document.createElement("div")
        probe.style.color = "var(--color-#{name})"
        document.body.append(probe)
        const value = getComputedStyle(probe).color
        probe.remove()
        return value
      })()
    JS
  end

  def style(selector, property)
    page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json})")
  end

  def style_of(element, property)
    page.evaluate_script("getComputedStyle(arguments[0]).getPropertyValue(#{property.to_json})", element)
  end

  # The computed value of a Tailwind color at an opacity, as Tailwind mixes it.
  def mix(name, percent)
    page.evaluate_script(<<~JS)
      (() => {
        const probe = document.createElement("div")
        probe.style.backgroundColor = "color-mix(in oklab, var(--color-#{name}) #{percent}%, transparent)"
        document.body.append(probe)
        const value = getComputedStyle(probe).backgroundColor
        probe.remove()
        return value
      })()
    JS
  end

  def color_scheme = style(":root", "color-scheme")

  def page_background = style("body > main", "background-color")

  # Cookies; the page must already be on the app's host.
  def cookie!(name, value) = page.driver.browser.manage.add_cookie(name: name, value: value, path: "/")

  def cookie(name) = page.driver.browser.manage.all_cookies.find { |c| c[:name] == name }

  def delete_cookie(name) = page.driver.browser.manage.delete_cookie(name)

  def theme_cookie!(value) = cookie!("theme", value)

  def light! = theme_cookie!("light")

  def colorblind! = cookie!("card_colors", "colorblind")

  def theme_cookie = cookie("theme")

  def card_colors_cookie = cookie("card_colors")

  # SPEC §8 Settings menu, "The year": the browser's cookie expires a year ahead.
  def expect_year_ahead(cookie)
    expect(cookie[:expires].to_time).to be_within(1.day).of(1.year.from_now)
  end

  # Each theme-color meta as [content, media], media nil with no attribute.
  def theme_color_metas
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll('meta[name="theme-color"]')].map(m => [m.content, m.getAttribute("media")])
    JS
  end

  # The content of the theme-color meta in effect: no media, or one that matches.
  def theme_color_in_effect
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll('meta[name="theme-color"]')].find(m => !m.media || matchMedia(m.media).matches).content
    JS
  end

  # Marks the window, so a later check proves the page was not reloaded.
  def mark_window = page.execute_script("window.__sameWindow = true")

  def expect_same_window = expect(page.evaluate_script("window.__sameWindow")).to be(true)

  # A data- attribute of <html> by its dataset name ("theme", "cardColors"),
  # nil when unset.
  def html_data(name) = page.evaluate_script("document.documentElement.dataset.#{name} ?? null")

  # Leaves for another site and comes back, proving the page was restored
  # from the back-forward cache by a window marker that survives. The block,
  # when given, waits for the page it came back to.
  def away_and_back
    mark_window
    visit "data:text/html,<p>away</p>"
    expect(page).to have_text("away")
    page.go_back
    yield if block_given?
    expect_same_window
  end
end
