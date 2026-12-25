require "rails_helper"

# SPEC, TV screen > Getting there, Creating a room; §5, POST /tv and Rate limits, Room creation.
# spec/requests/tv_host_spec.rb covers who hosts the room.
RSpec.describe "Creating a room on the TV screen", type: :request do
  def create_error = doc.at_css("#create_room_error").text.strip
  def marked_colors = doc.css("input[name=card_colors][checked]").map { |input| input["value"] }
  def focused = doc.css("[autofocus]").map { |control| control["id"] }

  old_browsers = {
    "a Samsung TV (Tizen 5.5, Chrome 69)" => "Mozilla/5.0 (SMART-TV; LINUX; Tizen 5.5) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/3.0 Chrome/69.0.3497.106 TV Safari/537.36",
    "an old desktop Chrome" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/69.0.3497.100 Safari/537.36"
  }
  current = {"a current Chrome" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36"}

  old_browsers.merge(current).each do |name, agent|
    it "creates a room for #{name} and goes to its screen" do
      expect { post tv_path, headers: {"User-Agent" => agent} }.to change(Game, :count).by(1)
      expect(response).to redirect_to("/tv/#{Game.last.code}")
    end
  end

  old_browsers.each do |name, agent|
    it "keeps POST /games shut to #{name}" do
      expect { post games_path, headers: {"User-Agent" => agent} }.not_to change(Game, :count)
      expect(response).to have_http_status(:not_acceptable)
    end
  end

  it "makes a Standard room, every option off, with nobody in it, whatever else is sent" do
    post tv_path, params: {mode: "quick", win_by_two: "1", hide_scores: "1", deck_levels: "1", bot_level: "easy", code: "NOPE99"}
    expect(Game.last).to have_attributes(mode: "standard", win_by_two: false, hide_scores: false, deck_levels: false, first_joiner_hosts: true, host_player_id: nil, status: "waiting")
    expect(Game.last.players).to be_empty
  end

  it "creates nothing on opening /tv" do
    expect { get tv_path }.not_to change(Game, :count)
  end

  it "leaves a landing room its creator's" do
    post games_path
    expect(Game.last.first_joiner_hosts).to be(false)
  end

  it "gives the browser no host cookie, and none of a host's requests" do
    post tv_path
    game = Game.last
    expect(cookie_line("host_game")).to be_nil
    2.times { create_player(game, last_seen_at: Time.current) }

    [
      -> { post start_game_path(game.code) },
      -> { post restart_game_path(game.code) },
      -> { post game_bots_path(game.code), params: {level: "easy"} },
      -> { patch "/games/#{game.code}/options", params: {mode: "quick"} }
    ].each do |request|
      request.call
      expect(response).to have_http_status(:forbidden)
    end
    expect(game.reload).to have_attributes(status: "waiting", mode: "standard")
  end

  it "leaves a logged-in User's last game options alone" do
    log_in("ada@example.com")
    post games_path, params: {mode: "quick", hide_scores: "1", bot_level: "hard"}
    ada = User.find_by!(email_address: "ada@example.com")
    expect { post tv_path }.not_to change { ada.reload.read_attribute(:last_game_options) }
    expect(Game.last.first_joiner_hosts).to be(true)
  end

  describe "the CSRF check" do
    around do |example|
      ActionController::Base.allow_forgery_protection = true
      example.run
    ensure
      ActionController::Base.allow_forgery_protection = false
    end

    it "refuses a create without a valid token, which creates nothing" do
      [{}, {authenticity_token: "made-up"}].each do |params|
        expect { post tv_path, params: params }.not_to change(Game, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    it "takes the page's own token, which only Create a room carries" do
      get tv_path
      carriers = doc.css("[name=authenticity_token]")
      expect(carriers.map { |control| [control.name, control["id"]] }).to eq([["button", "create_room"]])
      create = carriers.first
      expect([create["formmethod"], create["formaction"]]).to eq(["post", "/tv"])
      expect { post tv_path, params: {authenticity_token: create["value"]} }.to change(Game, :count).by(1)
    end
  end

  describe "the card colors cookie" do
    it "is written for a year by Color-blind, and the room's cards follow it" do
      post tv_path, params: {card_colors: "colorblind"}
      expect_year_long_cookie("card_colors", "colorblind")
      game = Game.last
      2.times { create_player(game) }
      game.start!
      get tv_room_path(game.code)
      expect(doc.at_css(".tv-board")["class"]).to eq("tv-board tv-board-colorblind")
    end

    it "is deleted by Classic" do
      cookies[:card_colors] = "colorblind"
      post tv_path, params: {card_colors: "classic"}
      expect(cookie_expiry("card_colors")).to be < Time.current
      expect(cookies[:card_colors]).to be_blank
    end
  end

  describe "the limit on room creation" do
    include_context "rate limits"

    def create_rooms(landing:, tv:)
      landing.times { post games_path }
      tv.times { post tv_path }
      expect(response).to have_http_status(:redirect)
      expect(Game.count).to eq(landing + tv)
    end

    it "is one count with the landing's: the eleventh is refused on /tv with its message and focus" do
      create_rooms(landing: 6, tv: 4)
      expect { post tv_path }.not_to change(Game, :count)
      expect(response).to have_http_status(:too_many_requests)
      expect(create_error).to eq("Too many new games. Try again in a minute.")
      expect(doc.at_css("#create_room")["aria-describedby"]).to eq("create_room_error")
      expect(focused).to eq(["create_room"])
      expect(doc.at_css("#room_code_error").text.strip).to eq("")
      expect(doc.at_css("#room_code")["aria-invalid"]).to be_nil
    end

    it "is one count with the landing's: the eleventh is refused on the landing with its message" do
      create_rooms(landing: 0, tv: 10)
      expect { post games_path }.not_to change(Game, :count)
      expect(response).to have_http_status(:too_many_requests)
      expect(doc.at_css("h1").text).not_to eq("TV screen")
      expect(response.body).to include("Too many new games. Try again in a minute.")
    end

    it "keeps and marks the card colors a refused create sent" do
      create_rooms(landing: 0, tv: 10)
      post tv_path, params: {card_colors: "colorblind"}
      expect(marked_colors).to eq(["colorblind"])
      expect_year_long_cookie("card_colors", "colorblind")

      post tv_path, params: {card_colors: "classic"}
      expect(marked_colors).to eq(["classic"])
      expect(cookies[:card_colors]).to be_blank
    end
  end
end
