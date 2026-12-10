require "rails_helper"

# SPEC.md, AI opponent > Changing a bot's level; §8 Big screen (Waiting), Player screen (1. Waiting).
RSpec.describe "Changing a bot's level", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  it "changes the bot on the big screen and a second screen, and sends bot_level_changed" do
    resize(1920, 1080)
    game = host_big_screen
    game.players.create!(name: "Alice", color: Player::PRESET_COLORS.last)
    bot = game.add_bot!("easy")
    expect(page).to have_css("#board li", text: "Easy bot")

    second = open_new_window
    within_window(second) do
      visit game_path(game.code)
      expect(page).to have_css("#board li", text: "Easy bot")
      expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    end
    record_tracks

    find("#bot-level-#{bot.id}").click

    expect(page).to have_css("#bot-level-#{bot.id}[aria-label='Change Medium bot to Hard']", text: "Medium")
    expect(page).to have_css("#board li", text: "Medium bot")
    expect(tracks).to eq([["bot_level_changed", {"from" => "easy", "to" => "medium"}]])
    within_window(second) do
      expect(page).to have_css("#board li", text: "Medium bot")
      expect(page).not_to have_css("#board li", text: "Easy bot")
    end
    expect(page).to have_css("#start_button", text: "1 of 2 ready")
  end

  it "steps Easy, Medium, Hard, Easy with three presses of Enter on the host's roster, the focus staying on the control" do
    game = host_joins
    bot = game.add_bot!("easy")
    control = "#bot-level-#{bot.id}"
    # The roster's control shows the level meter (DESIGN v21): one, two or three filled bars.
    expect(page).to have_css("#{control} [data-level-bar=filled]", count: 1)

    find(control).send_keys(:enter)
    expect(page).to have_css("#{control} [data-level-bar=filled]", count: 2)
    expect(page).to have_css("[data-roster] li", text: "Medium bot")
    expect(focused_id).to eq("bot-level-#{bot.id}")

    find(control).send_keys(:enter)
    expect(page).to have_css("#{control} [data-level-bar=filled]", count: 3)
    expect(focused_id).to eq("bot-level-#{bot.id}")

    find(control).send_keys(:enter)
    expect(page).to have_css("#{control} [data-level-bar=filled]", count: 1)
    expect(page).to have_css("[data-roster] li", text: "Easy bot")
    expect(focused_id).to eq("bot-level-#{bot.id}")
    expect(page).to have_css("#{control}[aria-label='Change Easy bot to Medium']")
  end

  it "keeps every level control at least 24px wide and as tall as the design's size" do
    game = host_joins
    game.add_bot!("medium")
    expect(page).to have_css("[id^=bot-level-]")
    width, height = page.evaluate_script("(el => [el.offsetWidth, el.offsetHeight])(document.querySelector('[id^=bot-level-]'))")
    expect(width).to be >= 24
    expect(height).to be >= 24
  end

  it "is gone once the game starts" do
    game = host_joins
    game.add_bot!("hard")
    expect(page).to have_css("[id^=bot-level-]")
    game.start!
    expect(page).not_to have_css("[id^=bot-level-]")
  end
end
