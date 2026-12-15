require "rails_helper"

# SPEC §5, POST /games/:code/forfeit and its rate limit (Forfeit).
RSpec.describe "POST /games/:code/forfeit" do
  include_context "rate limits"

  let(:game) { Game.create! }

  def join(name, color)
    session = open_session
    session.post game_players_path(game.code), params: {player: {name: name, color: color}}
    session
  end

  let!(:alice) { join("Alice", "#E74C3C") }
  let!(:bob) { join("Bob", "#2ECC71") }
  let!(:carol) { join("Carol", "#F1C40F") }

  def token_of(name) = game.players.find_by!(name: name).session_token

  def play! = game.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: [])

  it "forfeits a player of a playing room and answers 204" do
    play!
    alice.post forfeit_game_path(game.code)
    expect(alice.response).to have_http_status(:no_content)
    expect(game.players.find_by!(name: "Alice")).to be_forfeited
    expect(game.reload).to be_playing
  end

  it "ends a two-player room when one of them forfeits" do
    carol.post forfeit_game_path(game.code)
    play!
    game.players.find_by!(name: "Carol").destroy!
    alice.post forfeit_game_path(game.code)
    expect(game.reload).to be_ended
  end

  it "answers 204 and changes nothing for a waiting room, an ended room and a second forfeit" do
    alice.post forfeit_game_path(game.code)
    expect(alice.response).to have_http_status(:no_content)
    expect(game.players.find_by!(name: "Alice").forfeited_at).to be_nil

    play!
    alice.post forfeit_game_path(game.code)
    stamp = game.players.find_by!(name: "Alice").forfeited_at
    alice.post forfeit_game_path(game.code)
    expect(alice.response).to have_http_status(:no_content)
    expect(game.players.find_by!(name: "Alice").forfeited_at).to eq(stamp)

    game.update!(status: :ended)
    bob.post forfeit_game_path(game.code)
    expect(bob.response).to have_http_status(:no_content)
    expect(game.players.find_by!(name: "Bob").forfeited_at).to be_nil
  end

  it "answers 404 to a browser that is no player of the room" do
    play!
    stranger = open_session
    stranger.post forfeit_game_path(game.code)
    expect(stranger.response).to have_http_status(:not_found)
    expect(game.players.map(&:forfeited_at)).to all(be_nil)
  end

  it "answers 404 for an unknown room" do
    alice.post forfeit_game_path("ZZZZZZ")
    expect(alice.response).to have_http_status(:not_found)
  end

  describe "the rate limit" do
    before { play! }

    it "answers up to 30 a minute and refuses the 31st with no body, forfeiting nothing" do
      preload("games", "forfeit", token_of("Alice"), 29)
      alice.post forfeit_game_path(game.code)
      expect(alice.response).to have_http_status(:no_content)
      expect(game.players.find_by!(name: "Alice")).to be_forfeited

      bob.post forfeit_game_path(game.code)
      preload("games", "forfeit", token_of("Bob"), 30)
      bob.post forfeit_game_path(game.code)
      expect(bob.response).to have_http_status(:too_many_requests)
      expect(bob.response.body).to be_empty
    end

    it "refuses a request at the limit before it forfeits" do
      preload("games", "forfeit", token_of("Alice"), 30)
      alice.post forfeit_game_path(game.code)
      expect(alice.response).to have_http_status(:too_many_requests)
      expect(game.players.find_by!(name: "Alice").forfeited_at).to be_nil
    end

    it "counts each player apart although they share an IP" do
      preload("games", "forfeit", token_of("Alice"), 30)
      bob.post forfeit_game_path(game.code)
      expect(bob.response).to have_http_status(:no_content)
    end

    it "counts apart from Ready and No Set" do
      preload("games", "ready", token_of("Alice"), 30)
      preload("no_sets", "no_set", token_of("Alice"), 30)
      alice.post forfeit_game_path(game.code)
      expect(alice.response).to have_http_status(:no_content)
    end

    it "counts by IP without a player cookie" do
      preload("games", "forfeit", "127.0.0.1", 30)
      stranger = open_session
      stranger.post forfeit_game_path(game.code)
      expect(stranger.response).to have_http_status(:too_many_requests)
    end
  end
end
