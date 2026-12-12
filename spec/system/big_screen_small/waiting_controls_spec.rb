require "rails_helper"

# SPEC §8 Big screen, Small windows; SPEC AI opponent (Adding a bot, Changing a bot's level, Removing a bot);
# DESIGN v22, Shared: Rules added in v22 and Screens > Big screen, Small windows, the parts (Add-bot control, Waiting
# pills, the start row; v25): the add-bot control in the portrait top row and under the button atop the landscape right
# column, a bot's level
# as the meter on P1 and L1 and as the word from P2, L2 and L3, Start game and its line on one row.
RSpec.describe "Big screen on small windows, waiting controls", type: :system do
  include_context "small waiting"

  it "puts the add-bot control in the top row beside the button in portrait and under the button in landscape" do
    wait_long_names
    visit_big_screen
    at(375, 667)
    control = rect("#room_tile section")
    button = rect('button[aria-label="Settings"]')
    expect(control["left"]).to be_within(0.5).of(12)
    expect(control["top"]).to be >= 12 - 0.5
    expect(control["bottom"]).to be <= button["bottom"] + 0.5
    expect(control["bottom"]).to be <= rect("[data-players]")["top"]
    expect(control["right"]).to be <= button["left"]
    expect(rect("#add_bot_easy")["height"]).to eq(36)
    expect(rect("#add_bot_full")["top"]).to be > rect("#room_tile section p")["top"]

    at(667, 375)
    control = rect("#room_tile section")
    button = rect('button[aria-label="Settings"]')
    expect(button["top"]).to be_within(0.5).of(12)
    expect(control["top"]).to be_within(0.5).of(button["bottom"] + 8)
    expect(control["left"]).to be >= rect("#board")["right"]
    expect(control["bottom"]).to be <= rect("#scoreboard")["top"]
    expect(control["height"]).to eq(64)
    expect(rect("#add_bot_easy")["height"]).to eq(30)
    expect(small_misfits).to eq([])
  end

  it "disables every add-bot button with Room full once every color is taken" do
    wait_long_names
    visit_big_screen
    [[375, 667], [667, 375]].each do |width, height|
      at(width, height)
      expect(page).to have_css("#add_bot_full", text: "Room full", visible: true)
      %w[easy medium hard].each { |level| expect(page).to have_css("#add_bot_#{level}[disabled][aria-describedby=add_bot_full]") }
    end
  end

  it "shows a bot's level as the meter at 375x667 and 667x375, the word at 768x1024 and 1280x600" do
    wait_long_names
    visit_big_screen
    {[375, 667] => :meter, [667, 375] => :meter, [768, 1024] => :word, [1280, 600] => :word}.each do |(width, height), look|
      at(width, height)
      level = first("[data-level-control]")
      expect(level).to have_css("svg[data-level-meter]", visible: look == :meter)
      expect(level).to have_css("[data-level-word]", text: "Medium", visible: look == :word)
      if look == :meter
        expect(rect("[data-level-control]").values_at("width", "height")).to eq([24, 24])
        expect(rect("[data-remove-bot-button]").values_at("width", "height")).to eq([24, 24])
      end
      expect(level["aria-label"]).to match(/\AChange .+ to Hard\z/)
    end
  end

  it "adds a bot, changes its level and removes it from the host's big screen at 375x667" do
    game = host_big_screen
    create_player(game, name: "Alexandria Pemberton", last_seen_at: Time.current)
    at(375, 667)
    expect(page).to have_css("#board li", count: 1)

    find("#add_bot_easy").click
    expect(page).to have_css("#board li", text: "Easy bot")
    bot = game.players.find_by!(bot_level: :easy)
    expect(page).to have_css("#bot-level-#{bot.id} [data-level-bar=filled]", count: 1)
    expect(waiting_small_misfits).to eq([])

    find("#bot-level-#{bot.id}").click
    expect(page).to have_css("#bot-level-#{bot.id} [data-level-bar=filled]", count: 2)
    expect(bot.reload.bot_level).to eq("medium")

    find("#remove_bot_#{bot.id}").click
    expect(page).not_to have_css("#board li [data-bot-mark]")
    expect(page).to have_css("#board li", count: 1)
    expect(page).to have_css("#start_button", text: "Need at least 2 players")
    expect(waiting_small_misfits).to eq([])
  end

  it "keeps Start game and its line on one 36px row, enabled or with its reason" do
    wait_long_names(ready: false)
    visit_big_screen
    at(375, 667)
    expect(rect("#start_game_button")["height"]).to eq(36)
    expect(style("#start_game_button", "font-size")).to eq("17px")
    expect(page).to have_css("#start_button", text: "3 of 8 ready")
    expect(waiting_small_misfits).to eq([])

    game.players.where(bot_level: nil).delete_all
    visit_big_screen
    at(360, 640)
    expect(page).to have_css("#start_button", text: "Need a person to play")
    expect(waiting_small_misfits).to eq([])
  end
end
