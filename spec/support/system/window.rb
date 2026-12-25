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

# Headless Chrome with a window the spec can resize, put back to the default after.
RSpec.shared_context "resizable window" do
  before { driven_by :selenium, using: :headless_chrome }
  # Later specs expect the default window size.
  after do
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    page.driver.browser.manage.window.resize_to(1400, 1400)
  end

  # The viewport at exactly width x height, under the 500px that headless Chrome on macOS will not open a window at.
  def emulate_viewport(width, height)
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: width, height: height, deviceScaleFactor: 1, mobile: false)
  end

  def resize(width, height)
    # macOS Chrome opens no window under 500px wide, Linux Chrome (CI) does: emulate a phone's width, so both lay out at it.
    return emulate_viewport(width, height) if width < 500

    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    page.driver.browser.manage.window.resize_to(width, height)
    # Headless Chrome sizes the window, not the viewport: pad until the viewport matches.
    # Under load the first read can still be the old size, so read again until the viewport is the target.
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 10
    # The window reports its new size before the viewport does, and padding from such a read asks for a negative or
    # runaway size: pad only once the two agree. A headless window has no side borders, so their widths then match.
    loop do
      *inner, outer_width, outer_height = page.evaluate_script("[window.innerWidth, window.innerHeight, window.outerWidth, window.outerHeight]")
      break if inner == [width, height]
      raise "viewport stayed #{inner.join("x")}, not #{width}x#{height}" if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
      if inner[0] == outer_width && inner[1] <= outer_height
        page.driver.browser.manage.window.resize_to(width, height + outer_height - inner[1])
      end
      sleep 0.05
    end
  end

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
