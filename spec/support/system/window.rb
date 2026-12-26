# The page's scroll numbers: [scrollHeight, innerHeight, scrollWidth, innerWidth].
PAGE_SCROLL_JS = "() => [document.documentElement.scrollHeight, window.innerHeight, document.documentElement.scrollWidth, window.innerWidth]".freeze

# How far the page and main overflow: [height, width, main's height], all 0 when nothing does.
OVERFLOW_JS = <<~JS.freeze
  () => {
    const [height, innerHeight, width, innerWidth] = (#{PAGE_SCROLL_JS})()
    const m = document.querySelector("main")
    return [height - innerHeight, width - innerWidth, m.scrollHeight - m.clientHeight]
  }
JS

# Headless Chrome with a viewport the spec can resize. The next example's driven_by puts the default back
# (ChromeDriverDefaults, restore_window).
RSpec.shared_context "resizable window" do
  before { driven_by :selenium, using: :headless_chrome }

  # The viewport at exactly width x height. Emulated, not a real window resize: headless Chrome on macOS opens no
  # window under 500px wide and sizes the window, not the viewport, so a real one had to be padded and waited for.
  def resize(width, height)
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: width, height: height, deviceScaleFactor: 1, mobile: false)
  end
  alias_method :emulate_viewport, :resize

  def rect(selector)
    page.evaluate_script("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return {left: r.left, right: r.right, top: r.top, bottom: r.bottom, width: r.width, height: r.height}; })()")
  end

  # The page itself, and main inside it (h-dvh, overflow hidden), must not overflow.
  def overflow = page.evaluate_script("(#{OVERFLOW_JS})()")

  def page_scroll = page.evaluate_script("(#{PAGE_SCROLL_JS})()")

  # Sideways scroll only: pixels the page is wider than the window.
  def horizontal_scroll
    _, _, scroll_width, inner_width = page_scroll
    scroll_width - inner_width
  end

  # The player screen's waiting roster scrolls inside itself (SPEC §8, state 1 Waiting; DESIGN v23).
  def roster_scrolls? = page.evaluate_script("(() => { const r = document.querySelector('[data-roster]'); return r.scrollHeight > r.clientHeight; })()")

  # The selectors whose element is missing or not wholly inside the viewport.
  def outside_viewport(*selectors)
    page.evaluate_script(<<~JS)
      #{selectors.to_json}.filter(s => {
        const el = document.querySelector(s)
        if (!el) return true
        const r = el.getBoundingClientRect()
        return r.top < 0 || r.left < 0 || r.bottom > window.innerHeight || r.right > window.innerWidth
      })
    JS
  end

  def expect_no_page_scroll
    scroll_height, inner_height, scroll_width, inner_width = page_scroll
    expect(scroll_height).to eq(inner_height)
    expect(scroll_width).to eq(inner_width)
  end
end
