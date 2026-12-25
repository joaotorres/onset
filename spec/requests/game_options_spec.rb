require "rails_helper"

# SPEC Options while waiting; §5, PATCH /games/:code/options and its rate limit.
RSpec.describe "Game options", type: :request do
  include ActiveSupport::Testing::TimeHelpers
  include Turbo::Broadcastable::TestHelper

  let(:host) { open_session }
  let!(:game) { host_room(host) }

  def change(session = host, code: game.code, **options)
    session.patch "/games/#{code}/options", params: options
    session.response
  end

  def options = game.reload.attributes.slice("mode", "win_by_two", "hide_scores", "deck_levels")

  describe "PATCH /games/:code/options" do
    it "changes each option, one at a time" do
      [{mode: "quick"}, {win_by_two: "1"}, {hide_scores: "1"}, {deck_levels: "1"}].each do |pick|
        expect(change(**pick)).to have_http_status(:no_content)
      end
      expect(options).to eq("mode" => "quick", "win_by_two" => true, "hide_scores" => true, "deck_levels" => true)
      expect(change(mode: "standard")).to have_http_status(:no_content)
      expect(options).to include("mode" => "standard", "win_by_two" => false)
    end

    it "refuses a browser without the room's host cookie" do
      stranger = open_session
      expect(change(stranger, mode: "quick")).to have_http_status(:forbidden)
      other_host = open_session
      host_room(other_host)
      expect(change(other_host, hide_scores: "1")).to have_http_status(:forbidden)
      expect(options).to include("mode" => "standard", "hide_scores" => false)
    end

    it "answers 404 for an unknown room" do
      expect(change(code: "NOROOM", mode: "quick")).to have_http_status(:not_found)
    end

    it "changes nothing on a bad value or no option, still 204" do
      before = game.reload.updated_at
      expect(change).to have_http_status(:no_content)
      expect(change(mode: "blitz")).to have_http_status(:no_content)
      expect(change(mode: ["quick"], hide_scores: {a: "1"}, deck_levels: "yes")).to have_http_status(:no_content)
      expect(change(status: "playing", win_by_two: "1")).to have_http_status(:no_content)
      expect(options).to eq("mode" => "standard", "win_by_two" => false, "hide_scores" => false, "deck_levels" => false)
      expect(game.updated_at).to eq(before)
      expect(game).to be_waiting
    end

    it "is ignored once play has started, still 204" do
      game.update!(status: :playing)
      expect(change(mode: "quick")).to have_http_status(:no_content)
      expect(options).to include("mode" => "standard")
    end

    it "leaves a logged-in host's last game options as they were" do
      log_in
      post games_path, params: {mode: "quick", hide_scores: "1"}
      room = Game.last
      user = User.last
      before = user.reload.last_game_options
      expect(before).to include("mode" => "quick", "hide_scores" => true)
      patch "/games/#{room.code}/options", params: {mode: "standard"}
      patch "/games/#{room.code}/options", params: {hide_scores: "0"}
      expect(room.reload).to have_attributes(mode: "standard", hide_scores: false)
      expect(user.reload.last_game_options).to eq(before)
    end
  end

  describe "the rate limit" do
    include_context "rate limits"

    it "refuses the 31st change in a minute, which changes and broadcasts nothing" do
      30.times { |i| change(hide_scores: i.even? ? "1" : "0") }
      expect(host.response).to have_http_status(:no_content)
      streams = capture_turbo_stream_broadcasts("game:#{game.code}") { change(hide_scores: "1") }
      expect(host.response).to have_http_status(:too_many_requests)
      expect(host.response.body).to be_empty
      expect(streams).to be_empty
      expect(options).to include("hide_scores" => false)

      travel 61.seconds
      expect(change(hide_scores: "1")).to have_http_status(:no_content)
    end

    it "is a count apart from the bot controls and Start game" do
      preload("options", "options", game.code, 30)
      host.post game_bots_path(game.code), params: {level: "easy"}
      expect(host.response).to have_http_status(:no_content)
      host.post start_game_path(game.code)
      expect(host.response).not_to have_http_status(:too_many_requests)

      other = open_session
      room = host_room(other)
      preload("bots", "bots", room.code, 30)
      preload("games", "host", room.code, 30)
      expect(change(other, code: room.code, mode: "quick")).to have_http_status(:no_content)
      expect(room.reload.mode).to eq("quick")
    end

    it "counts before the room lookup" do
      preload("options", "options", game.code, 30)
      expect(change(code: "NOROOM", mode: "quick")).to have_http_status(:too_many_requests)
    end
  end

  describe "the control on the player screen" do
    let!(:me) do
      host.post game_players_path(game.code), params: {player: {name: "Ada", color: Player::PRESET_COLORS.first}}
      game.players.find_by!(name: "Ada")
    end

    def player_page(session = host)
      session.get game_controller_path(game.code)
      Nokogiri::HTML(session.response.body)
    end

    it "shows on the host's own screen, the button inside the redrawn area and the sheet outside it" do
      page = player_page
      button = page.at_css("#controller_status #game_options_button")
      expect(button.text.strip).to eq("Game options")
      expect(button.to_h).to include("type" => "button", "aria-haspopup" => "dialog", "aria-expanded" => "false")
      expect(page.at_css("dialog#game_options_sheet")).to be_present
      expect(page.at_css("#controller_status #game_options_sheet")).to be_nil
    end

    it "opens on the options the room has" do
      game.update!(mode: :quick, win_by_two: true, deck_levels: true)
      sheet = player_page.at_css("#game_options_sheet")
      states = sheet.css("[aria-pressed], [role=checkbox]").to_h { |c| [c["id"], c["aria-pressed"] || c["aria-checked"]] }
      expect(states).to eq("game_options_standard" => "false", "game_options_quick" => "true",
        "game_options_win_by_two" => "true", "game_options_hide_scores" => "false", "game_options_deck_levels" => "true")
      expect(sheet.css("[role=group]").sole["aria-labelledby"]).to eq("game_options_title")
      expect(sheet.at_css("#game_options_title").text).to eq("Game options")
    end

    it "is absent on another player's screen, the big screen, and once play starts" do
      other = open_session
      other.post game_players_path(game.code), params: {player: {name: "Bob", color: Player::PRESET_COLORS.last}}
      expect(player_page(other).css("#game_options_button, #game_options_sheet")).to be_empty
      host.get game_path(game.code)
      expect(host.response.body).not_to include("game_options_button")
      game.start!
      expect(player_page.css("#game_options_button, #game_options_sheet")).to be_empty
    end
  end
end
