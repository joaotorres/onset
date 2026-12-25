require "rails_helper"

# SPEC, TV screen > Getting there, Who hosts it; §17 Custom events (game_created, player_joined): the first person
# to join a room made on the TV screen is its host, on their own device.
RSpec.describe "Who hosts a room made on the TV screen", type: :request do
  let(:tv) { open_session }
  let!(:game) do
    tv.post tv_path
    Game.last
  end

  def join(session, name, color, room = game)
    session.post game_players_path(room.code), params: {player: {name: name, color: color}}
    session.response
  end

  def alice(session = open_session)
    join(session, "Alice", "#E74C3C")
    session
  end

  def page_of(session, path)
    session.get path
    Nokogiri::HTML(session.response.body)
  end

  def events_of(session)
    session.follow_redirect!
    JSON.parse(Nokogiri::HTML(session.response.body).at_css("[data-controller=track]")&.[]("data-track-events-value") || "[]")
  end

  # The host's controls on the player's own screen, and the requests behind them.
  def expect_host(session, room = game)
    player_screen = page_of(session, game_controller_path(room.code))
    expect(player_screen.css("#game_options_button").size).to eq(1)
    expect(player_screen.css("form[action='#{game_bots_path(room.code)}']")).not_to be_empty
    session.patch "/games/#{room.code}/options", params: {hide_scores: "1"}
    expect(session.response).to have_http_status(:no_content)
    expect(room.reload.hide_scores).to be(true)
    expect { session.post game_bots_path(room.code), params: {level: "easy"} }.to change { room.players.bots.count }.by(1)
  end

  def expect_ordinary(session, room = game)
    player_screen = page_of(session, game_controller_path(room.code))
    expect(player_screen.css("#game_options_button, form[action='#{game_bots_path(room.code)}']")).to be_empty
    session.patch "/games/#{room.code}/options", params: {mode: "quick"}
    expect(session.response).to have_http_status(:forbidden)
    session.post game_bots_path(room.code), params: {level: "easy"}
    expect(session.response).to have_http_status(:forbidden)
    session.post start_game_path(room.code)
    expect(session.response).to have_http_status(:forbidden)
  end

  it "is the first to join by the form, who can start it from their big screen, and not the second" do
    first = alice
    second = open_session
    join(second, "Bob", "#2ECC71")

    expect(game.reload).to have_attributes(host_player_id: game.players.find_by!(name: "Alice").id, first_joiner_hosts: false)
    expect_ordinary(second)
    expect_host(first)
    expect(page_of(first, game_path(game.code)).css("form[action='#{start_game_path(game.code)}']")).not_to be_empty
    first.post start_game_path(game.code)
    expect(game.reload).to be_playing
  end

  it "writes the host cookie as the landing does" do
    post game_players_path(game.code), params: {player: {name: "Alice", color: "#E74C3C"}}
    expect(cookie_attrs("host_game")).to include("httponly", "samesite=lax")
  end

  it "is a User who joins straight in" do
    User.create!(email_address: "ada@example.com", last_player_name: "Ada", preferred_colors: ["#F1C40F"])
    log_in("ada@example.com")
    follow_redirect!
    get join_game_players_path(game.code)
    expect(response).to redirect_to(game_controller_path(game.code))
    follow_redirect!
    expect(tracked_events.map { |name, props| [name, props.slice("created_from", "is_creator", "auto")] })
      .to eq([["game_created", {"created_from" => "tv"}], ["player_joined", {"is_creator" => true, "auto" => true}]])

    second = open_session
    join(second, "Bob", "#2ECC71")
    expect_ordinary(second)
    expect_host(self)
  end

  it "is the next to join after a refused join, or a join page opened and left" do
    opened = open_session
    opened.get join_game_players_path(game.code)
    expect(opened.response.body).not_to include("Use this screen as the big screen instead")
    refused = open_session
    expect(join(refused, " ", "#E74C3C")).to have_http_status(:unprocessable_content)
    expect(game.reload).to have_attributes(host_player_id: nil, first_joiner_hosts: true)
    [opened, refused].each do |session|
      session.post start_game_path(game.code)
      expect(session.response).to have_http_status(:forbidden)
    end

    expect_host(alice)
  end

  describe "over the join limit" do
    include_context "rate limits"

    it "is nobody, then the next to join" do
      preload("players", nil, "127.0.0.1", 20)
      refused = open_session
      expect(join(refused, "Bob", "#2ECC71")).to have_http_status(:too_many_requests)
      expect(game.reload).to have_attributes(host_player_id: nil, first_joiner_hosts: true)

      store.clear
      expect_host(alice)
    end
  end

  it "is nobody new when the host leaves" do
    alice
    game.players.sole.update!(last_seen_at: 10.minutes.ago)
    second = open_session
    join(second, "Bob", "#2ECC71")
    expect_ordinary(second)
    expect(game.reload.host_player.name).to eq("Alice")
  end

  it "is the creator in a landing room, never a stranger who joins first" do
    creator = open_session
    creator.post games_path
    room = Game.last
    stranger = open_session
    join(stranger, "Bob", "#2ECC71", room)
    expect_ordinary(stranger, room)
    expect(room.reload.host_player_id).to be_nil

    join(creator, "Alice", "#E74C3C", room)
    expect_host(creator, room)
  end

  describe "the events" do
    let(:options) { {"mode" => "standard", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false} }

    it "are game_created once, from the first person's player screen, with their player_joined" do
      expect(events_of(alice)).to eq([
        ["game_created", {**options, "bot_level" => "none", "created_from" => "tv"}],
        ["player_joined", {"player_count" => 1, "is_creator" => true, **options, "auto" => false}]
      ])

      second = open_session
      join(second, "Bob", "#2ECC71")
      expect(events_of(second)).to eq([["player_joined", {"player_count" => 2, "is_creator" => false, **options, "auto" => false}]])
    end
  end
end
