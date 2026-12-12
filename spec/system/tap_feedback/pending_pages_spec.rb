require "rails_helper"

# SPEC §8 Tap feedback: a page form's pending look lasts until the next page,
# or the page back with its error; DESIGN v25, Components > Pending look.
RSpec.describe "The pending look on page forms", type: :system do
  include_context "pending look"

  before { resize(1280, 800) }

  it "keeps Start a game pending until the join page renders, with no frame at rest after the answer" do
    visit root_path
    look = probe("form[action='/games'] button[type=submit]")
    expect(look["at50"]["pending"]).to be(false)
    expect_pending(look["at150"], look["rest"])
    expect(look["restFrames"]).to eq(0)
    expect(look["after"]["connected"]).to be(false)
    expect(look["urlAfter"]).to end_with("/players/join")
    expect(page).to have_button("Join")
    expect(page).to have_no_css("[data-pending]")
  end

  it "keeps the landing's Join pending until the join page renders" do
    game = Game.create!
    visit root_path
    fill_in "room_code", with: game.code
    look = probe("form[action='#{join_by_code_path}'] button[type=submit]")
    expect_pending(look["at150"], look["rest"])
    expect(look["restFrames"]).to eq(0)
    expect(page).to have_current_path(join_game_players_path(game.code))
  end

  it "gives the join page back with its error and Join at rest when the name is taken" do
    game = Game.create!
    create_player(game, name: "Ada")
    visit join_game_players_path(game.code)
    fill_in "player[name]", with: "Ada"
    look = probe("main form button[type=submit]")
    expect_pending(look["at150"], look["rest"])
    expect(page).to have_css("form button[type=submit]", text: "Join")
    expect(page).to have_no_css("[data-pending]")
    expect(page).to have_content("taken")
  end

  it "shows Send code pending, and none left on a page restored from the cache" do
    visit login_path
    fill_in "Email", with: "ada@example.com"
    look = probe("main form button[type=submit]")
    expect_pending(look["at150"], look["rest"])
    expect(page).to have_field("Login code")
    page.go_back
    expect(page).to have_button("Send code")
    expect(page).to have_no_css("[data-pending]")
  end
end
