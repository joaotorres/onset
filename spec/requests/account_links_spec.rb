require "rails_helper"

# SPEC, Accounts, Where an account shows (the account links at the top); DESIGN v18, Components > Account links.
RSpec.describe "Account links", type: :request do
  let(:game) { Game.create! }
  let(:join_path) { join_game_players_path(game.code) }

  def links = doc.at_css("#account_links")

  def link_texts = links.css("a, button").map { |a| a.text.strip }

  def login_href(return_to) = login_path(return_to: return_to)

  def logout_form = links.css("form[action='#{logout_path}'][method=post] button[type=submit]")

  describe "a guest" do
    {
      "the landing" => [-> { root_path }, "/"],
      "the join page" => [-> { join_game_players_path(game.code) }, nil],
      "How to play" => [-> { how_to_play_path }, "/how-to-play"]
    }.each do |name, (path, return_to)|
      it "sees Log in at the top of #{name}, returning to the page, and no old line" do
        get instance_exec(&path)
        expect(link_texts).to eq(["Log in"])
        expect(links.at_css("a")["href"]).to eq(login_href(return_to || join_game_players_path(game.code)))
        expect(logout_form).to be_empty
        expect(response.body).not_to include("Log in to keep your stats")
        expect(doc.at_css("#account_line")).to be_nil
      end
    end

    it "returns from How to play to the page with the room code when the visit has a valid one" do
      get how_to_play_path(game: game.code)
      expect(links.at_css("a")["href"]).to eq(login_href("/how-to-play?game=#{game.code}"))
    end

    it "carries no query on How to play for a room code that is not one" do
      get how_to_play_path(game: "<script>")
      expect(links.at_css("a")["href"]).to eq(login_href("/how-to-play"))
    end

    it "returns a join page drawn by a refused join to the join address, not the POST's path" do
      post game_players_path(game.code), params: {player: {name: "", color: Player::PRESET_COLORS.first}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(links.at_css("a")["href"]).to eq(login_href(join_path))
    end

    it "keeps the join page's own line under Join beside the top link" do
      get join_path
      expect(doc.at_css("#join_account_line a").text).to eq("Log in to count this game in your stats")
    end

    it "sends a login started at the top back to the page it was pressed on" do
      get how_to_play_path(game: game.code)
      get links.at_css("a")["href"]
      expect(doc.at_css("input[name=return_to]")["value"]).to eq("/how-to-play?game=#{game.code}")
      post login_path, params: {email: "ada@example.com", return_to: "/how-to-play?game=#{game.code}"}
      follow_redirect!
      try_code(emailed_code)
      # a new account names itself first, the return address riding along (SPEC, Accounts, Name and colors)
      expect(response).to redirect_to(edit_account_path(return_to: "/how-to-play?game=#{game.code}"))
    end

    it "sees none on the login steps" do
      get login_path
      expect(doc.at_css("#account_links")).to be_nil
      post login_path, params: {email: "ada@example.com"}
      follow_redirect!
      expect(doc.at_css("#account_links")).to be_nil
    end
  end

  describe "a logged-in browser" do
    before { log_in }

    [
      ["the landing", -> { root_path }],
      ["the join page", -> { join_game_players_path(game.code) }],
      ["How to play", -> { how_to_play_path }],
      ["the name and colors page", -> { edit_account_path }],
      ["the delete account page", -> { delete_account_path }]
    ].each do |name, path|
      it "sees Your stats then Log out, no email, on #{name}" do
        get instance_exec(&path)
        expect(link_texts).to eq(["Your stats", "Log out"])
        expect(links.at_css("a")["href"]).to eq("/stats")
        expect(logout_form.size).to eq(1)
        expect(links.text).not_to include("ada@example.com")
        expect(doc.at_css("#account_line")).to be_nil
      end
    end

    it "sees Log out alone on stats, with no Log out at its foot" do
      get stats_path
      expect(link_texts).to eq(["Log out"])
      expect(logout_form.size).to eq(1)
      expect(doc.css("form[action='#{logout_path}']").size).to eq(1)
      expect(doc.at_css("main nav #account_links form")).to be_present
      expect(doc.at_css("main").text).to include("ada@example.com")
      expect(doc.at_css("a[href='#{delete_account_path}']").text).to eq("Delete account")
    end

    it "keeps the join page's line under Join" do
      get join_game_players_path(game.code)
      expect(doc.at_css("#join_account_line").text.squish).to include("Playing as ada@example.com.")
    end

    it "logs out from the top to the landing, sending logged_out" do
      get how_to_play_path
      post logout_path
      expect(response).to redirect_to("/")
      follow_redirect!
      expect(tracked_events).to eq([["logged_out", {}]])
    end
  end

  describe "where there are none" do
    it "sends the login steps, the login link page, the big screen and the player screen without them" do
      user = User.create!(email_address: "ada@example.com")
      pages = [login_path, game_path(game.code), game_controller_path(game.code)]
      pages.each do |path|
        get path
        expect(doc.at_css("#account_links")).to be_nil, path
      end
      log_in
      (pages + [login_code_path]).each do |path|
        get path
        expect(doc.at_css("#account_links")).to be_nil, path
      end
      expect(user).to be_persisted
    end
  end
end
