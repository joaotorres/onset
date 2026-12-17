require "rails_helper"

# SPEC Win by 2: the landing checkbox, the create, the last options, the waiting lines, How to play.
RSpec.describe "Win by 2", type: :request do
  describe "POST /games" do
    it "creates a Win by 2 room with mode=quick&win_by_two=1" do
      post games_path, params: {mode: "quick", win_by_two: "1"}
      expect(Game.last).to have_attributes(quick?: true, win_by_two: true)
    end

    it "ignores it with Standard, any other value or none" do
      post games_path, params: {mode: "standard", win_by_two: "1"}
      expect(Game.last.win_by_two).to be false
      post games_path, params: {win_by_two: "1"}
      expect(Game.last.win_by_two).to be false
      post games_path, params: {mode: "quick", win_by_two: "0"}
      expect(Game.last.win_by_two).to be false
      post games_path, params: {mode: "quick"}
      expect(Game.last.win_by_two).to be false
    end

    it "mixes with Hide scores, Deck levels and a bot" do
      post games_path, params: {mode: "quick", win_by_two: "1", hide_scores: "1", deck_levels: "1", bot_level: "easy"}
      game = Game.last
      expect(game).to have_attributes(win_by_two: true, hide_scores: true, deck_levels: true)
      expect(game.players.count).to eq(1)
    end

    it "keeps it through Play again" do
      game = Game.create!(mode: :quick, win_by_two: true).tap(&:start!)
      game.update!(status: :ended)
      game.restart!
      expect(game.reload.win_by_two).to be true
    end

    it "remembers the room's value for a logged-in User, off after a Standard room" do
      log_in("ada@example.com")
      post games_path, params: {mode: "quick", win_by_two: "1"}
      user = User.find_by!(email_address: "ada@example.com")
      expect(user.game_options[:win_by_two]).to be true
      post games_path, params: {mode: "standard", win_by_two: "1"}
      expect(user.reload.game_options[:win_by_two]).to be false
    end
  end

  describe "the landing" do
    def form(html) = Nokogiri::HTML(html).at_css("form[action='#{games_path}']")

    it "has the unchecked checkbox right after the mode toggle, shown by :has() only with First to 5" do
      get root_path
      f = form(response.body)
      box = f.at_css("input[name=win_by_two][value='1']")
      expect(box).to be_present
      expect(box["checked"]).to be_nil
      expect(f.text).to include("Win by 2 points")
      row = box.ancestors("label").first
      expect(row["data-win-by-two-row"]).not_to be_nil
      expect(row.previous_element.name).to eq("fieldset")
      expect(row.previous_element.at_css("input[name=mode][value=quick]")).to be_present
      expect(row.next_element.at_css("legend").text).to eq("A bot")
    end

    it "checks it for a User whose last room had it, and not after a Standard room or a stored hash without the key" do
      user = User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      log_in("ada@example.com")
      {{"mode" => "quick", "win_by_two" => true} => true, {"mode" => "standard", "win_by_two" => false} => false, {"mode" => "quick"} => false}.each do |stored, checked|
        user.update!(last_game_options: stored)
        get root_path
        expect(form(response.body).at_css("input[name=win_by_two]")["checked"].present?).to eq(checked)
      end
    end
  end

  describe "the waiting lines" do
    let(:game) { Game.create!(mode: :quick, win_by_two: true) }
    let!(:alice) { sign_in_player }

    let(:line) { "First to 5, and a win needs a 2-point lead" }

    def big_hero
      get game_path(game.code)
      Nokogiri::HTML(response.body).at_css("[data-hero-text]")
    end

    it "shows the line last on the big screen, with an aria-hidden mark, counted in option_lines" do
      game.update!(hide_scores: true, deck_levels: true)
      text = big_hero
      expect(text["data-option-lines"]).to eq("3")
      expect(text.text.index("The deck shows")).to be < text.text.index(line)
      expect(text.at_css("[data-win-by-two-mark]")["aria-hidden"]).to eq("true")
    end

    it "shows the line last on the player screen, with an aria-hidden mark" do
      game.update!(hide_scores: true, deck_levels: true)
      lines = status.css("[data-option-line]")
      expect(lines.size).to eq(3)
      expect(lines.last.text.strip).to eq(line)
      expect(lines.last.at_css("[data-win-by-two-mark]")["aria-hidden"]).to eq("true")
    end

    it "shows nothing in a room without it" do
      game.update!(win_by_two: false)
      expect(big_hero.text).not_to include(line)
      expect(status.text).not_to include(line)
    end
  end

  describe "How to play" do
    it "tells the rule" do
      get how_to_play_path
      expect(response.body).to include("The game ends when the deck runs out, or in First to 5 when someone reaches 5 points (with Win by 2, 5 points and a lead of 2). Most points wins.")
      expect(response.body).not_to include("quick game")
    end
  end
end
