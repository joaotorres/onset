require "rails_helper"

RSpec.describe "Lobbies", type: :request do
  describe "GET /" do
    it "returns 200" do
      get root_path
      expect(response).to have_http_status(:ok)
    end

    it "has one Start a game form with a Standard / First to 5 toggle, Standard checked" do
      get root_path
      forms = doc.css("form[action='#{games_path}'][method=post]")
      expect(forms.size).to eq(1)
      radios = forms.first.css("input[type=radio][name=mode]")
      expect(radios.map { |r| r["value"] }).to eq(%w[standard quick])
      expect(radios.select { |r| r["checked"] }.map { |r| r["value"] }).to eq(["standard"])
      expect(forms.first.text).to include("Standard", "First to #{Game::QUICK_WIN_SCORE}")
      expect(forms.first.css("button, input[type=submit]").map { |b| b.text.strip.presence || b["value"] })
        .to eq(["Start a game"])
      expect(forms.first.text).to include("Play from this screen, then invite the others")
    end

    it "has an unchecked Hide scores checkbox between the toggle and Start a game, working with no JavaScript" do
      get root_path
      form = doc.at_css("form[action='#{games_path}']")
      box = form.at_css("input[type=checkbox][name=hide_scores]")
      expect(box["value"]).to eq("1")
      expect(box["checked"]).to be_nil
      expect(form.at_css("label:has(input[name=hide_scores])").text.strip).to eq("Hide scores until the end")
      order = form.css("input[name=mode], input[name=hide_scores], button").map { |e| e["name"] || "button" }
      expect(order).to eq(%w[mode mode hide_scores button])
    end

    it "has an unchecked Show the deck as levels checkbox directly under Hide scores, working with no JavaScript" do
      get root_path
      form = doc.at_css("form[action='#{games_path}']")
      box = form.at_css("input[type=checkbox][name=deck_levels]")
      expect(box["value"]).to eq("1")
      expect(box["checked"]).to be_nil
      expect(form.at_css("label:has(input[name=deck_levels])").text.strip).to eq("Show the deck as levels")
      order = form.css("input[name=mode], input[name=hide_scores], input[name=deck_levels], button").map { |e| e["name"] || "button" }
      expect(order).to eq(%w[mode mode hide_scores deck_levels button])
    end

    it "uses the devices-first copy and no old wording" do
      get root_path
      text = doc.at_css("body").text
      expect(text).to include("Set, played live in the room. Everyone plays on their own screen, and a big screen is optional.")
      expect(text).not_to include("Start quick game")
      expect(text).not_to include("This screen becomes the board")
      expect(text).not_to match(/phone|controller|\bTV\b/i)
      expect(text).to include("New to Set? How to play")
    end

    it "shows Room not found under an empty, red-bordered code field" do
      get join_by_code_path, params: {code: "ZZZZZZ"}
      follow_redirect!
      expect(doc.at_css("p.text-red-400")&.text).to eq("Room not found")
      field = doc.at_css("input#room_code")
      expect(field["value"]).to be_blank
      expect(field["class"]).to include("border-red-500")
    end

    # SPEC §8 Landing, A logged-in player's last choices; Accounts, Last game options.
    describe "the form set to a logged-in User's last game options" do
      let(:user) { User.create!(email_address: "ada@example.com", last_player_name: "Ada") }

      def form_state
        form = doc.at_css("form[action='#{games_path}']")
        [form.css("input[name=mode][checked]").map { |r| r["value"] },
          form.at_css("input[name=hide_scores]")["checked"].present?,
          form.at_css("input[name=deck_levels]")["checked"].present?]
      end

      it "reads back each combination as saved" do
        user
        log_in("ada@example.com")
        [["quick", true, true], ["standard", true, false], ["quick", false, true], ["standard", false, false]].each do |mode, hide, levels|
          user.update!(last_game_options: {"mode" => mode, "hide_scores" => hide, "deck_levels" => levels})
          get root_path
          expect(form_state).to eq([[mode], hide, levels])
        end
      end

      it "shows the defaults for a guest, a User with none saved and unexpected values" do
        user.update!(last_game_options: {"mode" => "quick", "hide_scores" => true, "deck_levels" => true})
        get root_path
        expect(form_state).to eq([["standard"], false, false])

        log_in("ada@example.com")
        [{}, {"mode" => "bogus", "hide_scores" => "1", "deck_levels" => "1"}].each do |stored|
          user.update!(last_game_options: stored)
          get root_path
          expect(form_state).to eq([["standard"], false, false])
        end
      end

      it "shows the defaults after logout and the saved options again after the next login" do
        user.update!(last_game_options: {"mode" => "quick", "hide_scores" => true, "deck_levels" => false})
        log_in("ada@example.com")
        post logout_path
        get root_path
        expect(form_state).to eq([["standard"], false, false])

        log_in("ada@example.com")
        get root_path
        expect(form_state).to eq([["quick"], true, false])
      end

      context "when a create is rate limited" do
        include_context "rate limits"

        it "sets the re-rendered landing the same way" do
          user.update!(last_game_options: {"mode" => "quick", "hide_scores" => false, "deck_levels" => true})
          log_in("ada@example.com")
          11.times { post games_path, params: {mode: "quick", deck_levels: "1"} }
          expect(response).to have_http_status(:too_many_requests)
          expect(form_state).to eq([["quick"], false, true])
        end
      end

      # SPEC, AI opponent > Adding a bot from the landing, Remembered.
      describe "the bot choice" do
        def bot_choice = doc.at_css("form[action='#{games_path}']").css("input[name=bot_level][checked]").map { |r| r["id"] }

        it "comes set to the saved level, No bot for none" do
          user
          log_in("ada@example.com")
          {"easy" => "bot_level_easy", "medium" => "bot_level_medium", "hard" => "bot_level_hard", "none" => "bot_level_none"}.each do |saved, id|
            user.update!(last_game_options: {"mode" => "quick", "bot_level" => saved})
            get root_path
            expect(bot_choice).to eq([id])
          end
        end

        it "is No bot for a guest, a User with none saved, options from before the bot choice and unexpected values" do
          user.update!(last_game_options: {"bot_level" => "hard"})
          get root_path
          expect(bot_choice).to eq(["bot_level_none"])

          log_in("ada@example.com")
          [{}, {"mode" => "quick", "hide_scores" => true, "deck_levels" => true}, {"bot_level" => "bogus"}, {"bot_level" => true}].each do |stored|
            user.update!(last_game_options: stored)
            get root_path
            expect(bot_choice).to eq(["bot_level_none"])
          end
        end

        it "is No bot after logout and the saved level again after the next login" do
          user.update!(last_game_options: {"bot_level" => "medium"})
          log_in("ada@example.com")
          post logout_path
          get root_path
          expect(bot_choice).to eq(["bot_level_none"])

          log_in("ada@example.com")
          get root_path
          expect(bot_choice).to eq(["bot_level_medium"])
        end

        context "when a create is rate limited" do
          include_context "rate limits"

          it "sets the re-rendered landing's bot choice the same way" do
            user.update!(last_game_options: {"bot_level" => "easy"})
            log_in("ada@example.com")
            10.times { post games_path, params: {bot_level: "hard"} }
            post games_path
            expect(response).to have_http_status(:too_many_requests)
            expect(bot_choice).to eq(["bot_level_hard"])
          end
        end
      end

      it "is changed by no join, Play again or name and colors save" do
        saved = {"mode" => "quick", "hide_scores" => true, "deck_levels" => true}
        user.update!(last_game_options: saved)
        log_in("ada@example.com")
        game = Game.create!
        post game_players_path(game.code), params: {player: {name: "Ada", color: presets.first}}
        game.update!(status: :ended, board: [], deck: [], discard: [])
        post ready_game_path(game.code)
        patch account_path, params: {name: "Ada", preferred_colors: [presets.last]}
        expect(user.reload.read_attribute(:last_game_options)).to eq(saved)
      end
    end
  end

  describe "GET /join" do
    let(:game) { Game.create! }

    it "redirects to the room's join page, ignoring case and spaces" do
      get join_by_code_path, params: {code: " #{game.code.downcase} "}
      expect(response).to redirect_to(join_game_players_path(game.code))
    end

    it "sends unknown codes back to the landing page with an alert" do
      get join_by_code_path, params: {code: "ZZZZZZ"}
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("Room not found")
    end
  end

  describe "GET /how-to-play" do
    it "names both lockout lengths" do
      get how_to_play_path
      expect(response.parsed_body.text.squish).to include("you're locked out for #{Game::SHORT_LOCKOUT} seconds, or #{Game::CLAIM_TIMEOUT} if you had no point to lose")
    end

    it "returns 200 and renders the four sections" do
      get how_to_play_path
      expect(response).to have_http_status(:ok)
      ["Every card has four features", "What makes a Set", "Almost, but not a Set", "Playing Onset"].each do |heading|
        expect(response.body).to include(heading)
      end
    end

    it "describes devices-first play with the big screen optional" do
      get how_to_play_path
      text = response.parsed_body.text.squish
      [
        "Onset is the card game Set, played live. Everyone plays on their own phone or computer, sees the same cards and races to spot a Set. A big screen the whole table can see is optional.",
        "Join on your screen",
        "Start a game, or join one with its room code, link or QR, then pick a name and a color.",
        "Twelve cards go up on every player screen, and on the big screen if you use one. Everyone sees the same cards at the same time.",
        "Tap SET! on your screen, then pick the three cards within 15 seconds. Nobody else can call while you pick."
      ].each { |copy| expect(text).to include(copy) }
      ["Join from your phone", "Scan the code on the big screen", "on your phone", "from their phone"].each do |old|
        expect(text).not_to include(old)
      end
    end

    it "links back to the game's player screen when given its code" do
      get how_to_play_path, params: {game: "ABC234"}
      expect(response.body).to include(%(href="/games/ABC234/controller">Back to the game</a>))
    end

    it "points ← Back at the game's player screen when given its code" do
      get how_to_play_path, params: {game: "ABC234"}
      expect(response.body).to include(%(href="#{game_controller_path("ABC234")}">← Back</a>))
    end

    it "points ← Back at the root with no game param" do
      get how_to_play_path
      expect(response.body).to include(%(href="#{root_path}">← Back</a>))
      expect(response.body).not_to include("Back to the game")
    end

    describe "the width standard" do
      let(:html) do
        get how_to_play_path
        response.parsed_body
      end

      def classes(node) = node["class"].to_s.split

      it "caps the three running prose elements at 65ch" do
        [
          "Onset is the card game Set, played live.",
          "Each feature comes in three versions",
          "Three cards where each feature is either"
        ].each do |start|
          prose = html.css("main p").find { |p| p.text.squish.start_with?(start) }
          expect(classes(prose)).to include("max-w-[65ch]")
        end
      end

      it "gives the headline no max-width" do
        expect(classes(html.at_css("h1")).grep(/\Amax-w-/)).to be_empty
      end

      it "holds the content in the 944px box inside the gutter wrapper" do
        box = html.at_css("main > div > div")
        expect(classes(box)).to include("mx-auto", "max-w-[944px]")
        expect(classes(box).grep(/\A(md:)?px-/)).to be_empty
        expect(classes(box.parent)).to include("px-5", "sm:px-8", "lg:px-10")
      end

      it "puts the byline footer in the same box" do
        box = html.at_css("footer.byline-footer > div > div")
        expect(classes(box)).to include("mx-auto", "max-w-[944px]", "text-center")
        expect(classes(box.parent)).to include("px-5", "sm:px-8", "lg:px-10")
      end

      it "uses none of the old caps" do
        ["max-w-2xl", "max-w-3xl", "max-w-5xl"].each do |cap|
          expect(html.css("[class~='#{cap}']")).to be_empty
        end
      end
    end

    ["https://example.com", "//example.com", "/\\example.com", "example.com/ABC234"].each do |url|
      it "ignores game=#{url} and goes back to the root" do
        get how_to_play_path, params: {game: url}
        expect(response.body).to include(%(href="#{root_path}">← Back</a>))
        expect(response.body).not_to include("Back to the game")
        expect(response.body).not_to include("example.com")
      end
    end
  end
end
