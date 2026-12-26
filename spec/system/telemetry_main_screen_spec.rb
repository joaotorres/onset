require "rails_helper"

# SPEC §17: the Back to the main screen link sends main_screen_opened once, with the screen and the room's status as
# that screen shows it, as a beacon.
RSpec.describe "Telemetry, main_screen_opened", type: :system do
  include_context "telemetry"

  let(:beacon) { {"transport" => "sendBeacon", "send_instantly" => true} }
  let(:game) { Game.create! }

  # Taps the link and stays on the page, so the recorded calls can be read.
  def expect_sent_once(screen, status)
    expect(page).to have_link("Back to the main screen", href: "/", count: 1)
    page.execute_script(<<~JS)
      window.tracked = []
      window.posthog = { capture: (name, props, opts) => window.tracked.push([name, props, opts]) }
      if (!window.staying) window.addEventListener("click", e => e.preventDefault())
      window.staying = true
    JS
    click_link "Back to the main screen"
    sent = page.evaluate_script("window.tracked.filter(t => t[0] === 'main_screen_opened')")
    expect(sent).to eq([["main_screen_opened", {"screen" => screen, "status" => status}, beacon]])
  end

  it "is sent from the big screen with the state it shows, waiting, playing and ended, with no reload between" do
    2.times { create_player(game, last_seen_at: Time.current) }
    visit game_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    expect_sent_once("big_screen", "waiting")

    game.start!
    expect(page).to have_css("[data-playing-board]")
    expect(page).to have_css("#announcement[data-announce-status=playing]")
    expect_sent_once("big_screen", "playing")

    game.reload.update!(status: :ended)
    expect(page).to have_css("[data-ended-board]")
    expect_sent_once("big_screen", "ended")
  end

  it "is sent from the player screen once the game has ended" do
    create_player(game, name: "Bob", score: 1)
    join_as("Ada", code: game.code)
    game.reload.update!(status: :ended)
    expect(page).to have_css("#main_screen_link")
    expect_sent_once("player", "ended")
  end
end
