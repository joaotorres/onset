require "rails_helper"

# SPEC.md §5, Rate limits (ticket 62): the host's bot controls. The test
# environment's cache store is :null_store, so the limits count in a
# MemoryStore standing in for it.
RSpec.describe "Bot rate limits" do
  include ActiveSupport::Testing::TimeHelpers
  include Turbo::Broadcastable::TestHelper

  include_context "rate limits"

  let(:host) { open_session }
  let!(:game) { host_room(host) }

  def add_bot(session = host, code = game.code)
    session.post game_bots_path(code), params: {level: "easy"}
  end

  it "answers 30 add and remove requests a minute, any mix, and refuses the 31st for both" do
    bot = game.add_bot!("easy")
    preload("bots", "bots", game.code, 29)
    host.delete game_bot_path(game.code, bot)
    expect(host.response).to have_http_status(:no_content)
    expect(game.players.count).to eq(0)

    other = game.add_bot!("hard")
    updated = game.reload.updated_at
    add_bot
    expect(host.response).to have_http_status(:too_many_requests)
    expect(host.response.body).to be_empty
    host.delete game_bot_path(game.code, other)
    expect(host.response).to have_http_status(:too_many_requests)
    expect(game.players.sole).to eq(other)
    expect(game.reload.updated_at).to eq(updated)
  end

  it "counts adds and removes as one count" do
    15.times do
      add_bot
      expect(host.response).to have_http_status(:no_content)
    end
    bots = game.players.order(:id).to_a
    expect(bots.size).to be > 0
    # Removes of ids that are not bots are still counted, answered 204.
    15.times do
      host.delete game_bot_path(game.code, 0)
      expect(host.response).to have_http_status(:no_content)
    end
    add_bot
    expect(host.response).to have_http_status(:too_many_requests)
  end

  # SPEC, AI opponent > Changing a bot's level: the level change shares the one count.
  it "counts level changes with adds and removes, and refuses the change past 30" do
    bot = game.add_bot!("easy")
    10.times do
      add_bot
      host.delete game_bot_path(game.code, 0)
    end
    9.times { |n| host.patch game_bot_path(game.code, bot), params: {level: (n.even? ? "medium" : "easy")} }
    expect(host.response).to have_http_status(:no_content)
    expect(bot.reload.bot_level).to eq("medium")

    host.patch game_bot_path(game.code, bot), params: {level: "hard"}
    expect(host.response).to have_http_status(:no_content)
    expect(bot.reload.bot_level).to eq("hard")

    host.patch game_bot_path(game.code, bot), params: {level: "easy"}
    expect(host.response).to have_http_status(:too_many_requests)
    expect(bot.reload.bot_level).to eq("hard")
  end

  it "is a count apart from Start game and Play again, both ways" do
    preload("bots", "bots", game.code, 30)
    host.post start_game_path(game.code)
    expect(host.response).to have_http_status(:unprocessable_content).or have_http_status(:no_content)
    expect(host.response).not_to have_http_status(:too_many_requests)

    preload("games", "host", game.code, 30)
    other = open_session
    other_game = host_room(other)
    preload("games", "host", other_game.code, 30)
    other.post game_bots_path(other_game.code), params: {level: "easy"}
    expect(other.response).to have_http_status(:no_content)
    expect(other_game.players.count).to eq(1)
  end

  it "does not count a stranger's 403s, from another IP, against the host" do
    stranger = open_session
    30.times { stranger.post game_bots_path(game.code), params: {level: "easy"}, env: {"REMOTE_ADDR" => "9.9.9.9"} }
    expect(stranger.response).to have_http_status(:too_many_requests).or have_http_status(:forbidden)

    add_bot
    expect(host.response).to have_http_status(:no_content)
  end

  it "answers again once the minute has passed" do
    preload("bots", "bots", game.code, 30)
    add_bot
    expect(host.response).to have_http_status(:too_many_requests)
    travel 61.seconds
    add_bot
    expect(host.response).to have_http_status(:no_content)
  end

  it "counts before the room lookup" do
    preload("bots", "bots", game.code, 29)
    add_bot(host, "NOROOM")
    expect(host.response).to have_http_status(:not_found)
    add_bot(host, "NOROOM")
    expect(host.response).to have_http_status(:too_many_requests)
    expect(host.response.body).to be_empty
  end

  it "broadcasts nothing on a refused request" do
    preload("bots", "bots", game.code, 30)
    streams = capture_turbo_stream_broadcasts("game:#{game.code}") { add_bot }
    expect(host.response).to have_http_status(:too_many_requests)
    expect(streams).to be_empty
    expect(game.players.count).to eq(0)
  end

  it "counts a request with no host cookie by IP" do
    preload("bots", "bots", "127.0.0.1", 30)
    stranger = open_session
    add_bot(stranger)
    expect(stranger.response).to have_http_status(:too_many_requests)
    add_bot
    expect(host.response).to have_http_status(:no_content)
  end
end
