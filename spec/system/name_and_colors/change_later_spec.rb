require "rails_helper"

# SPEC, Accounts, Name and colors (Changing them later) and Stats.
RSpec.describe "Name and colors, changing them later", type: :system do
  include_context "name and colors page"

  it "keeps the stored order on a Save with no change, opened from the stats page" do
    User.create!(email_address: "ada@example.com", last_player_name: "Ada", preferred_colors: [presets[3], presets[0]])
    log_in_by_code(return_to: stats_path)
    expect(page).to have_css("h1", text: "Your stats")
    expect(page).to have_css("ol[aria-label='Preferred colors'] li[role=img]", count: 2)

    click_link "Change name and colors"
    expect(page).to have_current_path(edit_account_path)
    expect(find_field("Your name").value).to eq("Ada")
    expect(hidden).to eq([presets[3], presets[0]])
    click_button "Save"
    expect(page).to have_css("h1", text: "Your stats")
    expect(User.find_by!(email_address: "ada@example.com").preferred_colors).to eq([presets[3], presets[0]])
  end
end
