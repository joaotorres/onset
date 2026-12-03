# Shared by spec/system/telemetry*_spec.rb. PostHog never loads in test, so a
# stand-in posthog, installed before any page script, records what jtTrack forwards.
RSpec.shared_context "telemetry" do
  before { driven_by :selenium, using: :headless_chrome }

  def record_events
    page.driver.browser.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: <<~JS)
      window.tracked = []
      window.posthog = { capture: (name, props) => window.tracked.push([name, props]) }
    JS
  end

  # The same stand-in, keeping the options a beacon passes as capture's third argument.
  def record_beacons
    page.driver.browser.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: <<~JS)
      window.tracked = []
      window.posthog = { capture: (name, props, opts) => window.tracked.push([name, props, opts]) }
    JS
  end

  def tracked = page.evaluate_script("window.tracked")
  def tracked_names = tracked.map(&:first)

  def join(name, swatch)
    fill_in "player[name]", with: name
    all("label.cursor-pointer")[swatch].click
    click_button "Join"
    expect(page).to have_content("You're in")
    expect(page).to have_css("turbo-cable-stream-source[connected]", count: 2, visible: :all)
  end
end
