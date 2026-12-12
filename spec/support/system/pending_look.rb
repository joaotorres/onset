# Shared by spec/system/tap_feedback/pending_*: the pending look (SPEC §8 Tap
# feedback, DESIGN v25 Components > Pending look). The page's next fetch is
# held `delay` ms, then sent (`:send`), failed as a network error (`:reject`)
# or answered 429 (`:too_many`) or 204 (`:no_content`, an answer that needs
# no server, so a loaded machine cannot push it past 100 ms). Everything is measured in the page, so no
# Selenium round trip blurs the 100 ms.
PENDING_PROBE_JS = <<~JS
  (function(selector, delay, outcome, done) {
    const el = document.querySelector(selector)
    const real = window.fetch
    window.fetch = function(...args) {
      window.fetch = real
      return new Promise((resolve, reject) => setTimeout(() => {
        if (outcome === "reject") reject(new TypeError("Failed to fetch"))
        else if (outcome === "too_many") resolve(new Response("", {status: 429}))
        else if (outcome === "no_content") resolve(new Response(null, {status: 204}))
        else real.apply(window, args).then(resolve, reject)
      }, delay))
    }
    const size = () => { const r = el.getBoundingClientRect(); return [r.width, r.height] }
    const look = () => {
      const s = getComputedStyle(el), a = getComputedStyle(el, "::after")
      return {
        pending: el.hasAttribute("data-pending"), connected: el.isConnected, size: size(),
        fill: s.webkitTextFillColor, background: s.backgroundColor, focused: document.activeElement === el,
        children: [...el.children].map(c => [getComputedStyle(c).opacity, getComputedStyle(c).visibility]),
        text: el.textContent.trim(), label: el.getAttribute("aria-label"),
        spinner: a.content, animation: a.animationName, image: a.backgroundImage, mask: a.maskImage || a.webkitMaskImage,
        spinnerSize: [a.width, a.height], fontSize: s.fontSize, color: s.color, spinnerColor: a.backgroundColor
      }
    }
    const result = {rest: look(), restFrames: 0, url: location.pathname}
    let marked = false
    const frame = () => {
      if (el.isConnected && el.hasAttribute("data-pending")) marked = true
      else if (marked && el.isConnected) result.restFrames++
      if (!result.finished) requestAnimationFrame(frame)
    }
    requestAnimationFrame(frame)
    el.focus()
    el.click()
    setTimeout(() => { result.at50 = look() }, 50)
    setTimeout(() => { result.at150 = look() }, 150)
    const start = performance.now()
    const finish = () => {
      const settled = performance.now() - start > delay + 200 && (!el.isConnected || !el.hasAttribute("data-pending"))
      if (!settled && performance.now() - start < delay + 5000) return setTimeout(finish, 20)
      result.after = look()
      result.finished = true
      result.urlAfter = location.pathname
      done(result)
    }
    setTimeout(finish, 20)
  }).apply(null, arguments)
JS

RSpec.shared_context "pending look" do
  include_context "theme"
  include_context "resizable window"

  def probe(selector, delay: 500, outcome: :send)
    page.evaluate_async_script(PENDING_PROBE_JS, selector, delay, outcome.to_s)
  end

  # The control `look` is pending: its fill held, label and icons hidden but
  # still in the accessibility tree, the spinner centred, its box as at rest.
  def expect_pending(look, rest)
    expect(look["pending"]).to be(true)
    expect(look["size"]).to eq(rest["size"])
    expect(look["fill"]).to eq("rgba(0, 0, 0, 0)")
    expect(look["children"]).to all(eq(["0", "visible"]))
    expect(look["text"]).to eq(rest["text"])
    expect(look["label"]).to eq(rest["label"])
    expect(look["spinner"]).to eq('""')
    expect(look["focused"]).to be(true)
  end

  def expect_rest(look)
    expect(look["pending"]).to be(false)
    expect(look["spinner"]).to eq("none")
    expect(look["fill"]).not_to eq("rgba(0, 0, 0, 0)")
  end

  def reduce_motion!
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", media: "", features: [{name: "prefers-reduced-motion", value: "reduce"}])
  end

  def allow_motion!
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", media: "", features: [{name: "prefers-reduced-motion", value: ""}])
  end
end
