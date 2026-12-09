require "rails_helper"

# DESIGN v16: Components > Account line; Screens > Join page, Continue. SPEC, Accounts, Claim profile.
RSpec.describe "Claim profile", type: :system do
  include_context "resizable window"

  let(:game) { Game.create! }
  let(:long_email) { "#{"ada.augusta.king.lovelace." * 4}notes@correspondence.example.co.uk" }

  def log_in_as(email)
    visit login_path
    fill_in "Email", with: email
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    fill_in "Login code", with: emailed_code
    click_button "Log in"
    expect(page).to have_content("Logged in as")
  end

  it "shows a guest the login line and returns to the join page after logging in" do
    resize(375, 667)
    visit join_game_players_path(game.code)
    expect(rect("#join_account_line")).to include("height" => be_within(0.5).of(44))
    click_link "Log in to count this game in your stats"
    fill_in "Email", with: "ada@example.com"
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    fill_in "Login code", with: emailed_code
    click_button "Log in"
    expect(page).to have_current_path(join_game_players_path(game.code))
    expect(page).to have_css("#join_account_line", text: "Playing as ada@example.com.")
  end

  it "shows the logged-in lines at 40px with a long email cut on one line, Join at the foot" do
    resize(375, 667)
    log_in_as(long_email)
    visit join_game_players_path(game.code)
    expect(rect("#join_account_line")["height"]).to be_within(0.5).of(40)
    expect(rect("#join_account_line p")["height"]).to be_within(0.5).of(20)
    expect(page).to have_css("#join_account_line p[title='#{long_email}']")
    expect(page.evaluate_script("document.documentElement.scrollWidth")).to eq(page.evaluate_script("window.innerWidth"))
    expect(rect("input[type=submit]")["bottom"]).to be < rect("#join_account_line")["top"]
  end

  it "continues as the same Player from a second browser, in a playing room" do
    resize(375, 667)
    log_in_as("ada@example.com")
    visit join_game_players_path(game.code)
    fill_in "Your name", with: "Ada"
    click_button "Join"
    expect(page).to have_current_path(game_controller_path(game.code))
    game.update_columns(status: Game.statuses.fetch("playing"))

    on(:second) do
      resize(375, 667)
      log_in_as("ada@example.com")
      visit join_game_players_path(game.code)
      expect(page).to have_content("You're in this room as Ada")
      expect(page).to have_no_field("Your name")
      sentence = rect("main p.text-center + form, main p.font-medium")
      button = rect("main form button")
      expect(button["height"]).to be_within(0.5).of(56)
      expect(button["top"] - sentence["bottom"]).to be_within(0.5).of(16)
      expect(rect("#join_account_line")["top"] - button["bottom"]).to be_within(0.5).of(8)
      click_button "Continue as Ada"
      expect(page).to have_current_path(game_controller_path(game.code))
    end
    expect(game.players.count).to eq(1)
  end
end
