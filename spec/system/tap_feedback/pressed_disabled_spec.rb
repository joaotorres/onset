require "rails_helper"

# SPEC §8 Tap feedback; DESIGN v25, Components > Pressed look: disabled controls and plain text links take no pressed
# look; no control scales on press any more; iOS gets the passive touchstart listener that lets :active apply.
RSpec.describe "The pressed look, where it does not apply", type: :system do
  include_context "tap feedback"

  it "leaves Start game, a taken swatch, then the full room's add-bot buttons and Join unchanged while held" do
    in_theme(:dark)
    game = Game.create!
    create_player(game, name: "Ada", last_seen_at: Time.current)
    visit game_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    expect_unpressed(find("#start_game_button[disabled]"))

    visit join_game_players_path(game.code)
    expect_unpressed(find("label.cursor-not-allowed", match: :first))

    (game.players.count...8).each { game.add_bot!("easy") }
    visit game_path(game.code)
    expect_unpressed(find("#room_tile button[aria-label='Add Easy bot'][disabled]"))
    visit join_game_players_path(game.code)
    expect_unpressed(find("form[action$='/players'] button[type=submit][disabled]"))
  end

  it "leaves SET!, No Set and Submit unchanged while held when disabled" do
    in_theme(:light)
    game = Game.create!
    join_as("Ada", swatch: 0, code: game.code)
    me = game.players.first
    other = create_player(game, name: "Ben", last_seen_at: Time.current)
    game.start!
    game.update!(board: (0...12).to_a, deck: (12..80).to_a)

    game.try_claim!(other)
    visit game_controller_path(game.code)
    expect_unpressed(find("#set_button[disabled]"))
    expect_unpressed(find("#no_set_button[disabled]"))

    game.release_claim!
    game.try_claim!(me)
    visit game_controller_path(game.code)
    expect_unpressed(find("#submit_button[data-state=disabled]"))
  end

  it "gives plain text links no fill while held" do
    in_theme(:dark)
    visit root_path
    expect_unpressed(find_link("New to Set? How to play →"))
    click_button "Start a game"
    expect_unpressed(find_link("Use this screen as the big screen instead"))
  end

  it "scales no control on press, and listens to touchstart passively for iOS" do
    files = Dir["app/**/*.{erb,rb,js,css}"].select { |path| File.read(path).include?("active:scale-95") }
    expect(files).to eq([])
    expect(File.read("app/javascript/application.js")).to include('document.addEventListener("touchstart", () => {}, {passive: true})')
  end
end
