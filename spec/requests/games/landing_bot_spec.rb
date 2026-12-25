require "rails_helper"

# SPEC, AI opponent > Adding a bot from the landing; §5 Routes (POST /games, bot_level) and Rate limits; §17 game_created.
RSpec.describe "A bot from the landing", type: :request do
  let(:presets) { Player::PRESET_COLORS }

  def create_room(**params)
    post games_path, params: params
    Game.last
  end

  %w[easy medium hard].each do |level|
    it "adds one ready #{level} bot on the first preset color and still opens the creator's join page" do
      game = create_room(bot_level: level)
      expect(response).to redirect_to(join_game_players_path(game.code))

      bot = game.players.sole
      expect(bot).to have_attributes(name: "#{level.capitalize} bot", bot_level: level, color: presets[0])
      expect(game.ready?(bot)).to be true
    end
  end

  it "shows the bot's color taken on the creator's join page" do
    create_room(bot_level: "medium")
    follow_redirect!
    expect(doc.at_css("input#color_0")["disabled"]).to be_present
    expect(doc.at_css("input#color_0")["aria-label"]).to eq("Color 1, taken by Medium bot")
  end

  [nil, "", "none", "extreme", ["easy"]].each do |value|
    it "adds no bot for bot_level #{value.inspect}" do
      params = value.nil? ? {} : {bot_level: value}
      expect { post games_path, params: params }.to change(Game, :count).by(1)
      expect(Game.last.players).to be_empty
      expect(response).to redirect_to(join_game_players_path(Game.last.code))
    end
  end

  describe "the bot's color for a logged-in creator" do
    def ada = User.find_by!(email_address: "ada@example.com")

    before { log_in("ada@example.com") }

    it "skips a preferred color at the front of the preset order" do
      ada.update!(preferred_colors: [presets[0], presets[5]])
      expect(create_room(bot_level: "easy").players.bots.sole.color).to eq(presets[1])
    end

    it "takes the fourth preset when the three preferred are the first three" do
      ada.update!(preferred_colors: [presets[2], presets[0], presets[1]])
      expect(create_room(bot_level: "easy").players.bots.sole.color).to eq(presets[3])
    end

    it "takes the first preset for a User with no preferred colors" do
      expect(create_room(bot_level: "easy").players.bots.sole.color).to eq(presets[0])
    end
  end

  describe "game_created" do
    it "carries the bot's level, and sends no bot_added" do
      create_room(bot_level: "medium")
      follow_redirect!
      expect(tracked_events).to eq([["game_created", {"mode" => "standard", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false, "bot_level" => "medium", "created_from" => "landing"}]])
    end

    it "carries none without a bot" do
      create_room(bot_level: "extreme")
      follow_redirect!
      expect(tracked_events.sole.last).to include("bot_level" => "none")
    end
  end

  it "shows the bot with its bot mark and remove control on the big screen" do
    game = create_room(bot_level: "hard")
    bot = game.players.sole
    get game_path(game.code)
    expect(doc.at_css("#remove_bot_#{bot.id}")).to be_present
    expect(doc.css("[data-bot-mark]")).not_to be_empty
  end

  context "when rate limited" do
    include_context "rate limits"

    it "leaves the host's bot controls count untouched" do
      game = create_room(bot_level: "easy")
      30.times do
        post game_bots_path(game.code), params: {level: "easy"}
        expect(response).to have_http_status(:no_content)
      end
    end
  end
end
