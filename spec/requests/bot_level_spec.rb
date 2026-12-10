require "rails_helper"

# SPEC.md, AI opponent > Changing a bot's level; §5 Routes (`PATCH /games/:code/bots/:id`); §7 Streams.
RSpec.describe "Changing a bot's level" do
  include Turbo::Broadcastable::TestHelper
  include ApplicationHelper
  include ActiveSupport::Testing::TimeHelpers

  describe "PATCH /games/:code/bots/:id" do
    context "as the host" do
      let!(:game) { host_room }
      let!(:alice) { create_player(game, name: "Alice") }
      let!(:bot) { game.add_bot!("easy") }
      let!(:last) { game.add_bot!("medium") }

      def change(target = bot, level = "hard") = patch(game_bot_path(game.code, target), params: {level: level})

      it "changes the bot's level and name in place, answering 204" do
        change
        expect(response).to have_http_status(:no_content)
        expect(bot.reload).to have_attributes(name: "Hard bot", bot_level: "hard", color: bot.color)
        expect(game.reload.ready?(bot)).to be(true)
        expect(game.players.map(&:id)).to eq([alice.id, bot.id, last.id])
      end

      it "takes Hard bot 2 when a Hard bot is in the room" do
        game.add_bot!("hard")
        change
        expect(bot.reload.name).to eq("Hard bot 2")
      end

      it "ignores the bot's own level, still 204" do
        change(bot, "easy")
        expect(response).to have_http_status(:no_content)
        expect(bot.reload).to have_attributes(name: "Easy bot", bot_level: "easy")
      end

      it "ignores a level that is not one of the three, still 204" do
        ["expert", "", nil].each do |level|
          change(bot, level)
          expect(response).to have_http_status(:no_content)
        end
        patch game_bot_path(game.code, bot)
        expect(response).to have_http_status(:no_content)
        expect(bot.reload.bot_level).to eq("easy")
      end

      it "ignores a person, still 204" do
        change(alice)
        expect(response).to have_http_status(:no_content)
        expect(alice.reload).to have_attributes(name: "Alice", bot_level: nil)
      end

      it "ignores another room's bot, still 204" do
        other = Game.create!.add_bot!("easy")
        change(other)
        expect(response).to have_http_status(:no_content)
        expect(other.reload.bot_level).to eq("easy")
      end

      it "ignores the change while playing or ended, still 204" do
        game.start!
        change
        expect(response).to have_http_status(:no_content)
        game.update!(status: :ended)
        change
        expect(response).to have_http_status(:no_content)
        expect(bot.reload.bot_level).to eq("easy")
      end

      it "sends the lobby update to every person and the room, with a version newer than before" do
        shown = stream_version(game.reload, *game.players)
        person = nil
        room = travel(2.seconds) do
          capture_turbo_stream_broadcasts("game:#{game.code}") do
            person = capture_turbo_stream_broadcasts("player:#{alice.id}") { change }
          end
        end
        expect(person.map { |s| s["target"] }).to include("controller_status")
        expect(room.map { |s| s["target"] }).to include("board", "room_tile", "scoreboard")
        versions = room.select { |s| %w[board room_tile].include?(s["target"]) }.map { |s| s.at_css("[data-version]")["data-version"].to_i }
        expect(versions).to all(be > shown)
        expect(room.find { |s| s["target"] == "board" }.text).to include("Hard bot")
      end

      it "broadcasts nothing when ignored" do
        room = capture_turbo_stream_broadcasts("game:#{game.code}") { change(bot, "easy") }
        expect(room).to be_empty
      end
    end

    it "answers 403 and changes nothing without the host cookie" do
      game = Game.create!
      bot = game.add_bot!("easy")
      patch game_bot_path(game.code, bot), params: {level: "hard"}
      expect(response).to have_http_status(:forbidden)
      expect(bot.reload.bot_level).to eq("easy")
    end

    it "answers 403 and changes nothing with another room's host cookie" do
      game = Game.create!
      bot = game.add_bot!("easy")
      host_room
      patch game_bot_path(game.code, bot), params: {level: "hard"}
      expect(response).to have_http_status(:forbidden)
      expect(bot.reload.bot_level).to eq("easy")
    end
  end

  describe "the controls" do
    let(:game) { host_room }
    let!(:alice) { sign_in_player(name: "Alice", color: presets.last) }
    let!(:easy) { game.add_bot!("easy") }
    let!(:medium) { game.add_bot!("medium") }
    let!(:hard) { game.add_bot!("hard") }

    def pill(name) = big_screen.css("#board li").find { |li| li.text.include?(name) }

    def row(name)
      get game_controller_path(game.code)
      doc.css("#controller_status [data-roster] li").find { |li| li.text.include?(name) }
    end

    it "puts the level control between the ✓ and the remove control on a bot's pill, none on a person's" do
      li = pill("Medium bot")
      button = li.at_css("#bot-level-#{medium.id}")
      expect(button.name).to eq("button")
      expect(button.text.strip).to eq("Medium")
      ids = li.css("button").map { |b| b["id"] }
      expect(ids).to eq(["bot-level-#{medium.id}", "remove_bot_#{medium.id}"])
      parts = li.text.squish
      expect(parts).to match(/Medium bot.*✓.*Medium/)
      expect(pill("Alice").at_css("button, form")).to be_nil
    end

    it "sends the next level by PATCH, named for the bot and the level a tap gives" do
      {easy => ["Easy", "medium", "Change Easy bot to Medium"],
       medium => ["Medium", "hard", "Change Medium bot to Hard"],
       hard => ["Hard", "easy", "Change Hard bot to Easy"]}.each do |bot, (word, next_level, label)|
        button = big_screen.at_css("#bot-level-#{bot.id}")
        form = button.ancestors("form").first
        expect(form["action"]).to eq(game_bot_path(game.code, bot))
        expect(form.at_css("input[name=_method]")["value"]).to eq("patch")
        expect(form.at_css("input[name=level]")["value"]).to eq(next_level)
        expect(button["aria-label"]).to eq(label)
        expect(button.text.strip).to eq(word)
      end
    end

    it "sends bot_level_changed with from and to on the tap" do
      button = big_screen.at_css("#bot-level-#{easy.id}")
      expect(button["data-action"]).to eq("click->level-control#track")
      expect(button["data-level-control-from-param"]).to eq("easy")
      expect(button["data-level-control-to-param"]).to eq("medium")
      expect(button.ancestors("form").first["data-controller"]).to eq("level-control")
    end

    it "shows the control on a bot's row of the host's own screen only" do
      ids = row("Hard bot").css("button").map { |b| b["id"] }
      expect(ids).to eq(["bot-level-#{hard.id}", "remove_bot_#{hard.id}"])
      expect(row("Hard bot").at_css("button")["aria-label"]).to eq("Change Hard bot to Easy")
      expect(row("Alice").at_css("button")).to be_nil
    end

    it "shows none on a player screen that is not the host's" do
      cookies.delete("player_token")
      cookies.delete("host_game")
      post game_players_path(game.code), params: {player: {name: "Bea", color: presets[4]}}
      expect(row("Medium bot").at_css("button")).to be_nil
    end

    it "shows none once play starts" do
      game.start!
      expect(big_screen.at_css("[id^=bot-level-]")).to be_nil
      get game_controller_path(game.code)
      expect(doc.at_css("[id^=bot-level-]")).to be_nil
    end
  end
end
