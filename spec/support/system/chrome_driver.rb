# On this Mac the specs run in Chrome for Testing, which Selenium downloads with its matching chromedriver. In the
# everyday Chrome, a headless one left by an interrupted run passed for it and could keep it from opening.
# CI keeps the Chrome Selenium finds there. Offline, "false" goes back to the everyday Chrome.
ENV["SE_FORCE_BROWSER_DOWNLOAD"] ||= "true" unless ENV["CI"]

# System specs render the same on this Mac and in CI (jt-playbook TOOLCHAIN.md,
# "system specs render the same here and in CI"). Every
# `driven_by :selenium, using: :headless_chrome` gets overlay-free scrollbars,
# a fixed window size and a light color scheme, whatever the host's
# appearance. A spec that needs dark or no preference emulates it itself.
module ChromeDriverDefaults
  WINDOW_SIZE = [1400, 1400].freeze

  def driven_by(driver, using: :chrome, screen_size: WINDOW_SIZE, options: {}, &capabilities)
    return super unless using == :headless_chrome

    super do |chrome_options|
      # macOS scrollbars overlay and take no width; Linux Chrome's take 15 px.
      chrome_options.add_argument("--hide-scrollbars")
      # Linux headless Chrome matches no (hover: hover), so hover looks inside it
      # never showed on CI. Report a hover-capable pointer everywhere.
      chrome_options.add_argument("--blink-settings=primaryHoverType=2,availableHoverTypes=2")
      # One renderer process for the app's pages, not a new one per visit: with eight browsers at once,
      # starting renderers took about a fifth of the suite's time.
      chrome_options.add_argument("--process-per-site")
      chrome_options.add_argument("--disable-site-isolation-trials")
      # Chrome for Testing turns on Chrome's field trials. With eight browsers at once one of them empties the
      # back-forward cache as memory runs short, so Back from another site reloaded the page. The everyday Chrome doesn't.
      chrome_options.add_argument("--disable-field-trial-config")
      capabilities&.call(chrome_options)
    end
    browser = page.driver.browser
    browser.execute_cdp(
      "Emulation.setEmulatedMedia",
      media: "", features: [{name: "prefers-color-scheme", value: "light"}]
    )
    hide_scrollbar_gutter(browser)
    restore_window(browser, screen_size)
  end

  # Capybara reuses the browser across examples, and `screen_size` only sizes
  # it when it opens: a spec that resized or emulated a phone viewport without
  # putting it back left the next file in that process at 500px wide. Every
  # example starts from the fixed size, whatever ran before it.
  def restore_window(browser, screen_size)
    browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    size = browser.manage.window.size
    browser.manage.window.resize_to(*screen_size) unless [size.width, size.height] == screen_size.to_a
  end

  # Chrome 158 on Linux keeps the gutter `scrollbar-gutter: stable` reserves
  # despite --hide-scrollbars, so pages lay out 15px narrower than the window.
  # No bar means no gutter: `scrollbar-width: none` on html, test browser only,
  # before each new document's first paint. Registered once per browser, since
  # Capybara reuses it across examples.
  HIDE_SCROLLBAR_GUTTER_JS = <<~JS.freeze
    (() => {
      const sheet = new CSSStyleSheet();
      sheet.replaceSync("html { scrollbar-width: none; }");
      document.adoptedStyleSheets = [...document.adoptedStyleSheets, sheet];
    })();
  JS
  GUTTER_HIDDEN = ObjectSpace::WeakMap.new

  def hide_scrollbar_gutter(browser)
    return if GUTTER_HIDDEN.key?(browser)

    browser.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: HIDE_SCROLLBAR_GUTTER_JS)
    GUTTER_HIDDEN[browser] = true
  end
end

# rspec-rails defines driven_by on each example group itself, so the module is
# prepended: an included one would sit behind it and never run.
RSpec.configure { |config| config.prepend ChromeDriverDefaults, type: :system }

# Capybara 3.40 resets the session between examples with
# `Storage.clearDataForOrigin origin: "*"`, which Chrome 158 refuses ("* is not
# a valid URL"), failing every system example. Clear the cookies for the whole
# browser and the rest for the app server's origin instead. Drop this once a
# Capybara release stops sending "*".
module ChromeStorageResetForAnyOrigin
  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    types = params[:storageTypes].to_s.split(",")
    super("Storage.clearCookies") if types.delete("cookies")
    server = Capybara.current_session.server
    return if types.empty? || server.nil?

    super(cmd, origin: server.base_url, storageTypes: types.join(","))
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend ChromeStorageResetForAnyOrigin

# A form posted without Turbo (the TV screen loads no script) swaps the page while Capybara may be reading the old
# one. Chromedriver mostly answers "stale element reference", which Capybara retries, but at times an unknown error
# with DevTools' own words for the same thing, which it raises. Name it stale, so it is retried too.
module ChromeStaleNodeError
  STALE = "Node with given id does not belong to the document"

  private

  def process_error
    error, message, backtrace = super
    error = "stale element reference" if error == "unknown error" && message.to_s.include?(STALE)
    [error, message, backtrace] if error
  end
end
Selenium::WebDriver::Remote::Response.prepend ChromeStaleNodeError
