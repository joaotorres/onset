require "rails_helper"

# SPEC.md, Leaving after the game: the link only goes to the landing, in the same tab,
# and leaves the room as it was. The player stays a member, the host keeps the host_game cookie.
RSpec.describe "Back to the main screen link", type: :system do
  include_context "resizable window"

  def snapshot(game)
    game.reload
    [game.status, game.players.order(:id).pluck(:id, :name, :score), game.start_voters]
  end

  it "takes a host's big screen to the landing, keeping the host cookie and the room" do
    visit root_path
    click_button "Start a game"
    click_link "Use this screen as the big screen instead"
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    game = Game.find_by!(code: find("[data-room-code]").text)
    create_player(game, name: "Ada", score: 3)
    create_player(game, name: "Bob", score: 1)
    game.update!(status: :ended)
    expect(page).to have_link("Back to the main screen")
    cookie = page.driver.browser.manage.cookie_named("host_game")
    before = snapshot(game)
    windows = page.windows.size

    click_link "Back to the main screen"
    expect(page).to have_current_path(root_path)
    expect(page).to have_button("Start a game")
    expect(page.windows.size).to eq(windows)
    expect(page.driver.browser.manage.cookie_named("host_game")).to eq(cookie)
    expect(snapshot(game)).to eq(before)
  end

  it "takes a player to the landing and leaves them in the standings" do
    game = Game.create!
    visit join_game_players_path(game.code)
    fill_in "player[name]", with: "Ada"
    click_button "Join"
    expect(page).to have_current_path(game_controller_path(game.code))
    create_player(game, name: "Bob", score: 1)
    game.reload.update!(status: :ended)
    expect(page).to have_link("Back to the main screen")
    before = snapshot(game)

    click_link "Back to the main screen"
    expect(page).to have_current_path(root_path)
    expect(snapshot(game)).to eq(before)
    expect(game.players.pluck(:name)).to include("Ada")
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-standings] li", text: "Ada")
  end
end
