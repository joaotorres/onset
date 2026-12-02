require "rails_helper"

# SPEC.md, AI opponent > Adding a bot (Who); §8 Player screen (1. Waiting). The host adds bots
# from their own waiting player screen, with no big screen open.
RSpec.describe "The add-bot row on the host's player screen", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  def row = "#controller_status [role=group][aria-label='Add a bot']"
  def add_button(level) = find("#{row} button[aria-label='Add #{level} bot']")

  def host_joins(name = "Alice")
    visit root_path
    click_button "Start a game"
    fill_in "player[name]", with: name
    click_button "Join"
    expect(page).to have_content("You're in")
    expect(page).to have_css("turbo-cable-stream-source[connected]", count: 2, visible: :all)
    Game.last
  end

  def expect_no_page_scroll
    scroll_height, inner_height, scroll_width, inner_width = page_scroll
    expect(scroll_height).to eq(inner_height)
    expect(scroll_width).to eq(inner_width)
  end

  it "lets the host alone add a bot, and shows I'm ready with no reload" do
    host_joins
    expect(page).to have_content("Waiting for more players to join…")
    record_tracks

    add_button("Easy").click

    expect(page).to have_css("[data-roster] li", text: "Easy bot")
    bot_row = find("[data-roster] li", text: "Easy bot")
    expect(bot_row).to have_css("svg[role=img][aria-label=bot]")
    expect(bot_row).to have_content("✓")
    expect(page).to have_button("I'm ready")
    expect(page).not_to have_content("Waiting for more players to join…")
    expect(tracks).to eq([["bot_added", {"level" => "easy"}]])
    # The row is still there, still working, after the broadcast replaced it.
    expect(add_button("Hard")).not_to be_disabled
  end

  it "disables the buttons with Room full, described by it, once every color is taken, and goes when play starts" do
    game = host_joins
    7.times { game.add_bot!("easy") }
    expect(page).to have_css("[data-roster] li", count: 8)

    expect(page).to have_css("#{row} #add_bot_full", text: "Room full")
    %w[Easy Medium Hard].each do |level|
      button = add_button(level)
      expect(button).to be_disabled
      expect(button["aria-describedby"]).to eq("add_bot_full")
    end

    click_button "I'm ready"
    expect(page).to have_button("SET!")
    expect(page).not_to have_css("[aria-label='Add a bot']")
  end

  it "shows another player's screen no row" do
    game = host_joins
    on("phone") do
      visit join_game_players_path(game.code)
      fill_in "player[name]", with: "Bob"
      click_button "Join"
      expect(page).to have_content("You're in")
      expect(page).to have_css("[data-roster] li", text: "Alice")
      expect(page).not_to have_css("[aria-label='Add a bot']")
    end
  end

  it "takes DESIGN v8's dark and light values" do
    host_joins
    visit game_controller_path(Game.last.code)
    theme_cookie!("dark")
    visit game_controller_path(Game.last.code)
    easy = add_button("Easy")
    expect(style_of(easy, "background-color")).to eq(color("gray-800"))
    expect(style_of(easy, "border-top-color")).to eq(color("gray-700"))
    expect(style_of(easy, "color")).to eq(color("gray-50"))

    light!
    visit game_controller_path(Game.last.code)
    easy = add_button("Easy")
    expect(style_of(easy, "background-color")).to eq(color("gray-100"))
    expect(style_of(easy, "border-top-color")).to eq(color("gray-300"))
    expect(style_of(easy, "color")).to eq(color("gray-900"))

    find("body").send_keys(:tab) until page.evaluate_script("document.activeElement.getAttribute('aria-label')") == "Add Easy bot"
    focused = add_button("Easy")
    expect(style_of(focused, "outline-color")).to eq(color("blue-500"))
    expect(style_of(focused, "outline-width")).to eq("2px")
    expect(style_of(focused, "outline-offset")).to eq("2px")
  end

  it "takes the disabled gray when full" do
    game = host_joins
    7.times { game.add_bot!("easy") }
    expect(page).to have_css("#{row} #add_bot_full")
    theme_cookie!("dark")
    visit game_controller_path(game.code)
    expect(style_of(add_button("Easy"), "background-color")).to eq(color("gray-800"))
    expect(style_of(add_button("Easy"), "color")).to eq(color("gray-500"))
    light!
    visit game_controller_path(game.code)
    expect(style_of(add_button("Easy"), "background-color")).to eq(color("gray-200"))
    expect(style_of(add_button("Easy"), "color")).to eq(color("gray-600"))
  end

  describe "with the invite and no page scroll" do
    [[375, 667, 8, 44], [667, 375, 7, 40], [1024, 640, 7, 48]].each do |width, height, players, button_height|
      it "fits #{players} players at #{width}x#{height}" do
        game = host_joins
        (players - 1).times { game.add_bot!("medium") }
        resize(width, height)
        visit game_controller_path(game.code)
        expect(page).to have_css("[data-roster] li", count: players)
        expect(page).to have_css(row)
        expect(page).to have_css("section[aria-label=Invite]")
        expect(page).to have_button("I'm ready")
        expect(rect("#{row} button")["height"]).to eq(button_height)
        expect_no_page_scroll
      end
    end
  end
end
