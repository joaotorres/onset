require "rails_helper"

RSpec.describe "Games" do
  describe "POST /games" do
    it "creates a game and redirects to the creator's join page" do
      expect { post games_path }.to change(Game, :count).by(1)
      expect(response).to redirect_to(join_game_players_path(Game.last.code))
    end

    it "sets the host cookie" do
      post games_path
      expect(cookies[:host_game]).to be_present
    end

    it "creates a standard game by default" do
      post games_path
      expect(Game.last).to be_standard
    end

    it "creates a quick game when mode=quick" do
      post games_path, params: {mode: "quick"}
      expect(Game.last).to be_quick
    end

    it "creates a standard game when mode=standard" do
      post games_path, params: {mode: "standard"}
      expect(Game.last).to be_standard
    end

    # SPEC, Accounts, Last game options.
    describe "a logged-in User's last game options" do
      def saved = User.find_by!(email_address: "ada@example.com").read_attribute(:last_game_options)

      it "stores the created room's three options, and an option turned off is remembered off" do
        log_in("ada@example.com")
        post games_path, params: {mode: "quick", hide_scores: "1", deck_levels: "1"}
        expect(saved).to eq("mode" => "quick", "hide_scores" => true, "deck_levels" => true, "win_by_two" => false, "bot_level" => "none")

        post games_path
        expect(saved).to eq("mode" => "standard", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false, "bot_level" => "none")
      end

      # SPEC, AI opponent > Adding a bot from the landing, Remembered.
      it "stores the landing's bot choice with the three options, and No bot for a missing or invalid one" do
        log_in("ada@example.com")
        %w[easy medium hard].each do |level|
          post games_path, params: {mode: "quick", hide_scores: "1", bot_level: level}
          expect(saved).to eq("mode" => "quick", "hide_scores" => true, "deck_levels" => false, "win_by_two" => false, "bot_level" => level)
        end

        post games_path
        expect(saved["bot_level"]).to eq("none")

        post games_path, params: {bot_level: "hard"}
        post games_path, params: {bot_level: "bogus"}
        expect(saved["bot_level"]).to eq("none")
      end

      it "writes no User for a guest" do
        User.create!(email_address: "ada@example.com")
        expect { post games_path, params: {mode: "quick", bot_level: "easy"} }.to change(Game, :count).by(1)
        expect(Game.last.players.sole.bot_level).to eq("easy")
        expect(saved).to eq({})
      end

      it "is left as it was by a bot added or removed on the waiting screen" do
        log_in("ada@example.com")
        post games_path, params: {bot_level: "medium"}
        game = Game.last
        before = saved
        post game_bots_path(game.code), params: {level: "hard"}
        delete game_bot_path(game.code, game.players.bots.order(:id).first)
        expect(game.players.bots.pluck(:bot_level)).to eq(["hard"])
        expect(saved).to eq(before)
      end

      it "is left as it was by a waiting bot's level changed" do
        log_in("ada@example.com")
        post games_path, params: {bot_level: "medium"}
        game = Game.last
        before = saved
        bot = game.players.bots.sole
        patch game_bot_path(game.code, bot), params: {level: "hard"}
        expect(bot.reload.bot_level).to eq("hard")
        expect(saved).to eq(before)
        expect(saved["bot_level"]).to eq("medium")
      end
    end

    context "when rate limited" do
      include_context "rate limits"

      it "leaves a logged-in User's last game options unchanged on a refused create" do
        log_in("ada@example.com")
        10.times { post games_path }
        post games_path, params: {mode: "quick", hide_scores: "1", deck_levels: "1", bot_level: "hard"}
        expect(response).to have_http_status(:too_many_requests)
        expect(User.find_by!(email_address: "ada@example.com").game_options)
          .to eq(mode: "standard", hide_scores: false, deck_levels: false, win_by_two: false, bot_level: "none")
      end

      it "returns 429 after 10 requests a minute" do
        10.times { post games_path }
        expect(response).not_to have_http_status(:too_many_requests)

        expect { post games_path }.not_to change(Game, :count)
        expect(response).to have_http_status(:too_many_requests)
        expect(response.body).to include("Try again in a minute.")
      end
    end
  end
end
