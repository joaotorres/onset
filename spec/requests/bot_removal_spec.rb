require "rails_helper"

# SPEC.md, AI opponent > Removing a bot; §5 Routes (`DELETE /games/:code/bots/:id`); §7 Streams.
RSpec.describe "Removing a bot" do
  include Turbo::Broadcastable::TestHelper
  include ApplicationHelper
  include ActiveSupport::Testing::TimeHelpers

  describe "DELETE /games/:code/bots/:id" do
    context "as the host" do
      let!(:game) { host_room }
      let!(:alice) { create_player(game, name: "Alice") }
      let!(:bot) { game.add_bot!("easy") }

      it "deletes the bot of a waiting room and answers 204" do
        expect { delete game_bot_path(game.code, bot) }.to change { game.players.count }.from(2).to(1)
        expect(response).to have_http_status(:no_content)
        expect(Player.exists?(bot.id)).to be(false)
      end

      it "ignores the removal while playing or ended, still 204" do
        game.start!
        delete game_bot_path(game.code, bot)
        expect(response).to have_http_status(:no_content)
        expect(Player.exists?(bot.id)).to be(true)

        game.update!(status: :ended)
        delete game_bot_path(game.code, bot)
        expect(response).to have_http_status(:no_content)
        expect(Player.exists?(bot.id)).to be(true)
      end

      it "ignores a person, still 204" do
        delete game_bot_path(game.code, alice)
        expect(response).to have_http_status(:no_content)
        expect(Player.exists?(alice.id)).to be(true)
      end

      it "ignores another room's player, still 204" do
        other_bot = Game.create!.add_bot!("hard")
        delete game_bot_path(game.code, other_bot)
        expect(response).to have_http_status(:no_content)
        expect(Player.exists?(other_bot.id)).to be(true)
      end

      it "ignores an id already gone, still 204" do
        2.times do
          delete game_bot_path(game.code, bot)
          expect(response).to have_http_status(:no_content)
        end
        expect(game.players.count).to eq(1)
      end

      it "keeps the bot when the last ready vote has already started the room" do
        post game_players_path(game.code), params: {player: {name: "Bea", color: presets.last}}
        bea = game.players.find_by!(name: "Bea")
        game.vote_start!(alice)
        game.vote_start!(bea)
        expect(game.reload).to be_playing
        delete game_bot_path(game.code, bot)
        expect(response).to have_http_status(:no_content)
        expect(Player.exists?(bot.id)).to be(true)
      end

      it "writes the game's updated_at, so the removal's version is newer than the newest player's" do
        newest = game.add_bot!("hard")
        shown = stream_version(game.reload, *game.players)
        travel 2.seconds do
          delete game_bot_path(game.code, newest)
        end
        game.reload
        expect(stream_version(game, *game.players)).to be > shown
      end

      it "sends the lobby update to every person and the room, with a version newer than before" do
        shown = stream_version(game.reload, *game.players)
        person = nil
        room = capture_turbo_stream_broadcasts("game:#{game.code}") do
          person = capture_turbo_stream_broadcasts("player:#{alice.id}") { delete game_bot_path(game.code, bot) }
        end
        expect(person.map { |s| s["target"] }).to include("controller_status")
        expect(room.map { |s| s["target"] }).to include("board", "start_button", "room_tile")
        versions = room.select { |s| %w[board room_tile].include?(s["target"]) }.map { |s| s.at_css("[data-version]")["data-version"].to_i }
        expect(versions).to all(be > shown)
      end
    end

    it "answers 403 and removes nothing without the host cookie" do
      game = Game.create!
      bot = game.add_bot!("easy")
      delete game_bot_path(game.code, bot)
      expect(response).to have_http_status(:forbidden)
      expect(Player.exists?(bot.id)).to be(true)
    end

    it "answers 403 and removes nothing with another room's host cookie" do
      game = Game.create!
      bot = game.add_bot!("easy")
      host_room
      delete game_bot_path(game.code, bot)
      expect(response).to have_http_status(:forbidden)
      expect(Player.exists?(bot.id)).to be(true)
    end
  end

  describe "the next add after a removal" do
    let(:game) { Game.create! }

    it "takes the lowest free name and the first free color" do
      first = game.add_bot!("easy")
      game.add_bot!("easy")
      expect(game.remove_bot!(first.id)).to eq(first)
      again = game.add_bot!("easy")
      expect(again).to have_attributes(name: "Easy bot", color: presets.first)
    end

    it "enables a full room's add again" do
      bots = Array.new(8) { game.add_bot!("easy") }
      expect(game).to be_full
      game.remove_bot!(bots.last.id)
      expect(game.reload).not_to be_full
      expect(game.add_bot!("hard")).to be_present
    end

    it "never starts the room, and leaves the one voter at 1 of 2 ready" do
      alice = create_player(game, name: "Alice")
      bea = create_player(game, name: "Bea")
      bot = game.add_bot!("easy")
      game.vote_start!(alice)
      game.remove_bot!(bot.id)
      expect(game.reload).to be_waiting
      expect(game.ready_count).to eq(1)
      expect(game.players.count).to eq(2)
      expect(bea.reload).to be_present
    end
  end

  describe "the controls" do
    let(:game) { host_room }
    let!(:alice) { sign_in_player(name: "Alice", color: presets.last) }
    let!(:bot) { game.add_bot!("medium") }

    def pill(name) = big_screen.css("#board li").find { |li| li.text.include?(name) }

    def row(name)
      get game_controller_path(game.code)
      doc.css("#controller_status [data-roster] li").find { |li| li.text.include?(name) }
    end

    it "puts a named, stable remove control last on a bot's pill and none on a person's" do
      button = pill("Medium bot").css("form[action='#{game_bot_path(game.code, bot)}'] button").last
      expect(button["id"]).to eq("remove_bot_#{bot.id}")
      expect(button["aria-label"]).to eq("Remove Medium bot")
      expect(pill("Medium bot").css("button").size).to eq(2)
      expect(pill("Medium bot").elements.last.at_css("button")["id"]).to eq(button["id"])
      expect(pill("Alice").at_css("button, form")).to be_nil
      expect(pill("Medium bot").css("input[name=_method]").last["value"]).to eq("delete")
    end

    it "sends bot_removed with the level on the tap" do
      button = pill("Medium bot").at_css("#remove_bot_#{bot.id}")
      expect(button["data-action"]).to eq("click->remove-bot#track")
      expect(button["data-remove-bot-level-param"]).to eq("medium")
    end

    it "shows the control on a bot's row of the host's own screen only" do
      button = row("Medium bot").at_css("#remove_bot_#{bot.id}")
      expect(button.name).to eq("button")
      expect(button["aria-label"]).to eq("Remove Medium bot")
      expect(row("Alice").at_css("button")).to be_nil
    end

    it "shows none on a player screen that is not the host's" do
      cookies.delete("player_token")
      cookies.delete("host_game")
      post game_players_path(game.code), params: {player: {name: "Bea", color: presets[2]}}
      expect(row("Medium bot").at_css("button")).to be_nil
    end

    it "shows none once play starts" do
      game.start!
      expect(big_screen.at_css("[id^=remove_bot_]")).to be_nil
      get game_controller_path(game.code)
      expect(doc.at_css("[id^=remove_bot_]")).to be_nil
    end
  end
end
