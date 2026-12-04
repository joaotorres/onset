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
end
