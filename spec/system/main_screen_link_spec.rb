require "rails_helper"

# SPEC.md, Leaving after the game and Leaving a shared screen: the link only goes to the landing, in the same tab,
# and leaves the room as it was. The player stays a member, the host keeps the host_game cookie.
RSpec.describe "Back to the main screen link", type: :system do
  include_context "resizable window"

  def snapshot(game)
    game.reload
    [game.status, game.players.order(:id).pluck(:id, :name, :score), game.start_voters]
  end

  it "takes a host's big screen to the landing, keeping the host cookie and the room" do
    game = host_big_screen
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

  # Back to the page a browser kept, as the room is by then: ticket 269's catch-up draws it again.
  it "takes a waiting host's big screen to the landing, and the browser's back shows the room as it is by then" do
    game = host_big_screen
    ada = create_player(game, name: "Ada", last_seen_at: Time.current)
    create_player(game, name: "Bob", last_seen_at: Time.current)
    game.vote_start!(ada)
    expect(page).to have_content("1 of 2 ready")
    before = snapshot(game)
    windows = page.windows.size

    click_link "Back to the main screen"
    expect(page).to have_current_path(root_path)
    expect(page).to have_button("Start a game")
    expect(page.windows.size).to eq(windows)
    expect(snapshot(game)).to eq(before)

    create_player(game, name: "Cleo", last_seen_at: Time.current)
    page.go_back
    expect(page).to have_current_path(game_path(game.code))
    expect(page).to have_css("#board li", text: "Cleo")
    expect(page).to have_content("1 of 3 ready")
    click_button "Start game"
    expect(page).to have_css("[data-playing-board]")
    expect(game.reload).to be_playing
  end

  it "leaves a running game as it was, and the browser's back shows it as it is by then" do
    game = Game.create!
    2.times { |i| create_player(game, name: "P#{i}", score: i, last_seen_at: Time.current) }
    game.start!
    visit game_path(game.code)
    before = snapshot(game)

    click_link "Back to the main screen"
    expect(page).to have_button("Start a game")
    expect(snapshot(game)).to eq(before)

    game.update!(status: :ended)
    page.go_back
    expect(page).to have_css("[data-ended-board]")
    expect(page).to have_link("Back to the main screen", count: 1)
  end

  it "takes a player to the landing and leaves them in the standings" do
    game = Game.create!
    join_as("Ada", code: game.code)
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
