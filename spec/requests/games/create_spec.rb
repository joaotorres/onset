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
        expect(saved).to eq("mode" => "quick", "hide_scores" => true, "deck_levels" => true)

        post games_path
        expect(saved).to eq("mode" => "standard", "hide_scores" => false, "deck_levels" => false)
      end

      it "writes no User for a guest" do
        User.create!(email_address: "ada@example.com")
        expect { post games_path, params: {mode: "quick"} }.to change(Game, :count).by(1)
        expect(saved).to eq({})
      end
    end

    context "when rate limited" do
      include_context "rate limits"

      it "leaves a logged-in User's last game options unchanged on a refused create" do
        log_in("ada@example.com")
        10.times { post games_path }
        post games_path, params: {mode: "quick", hide_scores: "1", deck_levels: "1"}
        expect(response).to have_http_status(:too_many_requests)
        expect(User.find_by!(email_address: "ada@example.com").game_options)
          .to eq(mode: "standard", hide_scores: false, deck_levels: false)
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
