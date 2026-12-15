require "rails_helper"

# SPEC, Accounts, Joining straight in; §5 Routes (the join page's GET); §17 Custom events (player_joined, auto).
RSpec.describe "Joining straight in", type: :request do
  include_context "players"

  let!(:ada) { User.create!(email_address: "ada@example.com", last_player_name: "Ada", preferred_colors: [presets[2], presets[0]]) }
  let(:player_screen) { game_controller_path(game.code) }
  let(:shared_props) { {"mode" => "standard", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false} }

  def take(*hexes) = hexes.each_with_index { |hex, i| game.players.create!(name: "Other #{hex}#{i}", color: hex) }

  def name_field = doc.at_css("input[name='player[name]']")

  # The landing after the login takes logged_in out of the flash, as a browser's next page does.
  before do
    log_in("ada@example.com")
    follow_redirect!
  end

  it "joins with the account's name and first preferred color and opens the player screen" do
    expect { join_page }.to change(Player, :count).by(1)
    expect(response).to redirect_to(player_screen)

    player = game.players.sole
    expect(player).to have_attributes(name: "Ada", color: presets[2], user_id: ada.id)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(doc.at_css("#controller_status")).to be_present
    expect(tracked_events).to eq([["player_joined", {"player_count" => 1, "is_creator" => false, "auto" => true, **shared_props}]])
  end

  it "gives the browser the new Player's token" do
    join_page
    # only the Player's own browser may ready up
    post ready_game_path(game.code)
    expect(response).to have_http_status(:no_content)
  end

  it "takes the second preferred color when the first is taken" do
    take(presets[2])
    join_page
    expect(response).to redirect_to(player_screen)
    expect(game.players.find_by!(user_id: ada.id).color).to eq(presets[0])
  end

  it "makes the creator the host player and sends game_created with player_joined from the player screen" do
    post games_path
    created = Game.last
    expect(response).to redirect_to(join_game_players_path(created.code))
    follow_redirect!
    expect(response).to redirect_to(game_controller_path(created.code))
    expect(created.reload.host_player_id).to eq(created.players.sole.id)
    expect(created.players.sole.user_id).to eq(ada.id)

    follow_redirect!
    expect(tracked_events.map(&:first)).to eq(%w[game_created player_joined])
    expect(tracked_events.last.last).to include("auto" => true, "is_creator" => true, "player_count" => 1)
  end

  it "sends player_joined with auto false from a form join" do
    ada.update!(preferred_colors: [])
    post game_players_path(game.code), params: {player: {name: "Ada", color: presets[1]}}
    follow_redirect!
    expect(tracked_events).to eq([["player_joined", {"player_count" => 1, "is_creator" => false, "auto" => false, **shared_props}]])
  end

  describe "who gets the form instead" do
    it "is a User with a name and no preferred colors" do
      ada.update!(preferred_colors: [])
      expect { join_page }.not_to change(Player, :count)
      expect(response).to have_http_status(:ok)
      expect(name_field["value"]).to eq("Ada")
    end

    it "is a User with preferred colors and no name" do
      ada.update_columns(last_player_name: nil)
      expect { join_page }.not_to change(Player, :count)
      expect(response).to have_http_status(:ok)
      expect(checked_colors).to eq([presets[2]])
    end

    it "is a User already in the room, who gets Continue" do
      game.players.create!(name: "Ada", color: presets[5], user_id: ada.id)
      expect { join_page }.not_to change(Player, :count)
      expect(response).to have_http_status(:ok)
      expect(doc.css("button").map { |b| b.text.strip }).to include("Continue as Ada")
    end

    %w[Sec-Purpose X-Sec-Purpose].each do |header|
      it "is a prefetch sent with #{header}" do
        expect { get join_game_players_path(game.code), headers: {header => "prefetch"} }.not_to change(Player, :count)
        expect(response).to have_http_status(:ok)
        expect(name_field["value"]).to eq("Ada")
      end
    end

    it "is a prefetch whose header says more than prefetch" do
      expect { get join_game_players_path(game.code), headers: {"Sec-Purpose" => "prefetch;prerender"} }.not_to change(Player, :count)
    end

    it "is a guest" do
      reset!
      expect { join_page }.not_to change(Player, :count)
      expect(response).to have_http_status(:ok)
      expect(name_field["value"]).to be_blank
    end
  end

  describe "a refused straight-in join" do
    it "shows the name error under Your name for a name already in the room" do
      game.players.create!(name: "ada", color: presets[5])
      expect { join_page }.not_to change(Player, :count)
      expect(response).not_to be_redirect
      expect(name_field["value"]).to eq("Ada")
      expect(doc.at_css("#player_name_error").text).to include("taken")
    end

    it "shows This room is full with Join disabled" do
      take(*presets)
      expect { join_page }.not_to change(Player, :count)
      expect(response).not_to be_redirect
      expect(doc.at_css("[role=alert]").text).to eq("This room is full")
      expect(doc.at_css("form[action$='/players'] button[type=submit]")["disabled"]).to be_present
    end

    it "shows that the game has already started, in the red box" do
      take(presets[5], presets[6])
      game.start!
      expect { join_page }.not_to change(Player, :count)
      expect(response).not_to be_redirect
      expect(doc.at_css("[role=alert]").text).to eq("This game has already started.")
    end

    it "shows the page with no error and the first free preset selected when no preferred color is free" do
      take(presets[2], presets[0])
      expect { join_page }.not_to change(Player, :count)
      expect(response).to have_http_status(:ok)
      expect(doc.at_css("[role=alert]")).to be_nil
      expect(doc.at_css("#player_name_error")).to be_nil
      expect(checked_colors).to eq([presets[1]])
      expect(name_field["value"]).to eq("Ada")
    end
  end

  describe "the join rate limit" do
    include_context "rate limits"

    it "counts straight-in GETs with form joins and Continue, and shows the wait" do
      18.times { post game_players_path(game.code), params: {player: {name: "", color: "#zzz"}} }
      # the 19th and 20th: a Continue and a straight-in GET that is refused
      post continue_game_players_path(game.code)
      game.players.create!(name: "Ada", color: presets[5])
      join_page
      expect(response).not_to have_http_status(:too_many_requests)
      game.players.destroy_all

      expect { join_page }.not_to change(Player, :count)
      expect(response).to have_http_status(:too_many_requests)
      expect(doc.at_css("[role=alert]").text).to eq("Too many join attempts. Try again in a minute.")
    end

    it "does not count a GET that shows the form without attempting a join" do
      ada.update!(preferred_colors: [])
      25.times { join_page }
      expect(response).to have_http_status(:ok)
      25.times { get join_game_players_path(game.code), headers: {"Sec-Purpose" => "prefetch"} }
      ada.update!(preferred_colors: [presets[2]])

      expect { join_page }.to change(Player, :count).by(1)
      expect(response).to redirect_to(player_screen)
    end
  end
end
