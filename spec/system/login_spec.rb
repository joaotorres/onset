require "rails_helper"

# SPEC, Accounts: log in with an emailed code from the account links at the top, then log out.
RSpec.describe "Login", type: :system do
  include_context "telemetry"

  it "logs in from the landing's account links and logs out, each event sent once" do
    record_events
    visit root_path
    click_link "Log in"
    expect(page).to have_css("h1", text: "Log in to Onset")

    fill_in "Email", with: "Ada@Example.com"
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    expect(page).to have_content("We sent a code to ada@example.com.")
    expect(tracked_names).to eq(%w[login_code_requested])

    # Six digits typed: the field waits for Log in.
    fill_in "Login code", with: emailed_code
    expect(page).to have_css("h1", text: "Check your email")
    expect(page).to have_current_path(login_code_path)
    click_button "Log in"

    # A new account is asked for its name before the landing (SPEC, Accounts, Name and colors).
    expect(page).to have_css("h1", text: "Your name and colors")
    expect(tracked.last).to eq(["logged_in", {"method" => "code", "new_account" => true}])
    fill_in "Your name", with: "Ada"
    click_button "Save"

    expect(page).to have_css("#account_links", text: "Your stats")
    expect(page).to have_current_path(root_path)
    expect(tracked.last).to eq(["name_and_colors_saved", {"first_time" => true, "color_count" => 0}])

    click_button "Log out"
    expect(page).to have_link("Log in")
    expect(page).to have_no_content("ada@example.com")
    expect(page).to have_current_path(root_path)
    expect(tracked.last).to eq(["logged_out", {}])
    expect(tracked_names).to eq(%w[login_code_requested logged_in name_and_colors_saved logged_out])
    expect(tracked.to_json).not_to include("ada")
  end

  it "brings the browser back to How to play in a room after logging in from the top Log in" do
    game = Game.create!
    visit how_to_play_path(game: game.code)
    click_link "Log in"
    fill_in "Email", with: "ada@example.com"
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    fill_in "Login code", with: emailed_code
    click_button "Log in"
    expect(page).to have_css("h1", text: "Your name and colors")
    fill_in "Your name", with: "Ada"
    click_button "Save"
    expect(page).to have_css("#account_links button", text: "Log out")
    expect(page).to have_current_path(how_to_play_path(game: game.code))
    expect(page).to have_link("← Back", href: game_controller_path(game.code))
  end

  it "shows each error under its field without the browser's own bubble, keeping what was typed" do
    visit login_path
    click_button "Send code"
    expect(page).to have_css("#email_error", text: "Enter your email.")

    fill_in "Email", with: "ada.lovelace"
    click_button "Send code"
    expect(page).to have_css("#email_error", text: "That doesn't look like an email.")
    expect(page).to have_field("Email", with: "ada.lovelace")

    fill_in "Email", with: "ada@example.com"
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    typed = wrong_code
    fill_in "Login code", with: typed
    click_button "Log in"
    expect(page).to have_css("#login_code_error", text: "That code didn't work. Check it, or get a new one.")
    expect(page).to have_field("Login code", with: typed)

    click_link "Use a different email"
    expect(page).to have_css("h1", text: "Log in to Onset")
    expect(page).to have_field("Email", with: "ada@example.com")
  end
end
