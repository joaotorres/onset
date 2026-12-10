require "rails_helper"

# SPEC §17: the Back to the main screen link sends main_screen_opened once, with the screen, as a beacon.
RSpec.describe "Telemetry, main_screen_opened", type: :system do
  include_context "telemetry"

  it "is sent with the screen, as a beacon, when the link is tapped" do
    game = Game.create!
    create_player(game, name: "Bob", score: 1)
    on("phone") do
      visit join_game_players_path(game.code)
      join_as("Ada", swatch: 0)
    end
    game.players.find_by!(name: "Ada").update!(score: 2)
    game.reload.update!(status: :ended)

    # Stays on the page after the tap, so the recorded calls can be read.
    stay = "document.querySelector('#main_screen_link').addEventListener('click', e => e.preventDefault())"
    recorded = -> { page.evaluate_script("window.tracked.filter(t => t[0] === 'main_screen_opened')") }
    beacon = {"transport" => "sendBeacon", "send_instantly" => true}

    on("big") do
      record_beacons
      visit game_path(game.code)
      expect(page).to have_link("Back to the main screen", href: "/")
      page.execute_script(stay)
      click_link "Back to the main screen"
      expect(recorded.call).to eq([["main_screen_opened", {"screen" => "big_screen"}, beacon]])
    end

    on("phone") do
      expect(page).to have_link("Back to the main screen", href: "/")
      page.execute_script("window.tracked = []; window.posthog = { capture: (name, props, opts) => window.tracked.push([name, props, opts]) }")
      page.execute_script(stay)
      click_link "Back to the main screen"
      expect(recorded.call).to eq([["main_screen_opened", {"screen" => "player"}, beacon]])
    end
  end
end
