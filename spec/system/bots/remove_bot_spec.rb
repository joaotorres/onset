require "rails_helper"

# SPEC.md, AI opponent > Removing a bot; §8 Big screen (Waiting), Player screen (1. Waiting).
RSpec.describe "Removing a bot", type: :system do
  include_context "settings menu"

  def big_screen_room
    visit root_path
    click_button "Start a game"
    click_link "Use this screen as the big screen instead"
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    Game.last
  end

  def host_screen_room
    visit root_path
    click_button "Start a game"
    fill_in "player[name]", with: "Alice"
    click_button "Join"
    expect(page).to have_content("You're in")
    expect(page).to have_css("turbo-cable-stream-source[connected]", count: 2, visible: :all)
    Game.last
  end

  def focused_id = page.evaluate_script("document.activeElement.id")

  it "takes the pill off the big screen and a second screen, and the count follows" do
    game = big_screen_room
    alice = game.players.create!(name: "Alice", color: Player::PRESET_COLORS.last)
    bot = game.add_bot!("hard")
    expect(page).to have_css("#board li", text: "Hard bot")
    expect(page).to have_css("#start_button", text: "1 of 2 ready")

    second = open_new_window
    within_window(second) do
      visit game_path(game.code)
      expect(page).to have_css("#board li", text: "Hard bot")
      expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    end
    expect(page).to have_css("#board li", text: "Hard bot")
    record_tracks

    find("#remove_bot_#{bot.id}").click

    expect(page).not_to have_css("#board li", text: "Hard bot")
    expect(page).to have_content("Need at least 2 players")
    expect(tracks).to eq([["bot_removed", {"level" => "hard"}]])
    within_window(second) do
      expect(page).not_to have_css("#board li", text: "Hard bot")
      expect(page).to have_content("Need at least 2 players")
    end
    expect(Player.exists?(alice.id)).to be(true)
    expect(page).to have_css("#add_bot_hard:not([disabled])")
  end

  it "takes the bot's row off the host's roster, and the screen reads Waiting for more players again" do
    game = host_screen_room
    game.add_bot!("easy")
    expect(page).to have_css("[data-roster] li", text: "Easy bot")
    expect(page).to have_button("I'm ready")
    record_tracks

    find("button[aria-label='Remove Easy bot']").click

    expect(page).not_to have_css("[data-roster] li", text: "Easy bot")
    expect(page).to have_content("Waiting for more players to join…")
    expect(page).not_to have_css("[id^=remove_bot_]")
    expect(tracks).to eq([["bot_removed", {"level" => "easy"}]])
  end

  it "keeps every remove control at least 24px square" do
    game = host_screen_room
    game.add_bot!("easy")
    expect(page).to have_css("[id^=remove_bot_]")
    width, height = page.evaluate_script("(el => [el.offsetWidth, el.offsetHeight])(document.querySelector('[id^=remove_bot_]'))")
    expect([width, height].min).to be >= 24
  end

  describe "the keyboard focus after a removal, on the screen that sent it" do
    it "goes to the bot now in the removed one's place, then the previous bot's, then Easy" do
      game = host_screen_room
      first, second, third = %w[easy medium hard].map { |level| game.add_bot!(level) }
      expect(page).to have_css("[id^=remove_bot_]", count: 3)

      find("#remove_bot_#{second.id}").send_keys(:enter)
      expect(page).to have_css("[id^=remove_bot_]", count: 2)
      expect(page).to have_css("#remove_bot_#{third.id}")
      expect(focused_id).to eq("remove_bot_#{third.id}")

      find("#remove_bot_#{third.id}").send_keys(:enter)
      expect(page).to have_css("[id^=remove_bot_]", count: 1)
      expect(focused_id).to eq("remove_bot_#{first.id}")

      find("#remove_bot_#{first.id}").send_keys(:enter)
      expect(page).not_to have_css("[id^=remove_bot_]")
      expect(focused_id).to eq("add_bot_easy")
    end

    it "moves nothing on a tap that held no keyboard focus" do
      game = host_screen_room
      first, second = %w[easy medium].map { |level| game.add_bot!(level) }
      expect(page).to have_css("[id^=remove_bot_]", count: 2)
      find("#remove_bot_#{first.id}").click
      expect(page).to have_css("[id^=remove_bot_]", count: 1)
      expect(focused_id).not_to eq("remove_bot_#{second.id}")
    end

    it "leaves another screen's focus where it was" do
      game = big_screen_room
      first, second = %w[easy medium].map { |level| game.add_bot!(level) }
      expect(page).to have_css("[id^=remove_bot_]", count: 2)
      page.execute_script("document.getElementById('remove_bot_#{second.id}').focus()")

      other = open_new_window
      within_window(other) do
        visit game_path(game.code)
        expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
      end
      game.remove_bot!(first.id)
      expect(page).to have_css("[id^=remove_bot_]", count: 1)
      expect(focused_id).to eq("remove_bot_#{second.id}")
    end
  end
end
