require "rails_helper"

# SPEC Forfeit, The notice; §8 Views & UX, Announcements; DESIGN v29: each screen's live region reads "Alex forfeited"
# when the notice appears and nothing when it goes. The band's fit is in forfeit_notice_fit_spec.rb.
RSpec.describe "The forfeit notice", type: :system do
  include ActiveSupport::Testing::TimeHelpers

  before { driven_by :selenium, using: :headless_chrome }

  let(:region) { "main > [role=status]" }

  def region_text = page.evaluate_script("document.querySelector('#{region}').textContent")

  def expect_region(text) = expect(page).to have_css(region, exact_text: text, visible: :all)

  def connected = expect(page).to have_css("turbo-cable-stream-source[connected]", minimum: 1, visible: :all)

  let!(:room) { host_joins("Alice") }
  let!(:bob) { create_player(room, name: "Bob", last_seen_at: Time.current) }
  let!(:cat) { create_player(room, name: "Cat", last_seen_at: Time.current) }
  let!(:dan) { create_player(room, name: "Dan", last_seen_at: Time.current) }

  before do
    room.start!
    visit game_controller_path(room.code)
    connected
    on("big") do
      visit game_path(room.code)
      connected
    end
  end

  it "reads the forfeit on both screens, and nothing more when the notice goes" do
    room.forfeit!(bob)
    expect(page).to have_css("[data-forfeit-notice]", text: /Bob\s+forfeited/)
    expect_region("Bob forfeited")
    on("big") do
      expect(page).to have_css("[data-band-panel='forfeited']", text: "Bob forfeited")
      expect_region("Bob forfeited")
    end

    travel_to(Time.current + (Game::RESULT_TIME + 1).seconds, with_usec: true) do
      ClearForfeitNoticeJob.perform_now(room)
      expect(page).to have_no_css("[data-forfeit-notice]")
      expect_region("")
      on("big") do
        expect(page).to have_no_css("[data-band-panel='forfeited']")
        expect_region("")
      end
    end
  end

  it "keeps the fade under reduced motion" do
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [{name: "prefers-reduced-motion", value: "reduce"}])
    room.forfeit!(bob)
    expect(page).to have_css("[data-forfeit-notice].forfeit-notice-fade")
    expect(page.evaluate_script("getComputedStyle(document.querySelector('[data-forfeit-notice]')).animationName")).to eq("forfeit-notice-fade-out")
    expect(page.evaluate_script("getComputedStyle(document.querySelector('[data-forfeit-notice]')).animationDuration")).to eq("5s")
  end
end
