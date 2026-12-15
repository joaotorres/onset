require "rails_helper"

RSpec.describe "Players" do
  include_context "players"

  describe "POST /games/:code/players" do
    let(:valid_params) { {player: {name: "Alice", color: "#E74C3C"}} }

    context "when rate limited" do
      include_context "rate limits"

      it "returns 429 after 20 requests a minute" do
        20.times { post game_players_path(game.code), params: {player: {name: "x", color: "#zzz"}} }
        expect(response).not_to have_http_status(:too_many_requests)

        expect { post game_players_path(game.code), params: valid_params }.not_to change(Player, :count)
        expect(response).to have_http_status(:too_many_requests)
        expect(response.body).to include("Try again in a minute.")
        expect(checked_colors).to eq([presets[0]])
      end
    end

    # SPEC.md, §8 Join page: joining from the host browser records host_player_id.
    it "makes a player joining from the host browser the host player" do
      created = host_room
      post game_players_path(created.code), params: valid_params
      expect(created.reload.host_player_id).to eq(created.players.sole.id)
    end

    it "points host_player_id at the newer player on a later join from the host browser" do
      created = host_room
      post game_players_path(created.code), params: valid_params
      post game_players_path(created.code), params: {player: {name: "Bob", color: presets[1]}}
      expect(created.reload.host_player_id).to eq(created.players.find_by!(name: "Bob").id)
    end

    it "leaves host_player_id alone for a player joining from another browser" do
      created = host_room
      post game_players_path(created.code), params: valid_params
      host_id = created.reload.host_player_id

      open_session do |other|
        other.post game_players_path(created.code), params: {player: {name: "Bob", color: presets[1]}}
      end
      expect(created.players.count).to eq(2)
      expect(created.reload.host_player_id).to eq(host_id)
    end

    it "sets no host player for a join from a browser with no host cookie" do
      post game_players_path(game.code), params: valid_params
      expect(game.reload.host_player_id).to be_nil
    end

    it "creates a player and redirects to the controller view" do
      expect { post game_players_path(game.code), params: valid_params }
        .to change(Player, :count).by(1)
      expect(response).to redirect_to(game_controller_path(game.code))
    end

    # SPEC Accounts > Deleting an account: a join racing the deletion joins as a guest.
    it "joins as a guest when the User is deleted after current_user loads and before the insert" do
      log_in
      user = User.find_by!(email_address: "ada@example.com")
      allow_any_instance_of(PlayersController).to receive(:save_player).and_wrap_original do |original, *args|
        Session.where(user_id: user.id).delete_all
        User.where(id: user.id).delete_all
        original.call(*args)
      end
      expect { post game_players_path(game.code), params: valid_params }.to change(Player, :count).by(1)
      expect(game.players.sole.user_id).to be_nil
      expect(response).to redirect_to(game_controller_path(game.code))
    end

    it "sets the player token cookie" do
      post game_players_path(game.code), params: valid_params
      expect(cookies[:player_token]).to be_present
    end

    it "re-renders the form on invalid params" do
      post game_players_path(game.code), params: {player: {name: "", color: "#E74C3C"}}
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "keeps the posted free color on a name error" do
      post game_players_path(game.code), params: {player: {name: "", color: presets[3]}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(checked_colors).to eq([presets[3]])
    end

    it "joins with the preselected color and a name" do
      get join_game_players_path(game.code)
      preselected = checked_colors.first
      post game_players_path(game.code), params: {player: {name: "Zed", color: preselected}}
      expect(response).to redirect_to(game_controller_path(game.code))
      expect(game.players.last.color).to eq(presets[0])
    end

    it "selects the next free color after a clash, wrapping past the last" do
      game.players.create!(name: "a", color: presets[0])
      game.players.create!(name: "h", color: presets[7])
      post game_players_path(game.code), params: {player: {name: "Bob", color: presets[7]}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(checked_colors).to eq([presets[1]])
      expect(radio_for(presets[7])["checked"]).to be_nil
    end

    it "selects the next free color after a clash in the middle of the order" do
      game.players.create!(name: "a", color: presets[1])
      game.players.create!(name: "b", color: presets[2])
      post game_players_path(game.code), params: {player: {name: "Bob", color: presets[1]}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(checked_colors).to eq([presets[3]])
    end

    it "redirects with an alert when the game has already started" do
      game.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: [])
      post game_players_path(game.code), params: valid_params
      expect(response).to redirect_to(join_game_players_path(game.code))
    end

    it "refuses a color that is not a preset" do
      expect { post game_players_path(game.code), params: {player: {name: "Bob", color: "#FE6100"}} }
        .not_to change(Player, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("is not included in the list")
      expect(checked_colors).to eq([presets[0]])
    end

    it "refuses a ninth join whatever color it posts" do
      presets.each_with_index { |hex, i| game.players.create!(name: "p#{i}", color: hex) }
      [presets[0], "#FE6100"].each do |color|
        expect { post game_players_path(game.code), params: {player: {name: "Nine", color: color}} }
          .not_to change(Player, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("This room is full")
      end
    end

    it "answers a join that loses the race at the index with the color error" do
      game.players.create!(name: "a", color: presets[0])
      allow_any_instance_of(Player).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)
      post game_players_path(game.code), params: {player: {name: "Bob", color: presets[0]}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("has already been taken in this game")
      expect(checked_colors).to eq([presets[1]])
    end

    it "answers a join that loses the race on the name with the name error and keeps a free color" do
      game.players.create!(name: "Alex", color: presets[0])
      allow_any_instance_of(Player).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)
      expect { post game_players_path(game.code), params: {player: {name: "alex", color: presets[1]}} }
        .not_to change(Player, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("has already been taken in this game")
      expect(checked_colors).to eq([presets[1]])
    end

    it "shows both errors when the race is lost on name and color" do
      game.players.create!(name: "Alex", color: presets[0])
      allow_any_instance_of(Player).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)
      post game_players_path(game.code), params: {player: {name: "alex", color: presets[0]}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body.scan("has already been taken in this game").size).to eq(2)
      expect(checked_colors).to eq([presets[1]])
    end

    context "when the winner commits during the request" do
      def swatch_initial(hex) = radio_for(hex).ancestors("label").first.at_css("span").text

      def fill_room_but(hex)
        presets.reject { |c| c == hex }.each_with_index { |c, i| game.players.create!(name: "p#{i}", color: c) }
      end

      def win_then_raise(name:, color:)
        allow_any_instance_of(Player).to receive(:save) do
          game.players.create!(name: name, color: color)
          raise ActiveRecord::RecordNotUnique
        end
      end

      def win_then_save(name:, color:)
        allow_any_instance_of(Player).to receive(:save).and_wrap_original do |original, *args|
          game.players.create!(name: name, color: color)
          original.call(*args)
        end
      end

      it "selects the next free color when the race at the color index is lost" do
        game.players.create!(name: "a", color: presets[3])
        win_then_raise(name: "Wanda", color: presets[2])
        expect { post game_players_path(game.code), params: {player: {name: "Bob", color: presets[2]}} }
          .to change(Player, :count).by(1)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("has already been taken in this game")
        expect(game.players.where(name: "Bob")).to be_empty
        expect(checked_colors).to eq([presets[4]])
        expect(radio_for(presets[2])["disabled"]).to be_present
        expect(radio_for(presets[2])["checked"]).to be_nil
        expect(swatch_initial(presets[2])).to eq("W")
      end

      it "says the room is full when the lost race was for the last color" do
        fill_room_but(presets[5])
        win_then_raise(name: "Wanda", color: presets[5])
        post game_players_path(game.code), params: {player: {name: "Bob", color: presets[5]}}
        expect(response).to have_http_status(:unprocessable_content)
        expect(Nokogiri::HTML(response.body).at_css("[role=alert]").text).to include("This room is full")
        expect(checked_colors).to be_empty
        expect(Nokogiri::HTML(response.body).at_css("form[action$='/players'] button[type=submit]")["disabled"]).to be_present
      end

      it "keeps a free color and draws the winner's taken when the race on the name is lost" do
        win_then_raise(name: "Alex", color: presets[0])
        post game_players_path(game.code), params: {player: {name: "alex", color: presets[1]}}
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Name has already been taken in this game")
        expect(checked_colors).to eq([presets[1]])
        expect(radio_for(presets[0])["disabled"]).to be_present
        expect(swatch_initial(presets[0])).to eq("A")
      end

      it "answers as a taken color when the validations see the winner" do
        win_then_save(name: "Wanda", color: presets[6])
        expect { post game_players_path(game.code), params: {player: {name: "Bob", color: presets[6]}} }
          .to change(Player, :count).by(1)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("has already been taken in this game")
        expect(checked_colors).to eq([presets[7]])
        expect(radio_for(presets[6])["disabled"]).to be_present
        expect(radio_for(presets[6])["checked"]).to be_nil
        expect(swatch_initial(presets[6])).to eq("W")
      end

      it "says the room is full when the validations see the winner on the last color" do
        fill_room_but(presets[0])
        win_then_save(name: "Wanda", color: presets[0])
        post game_players_path(game.code), params: {player: {name: "Bob", color: presets[0]}}
        expect(response).to have_http_status(:unprocessable_content)
        expect(Nokogiri::HTML(response.body).at_css("[role=alert]").text).to include("This room is full")
        expect(checked_colors).to be_empty
        expect(Nokogiri::HTML(response.body).at_css("form[action$='/players'] button[type=submit]")["disabled"]).to be_present
      end
    end

    it "answers a plain taken name with the name error" do
      game.players.create!(name: "Alex", color: presets[0])
      post game_players_path(game.code), params: {player: {name: "ALEX", color: presets[1]}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("has already been taken in this game")
    end

    it "rejects a duplicate color in the same game" do
      Player.create!(name: "Alice", color: "#E74C3C", game: game)
      post game_players_path(game.code), params: {player: {name: "Bob", color: "#E74C3C"}}
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("has already been taken in this game")
      expect(checked_colors).to eq([presets[1]])
      expect(radio_for("#E74C3C")["checked"]).to be_nil
    end
  end
end
