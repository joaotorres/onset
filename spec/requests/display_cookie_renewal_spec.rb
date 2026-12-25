require "rails_helper"

# SPEC §10 Themes and Palette, "Stored per browser": every page the layout
# renders sends each accepted display cookie back with a fresh year, since
# Safari caps a cookie a script writes at 7 days but keeps one the server sends.
RSpec.describe "Display cookie renewal" do
  include_context "players"

  def join!(name = "Alice", color = "#E74C3C")
    post game_players_path(game.code), params: {player: {name: name, color: color}}
  end

  pages = {
    "landing" => -> { get root_path },
    "How to play" => -> { get how_to_play_path },
    "join page" => -> { get join_game_players_path(game.code) },
    "big screen" => -> { get game_path(game.code) },
    "TV code form" => -> { get tv_path },
    "TV screen" => -> { get tv_room_path(game.code) },
    "player screen" => -> {
      join!
      get game_controller_path(game.code)
    }
  }

  pages.each do |name, visit|
    it "renews theme=light on the #{name}" do
      cookies[:theme] = "light"
      instance_exec(&visit)
      expect(response).to have_http_status(:ok)
      expect_year_long_cookie("theme", "light")
    end
  end

  it "renews theme=dark alone" do
    cookies[:theme] = "dark"
    get root_path
    expect_year_long_cookie("theme", "dark")
    expect(cookie_line("card_colors")).to be_nil
  end

  it "renews card_colors=colorblind alone" do
    cookies[:card_colors] = "colorblind"
    get how_to_play_path
    expect_year_long_cookie("card_colors", "colorblind")
    expect(cookie_line("theme")).to be_nil
  end

  it "renews both cookies on one response" do
    cookies[:card_colors] = "colorblind"
    cookies[:theme] = "light"
    get root_path
    expect_year_long_cookie("theme", "light")
    expect_year_long_cookie("card_colors", "colorblind")
  end

  it "sets neither cookie without one, and never sends back a value it does not accept" do
    get root_path
    expect(cookie_line("theme")).to be_nil
    expect(cookie_line("card_colors")).to be_nil

    cookies[:theme] = "blue"
    cookies[:card_colors] = "x"
    get how_to_play_path
    expect(cookie_line("theme")).to be_nil
    expect(cookie_line("card_colors")).to be_nil
  end

  it "renews on the join page rendered back with a taken name" do
    join!("Alice", Player::PRESET_COLORS[0])
    cookies[:theme] = "dark"
    cookies[:card_colors] = "colorblind"
    join!("Alice", Player::PRESET_COLORS[1])
    expect(response).to have_http_status(:unprocessable_content)
    expect_year_long_cookie("theme", "dark")
    expect_year_long_cookie("card_colors", "colorblind")
  end

  it "renews on none of a 204 action, the clock and a redirect" do
    join!
    cookies[:theme] = "light"
    cookies[:card_colors] = "colorblind"

    post ready_game_path(game.code)
    expect(response).to have_http_status(:no_content)
    expect(cookie_line("theme")).to be_nil
    expect(cookie_line("card_colors")).to be_nil

    get "/clock"
    expect(cookie_line("theme")).to be_nil
    expect(cookie_line("card_colors")).to be_nil

    get join_by_code_path(code: game.code)
    expect(response).to have_http_status(:redirect)
    expect(cookie_line("theme")).to be_nil
    expect(cookie_line("card_colors")).to be_nil
  end

  it "renews on none of the static unsupported-browser page" do
    cookies[:theme] = "light"
    cookies[:card_colors] = "colorblind"
    get root_path, headers: {"User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Trident/7.0; rv:11.0) like Gecko"}
    expect(response).to have_http_status(:not_acceptable)
    expect(cookie_line("theme")).to be_nil
    expect(cookie_line("card_colors")).to be_nil
  end

  # SPEC §5, Rate limits: the landing and the join page come back with a 429.
  context "over a rate limit" do
    include_context "rate limits"

    before do
      cookies[:theme] = "light"
      cookies[:card_colors] = "colorblind"
    end

    it "renews on the landing shown back over the room-creation limit" do
      11.times { post games_path }
      expect(response).to have_http_status(:too_many_requests)
      expect(response.body).to include("Too many new games. Try again in a minute.")
      expect_year_long_cookie("theme", "light")
      expect_year_long_cookie("card_colors", "colorblind")
    end

    it "renews on the join page shown back over the joining limit" do
      21.times { |i| join!("P#{i}") }
      expect(response).to have_http_status(:too_many_requests)
      expect(response.body).to include("Too many join attempts. Try again in a minute.")
      expect_year_long_cookie("theme", "light")
      expect_year_long_cookie("card_colors", "colorblind")
    end

    it "renews on none of a bodiless in-game 429" do
      join!
      31.times { post ready_game_path(game.code) }
      expect(response).to have_http_status(:too_many_requests)
      expect(cookie_line("theme")).to be_nil
      expect(cookie_line("card_colors")).to be_nil
    end
  end
end
