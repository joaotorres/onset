require "rails_helper"

# SPEC Shared: 8. Views & UX, Page titles and headings: the landing, the join
# page, the player screen and the big screen each have a title of their own
# and one h1, outside every broadcast target (WCAG 2.4.2, 1.3.1, ticket 231).
RSpec.describe "Page titles and headings" do
  let(:game) { Game.create! }
  let(:big_screen_hooks) { %w[#board #scoreboard #announcement #start_button #room_tile] }

  def title = doc.at_css("title").text
  def h1s = doc.css("h1")

  it "gives the landing its title and keeps the wordmark its one h1" do
    get root_path
    expect(title).to eq("Onset · Set, played live in the room")
    expect(h1s.map(&:text)).to eq(["Onset"])
  end

  describe "the join page" do
    def expect_join_page
      expect(title).to eq("Join room #{game.code} · Onset")
      expect(h1s.size).to eq(1)
      expect(h1s.first.text.squish).to eq("Joining room #{game.code}")
    end

    it "has its title and h1" do
      get join_game_players_path(game.code)
      expect_join_page
    end

    it "keeps them on a re-render after a refused join" do
      create_player(game, name: "Alex")
      post game_players_path(game.code), params: {player: {name: "Alex", color: game.free_colors.first}}
      expect(response).to have_http_status(:unprocessable_content)
      expect_join_page
    end
  end

  describe "the player screen" do
    def expect_player_screen
      get game_controller_path(game.code)
      expect(title).to eq("Room #{game.code} · Onset")
      expect(h1s.size).to eq(1)
      h1 = h1s.first
      expect(h1.text.squish).to eq("Room #{game.code}")
      expect(h1["class"].split).to include("sr-only")
      expect(h1.ancestors("#controller_status")).to be_empty
    end

    it "has its title and sr-only h1 in a waiting room" do
      sign_in_player
      expect_player_screen
    end

    it "has its title and sr-only h1 in a playing room" do
      sign_in_player
      create_player(game, name: "Bob")
      game.start!
      expect_player_screen
    end
  end

  describe "the big screen" do
    def expect_big_screen
      get game_path(game.code)
      expect(title).to eq("Big screen · Room #{game.code} · Onset")
      expect(h1s.size).to eq(1)
      h1 = h1s.first
      expect(h1.text.squish).to eq("Room #{game.code}")
      expect(h1["class"].split).to include("sr-only")
      big_screen_hooks.each { |hook| expect(h1.ancestors(hook)).to be_empty }
      expect(doc.at_css("[data-players] > h2")&.text).to eq("Players")
    end

    it "has its title, sr-only h1 and Players h2 in a waiting room" do
      expect_big_screen
    end

    it "has them in a playing room" do
      create_player(game, name: "Alex")
      create_player(game, name: "Bob")
      game.start!
      expect_big_screen
    end
  end

  describe "the TV screen" do
    it "has its title and h1 on the code form" do
      get tv_path
      expect(title).to eq("TV screen · Onset")
      expect(h1s.map(&:text)).to eq(["TV screen"])
    end

    it "has the room's title and hidden h1 on the room" do
      get tv_room_path(game.code)
      expect(title).to eq("TV screen · Room #{game.code} · Onset")
      expect(h1s.map { |h1| [h1.text.squish, h1["class"]] }).to eq([["Room #{game.code}", "tv-sr-only"]])
    end
  end

  it "keeps h1 and title out of the partials the broadcasts render" do
    %w[games/_board games/_scoreboard games/_announcement games/_room_tile players/_controller_status].each do |partial|
      source = Rails.root.join("app/views/#{partial}.html.erb").read
      expect(source).not_to match(/<h1|<title/), partial
    end
  end
end
