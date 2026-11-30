require "rails_helper"

# SPEC.md, Shared: 7 > Hooks that must survive any markup change (Keyboard focus survives a redraw);
# AI opponent > Adding a bot (three presses of Enter).
RSpec.describe "Keyboard focus on the big screen", type: :system do
  include_context "resizable window"

  before { resize(1440, 900) }

  def focused_label = page.evaluate_script("(e => e === document.body ? 'body' : e.getAttribute('aria-label') || e.textContent.trim())(document.activeElement)")

  def press_enter = page.driver.browser.switch_to.active_element.send_keys(:enter)

  def focus(selector) = page.execute_script("document.querySelector(arguments[0]).focus()", selector)

  def host_big_screen
    visit root_path
    click_button "Start a game"
    click_link "Use this screen as the big screen instead"
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    Game.find_by!(code: find("[data-room-code]").text)
  end

  it "keeps the focus on an add-bot button through its own adds and through a join" do
    game = host_big_screen

    focus("#room_tile button[aria-label='Add Easy bot']")
    press_enter
    expect(page).to have_css("#board li", text: "Easy bot", count: 1)
    expect(focused_label).to eq("Add Easy bot")
    press_enter
    expect(page).to have_css("#board li", text: "Easy bot 2")
    expect(focused_label).to eq("Add Easy bot")
    press_enter
    expect(page).to have_css("#board li", text: "Easy bot 3")
    expect(focused_label).to eq("Add Easy bot")
    expect(game.players.where(name: ["Easy bot", "Easy bot 2", "Easy bot 3"]).count).to eq(3)

    focus("#room_tile button[aria-label='Add Medium bot']")
    create_player(game, name: "Alice")
    expect(page).to have_css("#board li", text: "Alice")
    expect(focused_label).to eq("Add Medium bot")
  end

  it "keeps the focus on Start game through a ready vote and a join" do
    game = host_big_screen
    alice = create_player(game, name: "Alice")
    create_player(game, name: "Bob")
    expect(page).to have_button("Start game", disabled: false)

    focus("#start_button button")
    game.vote_start!(alice)
    expect(page).to have_content("1 of 2 ready")
    expect(focused_label).to eq("Start game")

    create_player(game, name: "Carol")
    expect(page).to have_content("1 of 3 ready")
    expect(focused_label).to eq("Start game")
  end

  it "drops the focus to the page when the redraw disables the focused control, with no console error" do
    game = host_big_screen
    7.times { |i| create_player(game, name: "P#{i}") }
    expect(page).to have_css("#board li", count: 7)
    # The browser's log outlives an example: drop what an earlier one left (a refused request's 403).
    page.driver.browser.logs.get(:browser)

    focus("#room_tile button[aria-label='Add Hard bot']")
    press_enter
    expect(page).to have_content("Room full")
    expect(page.evaluate_script("document.activeElement === document.body")).to be(true)
    errors = page.driver.browser.logs.get(:browser).select { |entry| entry.level == "SEVERE" }
    expect(errors).to be_empty
  end
end
