require "rails_helper"

# Canary for the test browser setup (spec/support/system/chrome_driver.rb and
# jt-playbook TOOLCHAIN.md, "The test browser checklist"): fails by name when a
# CI-only difference comes back.
RSpec.describe "Test browser", type: :system do
  before do
    driven_by :selenium, using: :headless_chrome
    visit root_path
  end

  def matches?(query) = page.evaluate_script("matchMedia(#{query.to_json}).matches")

  it "has the fixed window width" do
    expect(page.evaluate_script("window.innerWidth")).to eq(ChromeDriverDefaults::WINDOW_SIZE.first)
  end

  it "prefers the light color scheme" do
    expect(matches?("(prefers-color-scheme: light)")).to be(true)
  end

  it "reports a hover-capable pointer" do
    expect(matches?("(hover: hover)")).to be(true)
  end

  it "reserves no scrollbar gutter, after a visit and a Turbo navigation" do
    expect(page.evaluate_script("document.documentElement.clientWidth")).to eq(page.evaluate_script("window.innerWidth"))
    page.execute_script("Turbo.visit('/?again=1')")
    expect(page).to have_current_path("/?again=1")
    expect(page.evaluate_script("document.documentElement.clientWidth")).to eq(page.evaluate_script("window.innerWidth"))
  end

  it "is Chrome for Testing outside CI, never the Chrome someone browses with",
    unless: ENV["CI"] || ENV["SE_FORCE_BROWSER_DOWNLOAD"] == "false" do
    command = page.driver.browser.execute_cdp("Browser.getBrowserCommandLine")["arguments"]
    expect(command.first).to end_with("/Google Chrome for Testing")
  end

  it "takes chromedriver's unknown error for a node of a page just left as stale, and no other" do
    left = 'unhandled inspector error: {"code":-32000,"message":"Node with given id does not belong to the document"}'
    answer = ->(message) { Selenium::WebDriver::Remote::Response.new(500, "value" => {"error" => "unknown error", "message" => message}) }
    expect { answer.call(left) }.to raise_error(Selenium::WebDriver::Error::StaleElementReferenceError)
    expect { answer.call("cannot determine loading status") }.to raise_error(Selenium::WebDriver::Error::UnknownError)
  end
end
