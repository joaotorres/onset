# Shared by spec/system/tv_screen/: the four windows the TV screen fits (SPEC, TV screen, Size) and what a fit means.
TV_SIZES = [[1920, 1080], [1920, 980], [1536, 780], [1280, 720]].freeze

RSpec.shared_context "tv screen" do
  include_context "resizable window"

  # Each selector's boxes against the safe margin, 5% of the screen on every side, and against each other.
  # A selector matching nothing is a fault. Half a pixel is rounding.
  def tv_misfits(selectors)
    page.evaluate_script(<<~JS)
      (selectors => {
        const out = [], boxes = []
        const w = window.innerWidth, h = window.innerHeight
        selectors.forEach(s => {
          const found = [...document.querySelectorAll(s)]
          if (!found.length) out.push(`no ${s}`)
          found.forEach((e, i) => {
            const r = e.getBoundingClientRect()
            if (r.left < w * 0.05 - 0.5 || r.right > w * 0.95 + 0.5 || r.top < h * 0.05 - 0.5 || r.bottom > h * 0.95 + 0.5) out.push(`${s} ${i} ${r.left},${r.top},${r.right},${r.bottom} outside the margin of ${w}x${h}`)
            boxes.push([`${s} ${i}`, r])
          })
        })
        boxes.forEach(([a, r], i) => boxes.slice(i + 1).forEach(([b, q]) => {
          if (Math.min(r.right, q.right) - Math.max(r.left, q.left) > 0.5 && Math.min(r.bottom, q.bottom) - Math.max(r.top, q.top) > 0.5) out.push(`${a} overlaps ${b}`)
        }))
        return out
      })(#{selectors.to_json})
    JS
  end

  # `share` of the window's height, in px: the TV screen's sizes are in vh.
  def vh(share) = page.evaluate_script("window.innerHeight") * share / 100.0

  def css(selector, property) = page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json})")

  # The two spreads of a control's focus ring: [gap color, gap px, ring color, ring px], or nil without one.
  def ring(selector)
    shadow = css(selector, "box-shadow")
    parts = shadow.scan(/(rgb\([^)]*\)) 0px 0px 0px ([\d.]+)px/)
    parts.flat_map { |color, spread| [color, spread.to_f] } if parts.size == 2
  end

  def expect_ring(selector, ground)
    gap_color, gap, ring_color, reach = ring(selector)
    expect([gap_color, ring_color]).to eq([ground, "rgb(147, 197, 253)"])
    expect(gap).to be_within(0.1).of(vh(0.5))
    expect(reach).to be_within(0.1).of(vh(1.1))
  end

  # The remote's or the keyboard's keys, wherever the focus is.
  def keys(*list) = page.driver.browser.action.send_keys(*list).perform
end
