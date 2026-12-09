require "rails_helper"

# SPEC, Accounts, Where an account shows (Join page) and Claim profile; §5 Rate limits (Joining).
RSpec.describe "Claim profile", type: :request do
  include_context "players"

  let!(:ada) { User.create!(email_address: "ada@example.com") }

  def join_as(name, color = presets[0], code: game.code)
    post game_players_path(code), params: {player: {name: name, color: color}}
  end

  def join_page(code = game.code) = get(join_game_players_path(code))

  def continue_button = doc.at_css("form[action='#{continue_game_players_path(game.code)}'] button, form[action='#{continue_game_players_path(game.code)}'] input[type=submit]")

  def continue_words = doc.at_css("main").text.squish

  def account_text = doc.at_css("#join_account_line")&.text&.squish

  # A second browser of the same account: cookies gone, logged in again.
  def second_browser
    reset!
    log_in
  end

  describe "joining logged in" do
    before { log_in }

    it "gives the player the User's id and keeps the name for the next join page" do
      join_as("Ada L")
      expect(game.players.sole.user_id).to eq(ada.id)
      expect(ada.reload.last_player_name).to eq("Ada L")

      other_game = Game.create!
      join_page(other_game.code)
      field = doc.at_css("input[name='player[name]']")
      expect(field["value"]).to eq("Ada L")
      expect(field["readonly"]).to be_nil
    end

    it "sets no id and no name for a guest" do
      reset!
      join_as("Guest")
      expect(game.players.sole.user_id).to be_nil
      join_page
      expect(doc.at_css("input[name='player[name]']")["value"]).to be_blank
    end

    it "refuses a second Player for the User in the room and adds none" do
      join_as("Ada L")
      expect { join_as("Ada Two", presets[1]) }.not_to change(Player, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(continue_words).to include("You're in this room as Ada L")
      expect(continue_button).to be_present
      expect(ada.reload.last_player_name).to eq("Ada L")
    end

    it "refuses a second Player from another browser too, even once the game has started" do
      join_as("Ada L")
      second_browser
      game.update_columns(status: 1)
      expect { join_as("Ada Two", presets[1]) }.not_to change(Player, :count)
      expect(continue_words).to include("You're in this room as Ada L")
    end

    it "refuses the race at the unique index the same way" do
      join_as("Ada L")
      allow_any_instance_of(PlayersController).to receive(:existing_player).and_return(nil, game.players.first)
      expect { join_as("Ada Two", presets[1]) }.not_to change(Player, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(continue_words).to include("You're in this room as Ada L")
    end
  end

  describe "the join page's account line" do
    it "offers a guest the login that returns to the same join page" do
      join_page
      link = doc.at_css("#join_account_line a")
      expect(link.text.strip).to eq("Log in to count this game in your stats")
      expect(link["href"]).to eq(login_path(return_to: join_game_players_path(game.code)))
    end

    it "shows a logged-in browser the email, cut on one line with the whole in the title" do
      log_in
      join_page
      line = doc.at_css("#join_account_line")
      expect(line.css("p").map { |p| p.text.squish }).to eq(["Playing as ada@example.com.", "This game counts in your stats."])
      expect(line.at_css("p[title='ada@example.com']")).to be_present
      expect(line.at_css("a")).to be_nil
    end
  end

  describe "Continue as NAME" do
    before do
      log_in
      join_as("Ada L")
    end

    %w[waiting playing ended].each do |status|
      it "opens the Player's screen from a second browser in a #{status} room" do
        game.update_columns(status: Game.statuses.fetch(status))
        player = game.players.sole
        second_browser
        join_page
        expect(continue_words).to include("You're in this room as Ada L")
        expect(doc.at_css("form[action='#{game_players_path(game.code)}']")).to be_nil
        expect(continue_button.text.presence || continue_button["value"]).to eq("Continue as Ada L")

        expect { post continue_game_players_path(game.code) }.not_to change(Player, :count)
        expect(response).to redirect_to(game_controller_path(game.code))
        follow_redirect!
        expect(response).to have_http_status(:ok)
        expect(cookies[:player_token]).to be_present
        expect(game.players.sole).to eq(player)
      end
    end

    it "works in a full room" do
      (1...8).each { |i| create_player(game, name: "P#{i}") }
      second_browser
      join_page
      expect(continue_button).to be_present
      post continue_game_players_path(game.code)
      expect(response).to redirect_to(game_controller_path(game.code))
    end

    it "shows no join refusal over Continue in a full room" do
      (1...8).each { |i| create_player(game, name: "P#{i}") }
      second_browser
      join_page
      expect(continue_button).to be_present
      expect(response.body).not_to include("This room is full")
      expect(doc.at_css("[role=alert]")).to be_nil
    end

    it "shows no started-game alert over Continue" do
      # The race: a late join is refused with the alert, then the User's other browser joins before the page loads.
      reset!
      log_in("bob@example.com")
      game.update_columns(status: Game.statuses.fetch("playing"))
      post game_players_path(game.code), params: {player: {name: "Late", color: presets[1]}}
      expect(flash[:alert]).to eq("This game has already started.")
      create_player(game, name: "Bob", color: presets[1], user_id: User.find_by!(email_address: "bob@example.com").id)
      follow_redirect!
      expect(continue_button).to be_present
      expect(doc.at_css("[role=alert]")).to be_nil
    end

    it "keeps a full room's message for a guest" do
      (1...8).each { |i| create_player(game, name: "P#{i}") }
      reset!
      join_page
      expect(doc.at_css("[role=alert]").text).to include("This room is full")
      expect(doc.at_css("input[type=submit][value=Join]")["disabled"]).to be_present
    end

    it "gives the join page back to a guest, changing nothing" do
      reset!
      expect { post continue_game_players_path(game.code) }.not_to change(Player, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(doc.at_css("form[action='#{game_players_path(game.code)}']")).to be_present
      expect(cookies[:player_token]).to be_blank
    end

    it "gives the join page back to a User with no Player in the room" do
      other = Game.create!
      expect { post continue_game_players_path(other.code) }.not_to change(Player, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(doc.at_css("form[action='#{game_players_path(other.code)}']")).to be_present
    end

    context "when rate limited" do
      include_context "rate limits"

      it "counts continues with joins in one limit" do
        reset!
        10.times { join_as("x", "#zzz") }
        10.times { post continue_game_players_path(game.code) }
        post continue_game_players_path(game.code)
        expect(response).to have_http_status(:too_many_requests)
        expect(response.body).to include("Try again in a minute.")
      end

      it "shows only the rate limit's message over Continue in a full room" do
        (1...8).each { |i| create_player(game, name: "P#{i}") }
        second_browser
        21.times { post continue_game_players_path(game.code) }
        expect(response).to have_http_status(:too_many_requests)
        expect(continue_button).to be_present
        expect(doc.at_css("[role=alert]").text.squish).to eq("Too many join attempts. Try again in a minute.")
      end
    end
  end

  describe "claiming at login" do
    it "makes the guest Player this browser holds the User's" do
      join_as("Guest")
      log_in
      expect(game.players.sole.user_id).to eq(ada.id)
    end

    it "claims through the login link too" do
      join_as("Guest")
      request_code
      post emailed_link_path
      expect(game.players.sole.user_id).to eq(ada.id)
    end

    it "does not claim when the User already has a Player in that room" do
      create_player(game, name: "Mine", user_id: ada.id)
      join_as("Guest", presets[1])
      log_in
      expect(game.players.find_by!(name: "Guest").user_id).to be_nil
    end

    it "claims nothing for a browser with no player cookie" do
      create_player(game, name: "Other")
      log_in
      expect(game.players.sole.user_id).to be_nil
    end
  end

  describe "Player.claim_for" do
    it "never takes a bot, another User's Player or a missing one" do
      bob = User.create!(email_address: "bob@example.com")
      bot = game.players.create!(name: "Easy bot", color: presets[0], bot_level: :easy)
      owned = create_player(game, name: "Bob", user_id: bob.id)
      Player.claim_for(ada, bot.session_token)
      Player.claim_for(ada, owned.session_token)
      Player.claim_for(ada, nil)
      Player.claim_for(ada, "nope")
      expect(bot.reload.user_id).to be_nil
      expect(owned.reload.user_id).to eq(bob.id)
    end
  end

  it "shows the email on no game screen or broadcast" do
    log_in
    join_as("Ada L")
    get game_controller_path(game.code)
    expect(response.body).not_to include("ada@example.com")
    get game_path(game.code)
    expect(response.body).not_to include("ada@example.com")
  end
end
