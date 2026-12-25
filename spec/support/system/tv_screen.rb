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
end
