require "rails_helper"

# SPEC.md, Shared: 7 > Hooks that must survive any markup change (Keyboard focus survives a redraw).
RSpec.describe "Keyboard focus on the player screen", type: :system do
  include_context "resizable window"

  before { resize(1280, 800) }

  def focused_label = page.evaluate_script("(e => e === document.body ? 'body' : e.getAttribute('aria-label') || e.textContent.trim())(document.activeElement)")

  def focus(selector) = page.execute_script("document.querySelector(arguments[0]).focus()", selector)

  it "keeps the focus on I'm ready through a join, and on SET! through another player's No Set call" do
    game = Game.create!
    visit join_game_players_path(game.code)
    fill_in "player[name]", with: "Ada"
    click_button "Join"
    expect(page).to have_current_path(game_controller_path(game.code))
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all, count: 2)
    other = create_player(game, name: "Alex", last_seen_at: Time.current)
    expect(page).to have_button("I'm ready")

    focus("#controller_status form button")
    expect(focused_label).to eq("I'm ready")
    create_player(game, name: "Sam", last_seen_at: Time.current)
    expect(page).to have_css("[data-roster] li", text: "Sam")
    expect(focused_label).to eq("I'm ready")

    game.start!
    expect(page).to have_button("SET!")
    focus("[data-set-slot] button")
    expect(focused_label).to eq("SET!")
    game.call_no_set!(other)
    expect(page).to have_content("No Set called by Alex")
    expect(focused_label).to eq("SET!")
  end
end
