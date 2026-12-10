require "rails_helper"

# SPEC §8 Settings menu (Name and colors); DESIGN v20, Components > Settings menu.
RSpec.describe "Settings menu, Name and colors link", type: :request do
  let(:game) { Game.create! }

  def menu_link = doc.css("#settings_menu a").find { |a| a.text.strip == "Name and colors" }

  def edit_href(return_to) = edit_account_path(return_to: return_to)

  pages = {
    "the landing" => [-> { root_path }, -> { "/" }],
    "How to play" => [-> { how_to_play_path }, -> { "/how-to-play" }],
    "How to play from a room" => [-> { how_to_play_path(game: game.code) }, -> { "/how-to-play?game=#{game.code}" }],
    "the join page" => [-> { join_game_players_path(game.code) }, -> { "/games/#{game.code}/players/join" }],
    "the stats page" => [-> { stats_path }, -> { "/stats" }],
    "the delete account page" => [-> { delete_account_path }, -> { "/account/delete" }]
  }

  describe "logged in" do
    # a name and no preferred colors, so the join page shows
    before do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      log_in
    end

    pages.each do |name, (path, return_to)|
      it "links to the name and colors page from #{name}, returning to it" do
        get instance_exec(&path)
        expect(response).to have_http_status(:ok)
        expect(menu_link).to be_present
        expect(menu_link["href"]).to eq(edit_href(instance_exec(&return_to)))
      end
    end

    it "returns a join page drawn by a refused join to the join address" do
      post game_players_path(game.code), params: {player: {name: "", color: presets[0]}}
      expect(menu_link["href"]).to eq(edit_href(join_game_players_path(game.code)))
    end

    it "has none on the name and colors page and the big screen" do
      [edit_account_path, game_path(game.code)].each do |path|
        get path
        expect(doc.at_css("#settings_menu")).to be_present, path
        expect(menu_link).to be_nil, path
      end
    end

    it "has none on the player screen of a player in the room" do
      post game_players_path(game.code), params: {player: {name: "Ada", color: presets[0]}}
      follow_redirect!
      expect(doc.at_css("#settings_menu")).to be_present
      expect(menu_link).to be_nil
    end
  end

  describe "a guest" do
    pages.except("the stats page", "the delete account page").each do |name, (path, _)|
      it "has none on #{name}" do
        get instance_exec(&path)
        expect(doc.at_css("#settings_menu")).to be_present
        expect(menu_link).to be_nil
      end
    end
  end

  it "reads the new intro on the name and colors page" do
    log_in
    get edit_account_path
    expect(doc.at_css("main").text).to include("With a name and a color, opening a room's link joins you straight in.")
    expect(response.body).not_to include("joining a room takes one tap")
  end

  it "keeps the big screen's Join from this computer link from being prefetched" do
    get game_path(game.code)
    expect(doc.at_css("#join_here_link")["data-turbo-prefetch"]).to eq("false")
  end
end
