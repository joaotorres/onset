require "rails_helper"

# SPEC §8 Settings menu (Name and colors) and Accounts, Joining straight in: the way out of a refused straight-in join.
RSpec.describe "Name and colors, from the settings menu", type: :system do
  include_context "name and colors page"

  it "goes from the join page to the name and colors page and back, joining straight in under the new name" do
    game = Game.create!
    game.players.create!(name: "Ada", color: presets[5])
    User.create!(email_address: "ada@example.com", last_player_name: "Ada", preferred_colors: [presets[3]])

    # the name is taken in the room, so the join is refused and the page shows
    log_in_by_code(return_to: join_game_players_path(game.code))
    expect(page).to have_content("Joining room")
    expect(page).to have_css("#player_name_error")
    expect(game.players.count).to eq(1)

    find('button[aria-label="Settings"]').click
    within("#settings_menu") { click_link "Name and colors" }
    expect(page).to have_css("h1", text: "Your name and colors")
    expect(page).to have_content("With a name and a color, opening a room's link joins you straight in.")
    fill_in "Your name", with: "Ada B"
    click_button "Save"

    expect(page).to have_current_path(game_controller_path(game.code))
    expect(page).to have_css("#controller_status")
    expect(game.players.find_by!(name: "Ada B").color).to eq(presets[3])
    expect(tracked.map(&:first)).to include("player_joined")
  end
end
