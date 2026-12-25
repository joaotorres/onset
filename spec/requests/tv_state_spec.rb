require "rails_helper"

# SPEC, TV screen > How it updates, and §5 Rate limits, The TV screen's polling: the fragment a TV asks for every
# second. spec/requests/tvs_spec.rb, The browser gate, covers who may ask.
RSpec.describe "TV screen state", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create!(mode: :quick, hide_scores: true, deck_levels: true, win_by_two: true) }
  let(:people) { Array.new(2) { create_player(game, last_seen_at: Time.current) } }

  def state(code = game.code)
    get tv_state_path(code)
    response.body
  end

  it "is the room alone, as the page has it, never stored" do
    people
    body = state
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/html")
    expect(response.headers["Cache-Control"]).to eq("no-store")
    expect(body).not_to match(/<html|<head|<body|<script|<link/i)

    get tv_room_path(game.code)
    expect(doc.at_css("#tv_room").inner_html).to eq(Nokogiri::HTML(body).at_css("body").inner_html)
  end

  it "answers 404 with no body for an unknown code" do
    expect(state("NOPE")).to be_empty
    expect(response).to have_http_status(:not_found)
  end

  describe "the body" do
    def expect_same_body
      first = state
      travel 7.seconds
      expect(state).to eq(first)
    end

    before { people }

    it "is the same while nothing changes, waiting, playing and ended" do
      expect_same_body
      game.start!
      expect_same_body
      people.first.update!(score: 5)
      game.reload.update!(status: :ended, board: [], deck: [], discard: [])
      expect_same_body
    end

    it "differs after a player joins, and after one taps ready" do
      bodies = [state]
      create_player(game, name: "Late")
      bodies << state
      game.reload.vote_start!(people.first)
      bodies << state
      expect(bodies.uniq.size).to eq(3)
    end
  end

  describe "what it writes" do
    it "sends no cookie to a browser with none, nor to one with display cookies" do
      state
      expect(set_cookie_lines).to be_empty
      expect(cookies.to_hash).to be_empty

      cookies[:theme] = "light"
      cookies[:card_colors] = "colorblind"
      state
      expect(set_cookie_lines).to be_empty
    end

    it "leaves a logged in browser's session row and cookies alone" do
      log_in
      before = Session.sole.attributes
      travel 1.day
      state
      expect(response).to have_http_status(:ok)
      expect(set_cookie_lines).to be_empty
      expect(Session.sole.attributes).to eq(before)
    end
  end

  describe "its limit" do
    include_context "rate limits"

    let(:ip) { "127.0.0.1" }

    it "is 300 a minute from one IP, then a 429 with no body" do
      preload("tvs", "tv_state", ip, 299)
      state
      expect(response).to have_http_status(:ok)
      expect(state).to be_empty
      expect(response).to have_http_status(:too_many_requests)
    end

    it "is a count of its own, both ways" do
      preload("tvs", "tv_state", ip, 300)
      get tv_room_path(game.code)
      expect(response).to have_http_status(:ok)
      post display_preferences_path, params: {card_colors: "classic"}
      expect(response).to have_http_status(:no_content)
      post games_path
      expect(response).to have_http_status(:redirect)

      store.clear
      preload("display_preferences", "display_preferences", ip, 120)
      preload("room_creation", nil, ip, 10)
      post display_preferences_path, params: {card_colors: "classic"}
      expect(response).to have_http_status(:too_many_requests)
      post games_path
      expect(response).to have_http_status(:too_many_requests)
      state
      expect(response).to have_http_status(:ok)
    end
  end
end
