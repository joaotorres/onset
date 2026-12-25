# Shared by spec/system/tv_screen/: counts the state requests the TV's page has finished, whatever their answer, in
# data-polls on its html element. A spec waits on that count, never on the clock.
RSpec.shared_context "tv polls" do
  include_context "tv screen"

  # The page's timers run this many times faster.
  let(:tv_speed) { 1 }
  # Its requests' timeouts, apart: a request a spec holds must not give up while a busy machine gets to its answer.
  let(:tv_timeout_speed) { 1 }

  before do
    bridge = page.driver.browser
    @polls_script = bridge.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: <<~JS)
      (() => {
        const speed = #{tv_speed}
        const later = window.setTimeout
        window.setTimeout = (run, ms) => later(run, ms / speed)

        const timeout = Object.getOwnPropertyDescriptor(XMLHttpRequest.prototype, "timeout")
        Object.defineProperty(XMLHttpRequest.prototype, "timeout", {
          get() { return timeout.get.call(this) },
          set(ms) {
            window.timeoutAsked = ms
            timeout.set.call(this, ms / #{tv_timeout_speed})
          }
        })

        const open = XMLHttpRequest.prototype.open
        XMLHttpRequest.prototype.open = function (method, url, ...rest) {
          if (url.endsWith("/state")) this.addEventListener("loadend", () => later(() => {
            const page = document.documentElement
            page.dataset.polls = Number(page.dataset.polls || 0) + 1
          }))
          return open.call(this, method, url, ...rest)
        }
      })()
    JS
  end

  after { page.driver.browser.execute_cdp("Page.removeScriptToEvaluateOnNewDocument", identifier: @polls_script["identifier"]) }

  # Gone from the window after a load of any page.
  def mark_page = page.execute_script("window.samePage = true")

  def same_page? = page.evaluate_script("window.samePage === true")

  def polls = page.evaluate_script("Number(document.documentElement.dataset.polls || 0)")

  # `count` more state requests finished, from now. What lets them finish goes in the block: after the count is read,
  # or one that finished in between would never be counted.
  def wait_for_polls(count)
    target = polls + count
    yield if block_given?
    expect(page).to have_css("html", wait: 2 + count) { |html| html["data-polls"].to_i >= target }
  end
end
