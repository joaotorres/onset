# Shared by spec/system/catch_up/ (SPEC §7, A screen that missed a broadcast catches up): one browser whose streams
# can be held back or dropped, and which counts the times its page asks for the room's state.

# What each request of the page for the room's state meets, in order, before `replan` changes it: "fail" is no
# connection, "hold" waits for let_go, a number is an answer of that status, and past the list the server answers.
RECORD_ASKS_JS = <<~JS.freeze
  (() => {
    const later = window.setTimeout
    const real = window.fetch
    window.plan = []
    window.held = []
    window.waits = []
    window.speed = 1
    window.setTimeout = (run, ms, ...rest) => {
      window.waits.push(ms)
      return later(run, ms / window.speed, ...rest)
    }
    const count = (name) => {
      const page = document.documentElement
      page.dataset[name] = Number(page.dataset[name] || 0) + 1
    }
    const answered = (response) => {
      const text = response.text.bind(response)
      // The page renders an answer on the next frame: counted once that is over.
      response.text = () => text().finally(() => later(() => count("answers"), 100))
      return response
    }
    window.fetch = (url, options = {}) => {
      if (options.headers?.Accept !== "text/vnd.turbo-stream.html") return real(url, options)

      count("asks")
      const plan = window.plan.shift()
      if (plan === "fail") return Promise.reject(new TypeError("Failed to fetch"))
      if (typeof plan === "number") return Promise.resolve(new Response("", { status: plan }))
      if (plan !== "hold") return real(url, options).then(answered)

      return new Promise((resolve, reject) => {
        options.signal.addEventListener("abort", () => reject(new DOMException("Aborted", "AbortError")))
        // The answer is read from the server at once and kept: what happens next is not in it.
        real(url, options).then((response) => { window.held.push(() => resolve(answered(response))); count("held") }, () => {})
      })
    }
  })()
JS

# Every message to the server leaves 1.5 s late, so the page is up well before its streams are.
HOLD_SOCKET_JS = <<~JS.freeze
  window.WebSocket = class extends window.WebSocket {
    send(data) { setTimeout(() => super.send(data), 1500) }
  }
JS

RSpec.shared_context "catch up" do
  include_context "resizable window"

  before do
    resize(1440, 900)
    on_new_pages(RECORD_ASKS_JS)
  end

  # The browser is reused by the next example, so its scripts go with this one.
  after do
    @page_scripts.each { |id| page.driver.browser.execute_cdp("Page.removeScriptToEvaluateOnNewDocument", identifier: id) }
  end

  def on_new_pages(source)
    script = page.driver.browser.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: source)
    (@page_scripts ||= []) << script["identifier"]
  end

  def hold_streams = on_new_pages(HOLD_SOCKET_JS)

  def expect_streams_down = expect(page).to(have_no_css("turbo-cable-stream-source[connected]", visible: :all))

  # Every stream on the page is confirmed.
  def expect_streams_up
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all, wait: 5)
    expect(page).to have_no_css("turbo-cable-stream-source:not([connected])", visible: :all, wait: 5)
  end

  def drop_connection
    on_each_consumer("disconnect")
    expect_streams_down
  end

  def restore_connection
    on_each_consumer("connect")
    expect_streams_up
  end

  # The connection is down while the block runs.
  def while_dropped
    drop_connection
    yield
    restore_connection
  end

  def on_each_consumer(call)
    page.execute_script("document.querySelectorAll('turbo-cable-stream-source').forEach(source => source.subscription.consumer.#{call}())")
  end

  def replan(*plan) = page.execute_script("window.plan = arguments[0]", plan)

  def let_go = page.execute_script("window.held.splice(0).forEach(go => go())")

  def asks = page.evaluate_script("Number(document.documentElement.dataset.asks || 0)")

  def expect_asks(count) = expect(page).to(have_css("html[data-asks='#{count}']"))

  def expect_held = expect(page).to(have_css("html[data-held]"))

  # The answer number `count` since the page loaded has been rendered, or left alone.
  def expect_answers(count) = expect(page).to(have_css("html[data-answers='#{count}']"))

  # Gone from a region once anything redraws it.
  def mark(*ids) = page.execute_script("arguments[0].forEach(id => { document.getElementById(id).marked = true })", ids)

  def marked?(id) = page.evaluate_script("document.getElementById(#{id.to_json}).marked === true")
end
