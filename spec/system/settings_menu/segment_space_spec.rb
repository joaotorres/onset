require "rails_helper"

# DESIGN v17, Settings menu: both segmented controls size their segments to
# their labels (auto columns) with 12px of highlight on each side of a label.
RSpec.describe "settings menu segment side space", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  # The emulated viewport outlives the example in a reused browser.
  after { page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride") }

  # Per segment label: its width, the text's insets and line count, and its track's fill.
  def segments
    page.evaluate_script(<<~JS)
      (() => {
        const menu = document.querySelector("#settings_menu")
        const labels = [...menu.querySelectorAll("fieldset label")]
        return {
          menu: menu.getBoundingClientRect().width,
          viewport: window.innerWidth,
          menuRight: menu.getBoundingClientRect().right,
          segments: labels.map((label) => {
            const walker = document.createTreeWalker(label, NodeFilter.SHOW_TEXT)
            let text
            while (walker.nextNode()) { if (walker.currentNode.textContent.trim()) text = walker.currentNode }
            const range = document.createRange()
            range.selectNodeContents(text)
            const t = range.getBoundingClientRect(), s = label.getBoundingClientRect()
            return {name: text.textContent.trim(), width: s.width, left: t.left - s.left, right: s.right - t.right, lines: range.getClientRects().length}
          }),
          tracks: [...menu.querySelectorAll("fieldset > div")].map((track) => {
            const cs = getComputedStyle(track), t = track.getBoundingClientRect()
            const kids = [...track.children].map((c) => c.getBoundingClientRect())
            const inner = t.width - parseFloat(cs.paddingLeft) - parseFloat(cs.paddingRight) - parseFloat(cs.borderLeftWidth) - parseFloat(cs.borderRightWidth)
            const gaps = parseFloat(cs.columnGap) * (kids.length - 1)
            return {inner, used: kids.reduce((sum, k) => sum + k.width, 0) + gaps}
          })
        }
      })()
    JS
  end

  def expect_space(measured, menu_width)
    expect(measured["menu"]).to be_within(0.5).of(menu_width)
    expect(measured["menuRight"]).to be <= measured["viewport"]
    measured["segments"].each do |s|
      expect(s["left"]).to be >= 12, "#{s["name"]} left inset #{s["left"]}"
      expect(s["right"]).to be >= 12, "#{s["name"]} right inset #{s["right"]}"
      expect(s["lines"]).to eq(1), "#{s["name"]} wraps"
    end
    measured["tracks"].each { |t| expect(t["used"]).to be_within(0.5).of(t["inner"]) }
  end

  def width_of(measured, name) = measured["segments"].find { |s| s["name"] == name }["width"]

  [["dark", "Dark"], ["light", "Light"]].each do |scheme, _|
    it "gives every label 12px a side at 1280x860 in the #{scheme} theme" do
      emulate_color_scheme(scheme)
      resize(1280, 860)
      visit root_path
      open_settings
      measured = segments
      expect_space(measured, 304)
      expect(width_of(measured, "Match device")).to be > width_of(measured, "Light")
      expect(width_of(measured, "Match device")).to be > width_of(measured, "Dark")
      expect(width_of(measured, "Color-blind")).to be > width_of(measured, "Classic")
    end
  end

  it "keeps 12px a side in a 288px menu at 320x640" do
    # Headless Chrome's window is at least 500px wide: emulate the 320px viewport.
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 320, height: 640, deviceScaleFactor: 1, mobile: false)
    visit root_path
    open_settings
    expect(segments["viewport"]).to eq(320), "viewport #{segments["viewport"]}"
    expect_space(segments, 288)
  end

  it "stays 304px wide at 375x667" do
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 375, height: 667, deviceScaleFactor: 1, mobile: false)
    visit root_path
    open_settings
    expect(segments["menu"]).to be_within(0.5).of(304)
  end
end
