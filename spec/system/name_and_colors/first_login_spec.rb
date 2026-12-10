require "rails_helper"

# SPEC, Accounts, Name and colors (When it is asked, Save); §8 Join page.
RSpec.describe "Name and colors, first login", type: :system do
  include_context "name and colors page"

  it "walks a first login through the page to Save, the join page then joining straight in with the name and the first color" do
    game = Game.create!
    first_login(return_to: join_game_players_path(game.code))
    expect(find_field("Your name").value).to be_blank
    expect(hidden).to be_empty

    fill_in "Your name", with: "Ada L"
    tap_swatch(3)
    tap_swatch(2)
    click_button "Save"

    expect(page).to have_current_path(game_controller_path(game.code))
    expect(page).to have_css("#controller_status")
    expect(game.players.sole).to have_attributes(name: "Ada L", color: presets[2])
    expect(tracked_names).to eq(%w[login_code_requested logged_in name_and_colors_saved player_joined])
    expect(tracked[2]).to eq(["name_and_colors_saved", {"first_time" => true, "color_count" => 2}])
    expect(tracked.to_json).not_to include("Ada L")

    ada = User.find_by!(email_address: "ada@example.com")
    expect(ada.preferred_colors).to eq([presets[2], presets[1]])
  end
end
