require "rails_helper"

RSpec.describe "Games" do
  describe "GET /games/:code/controller while waiting" do
    let(:game) { Game.create! }

    let(:join_url) { "http://www.example.com/games/#{game.code}/players/join" }

    context "with two players" do
      let!(:alice) { sign_in_player }
      let!(:bob) { create_player(game, name: "Bob") }

      it "shows the room code and the host line" do
        invite = status.at_css("[data-controller='invite']")
        expect(invite.text).to include(game.code)
        expect(invite.text.squish).to include("or open www.example.com and enter the code")
      end

      it "gives the invite controller the absolute join URL and the code" do
        invite = status.at_css("[data-controller='invite']")
        expect(invite["data-invite-url-value"]).to eq(join_url)
        expect(invite["data-invite-code-value"]).to eq(game.code)
        link = invite.at_css("[data-invite-target='link']")
        expect(link["data-action"]).to include("click->invite#share")
        expect(link.text).to include("Copy link")
      end

      it "puts the join QR inside a dialog in #controller_status" do
        dialog = status.at_css("dialog[data-invite-target='sheet']")
        expect(dialog.at_css("svg")).to be_present
        expect(dialog.text).to include(game.code)
        expect(dialog.at_css("[data-action*='click->invite#close']").text).to include("Done")
        expect(status.at_css("[data-action*='click->invite#open']").text).to include("Show QR")
      end

      # SPEC §8 Player screen, state 1 Waiting, The QR on screen; DESIGN v23: the tile and Show QR are both in the
      # markup, a media query showing one or the other, and the sheet stays.
      it "holds the on-screen QR tile beside Show QR and the sheet" do
        invite = status.at_css("[data-controller='invite']")
        tile = invite.at_css("[data-qr-on-screen]")
        expect(tile["role"]).to eq("img")
        expect(tile["aria-label"]).to eq("QR code to join room #{game.code}")
        expect(tile.at_css("svg")).to be_present
        expect(tile.at_css("svg")["aria-hidden"]).to eq("true")
        expect(invite.at_css("#show_qr_button")).to be_present
        expect(invite.at_css("dialog[data-invite-target='sheet'] svg")).to be_present
      end

      # SPEC §10 Visual system, QR codes and Marks (ticket 229).
      it "names the QR sheet's QR as one image and hides its drawing" do
        tile = status.at_css("dialog[data-invite-target='sheet'] [data-qr-tile]")
        expect(tile["role"]).to eq("img")
        expect(tile["aria-label"]).to eq("QR code to join room #{game.code}")
        expect(tile.at_css("svg")["aria-hidden"]).to eq("true")
      end

      it "names the roster's ready check ready" do
        post ready_game_path(game.code)
        check = status.css("[data-roster] li span").find { |s| s.text.strip == "✓" }
        expect(check["role"]).to eq("img")
        expect(check["aria-label"]).to eq("ready")
      end

      it "links to the big screen in a new tab" do
        link = status.css("a").find { |a| a.text.include?("Show on a big screen") }
        expect(link["href"]).to eq(game_path(game.code))
        expect(link["target"]).to eq("_blank")
      end

      it "shows the invite to a player who is not the creating browser" do
        cookies.delete(:host_game)
        expect(status.at_css("[data-controller='invite']")).to be_present
      end

      it "shows I'm ready on green-700 and the roster one numbered row per player" do
        s = status
        button = s.at_css("form[action='#{ready_game_path(game.code)}'] button")
        expect(button.text).to include("I'm ready")
        expect(button[:class]).to include("bg-green-700")
        roster = s.at_css("[data-roster]")
        expect(roster[:class]).not_to include("grid-cols-2")
        expect(roster[:class]).to include("flex-col", "overflow-y-auto", "min-h-0")
        expect(s.css("[data-roster] li").size).to eq(2)
      end

      # SPEC §8 Player screen, state 1 Waiting, the roster; DESIGN v23: join order 1 to n, bots included.
      def rows = status.css("[data-roster] li").map { |li| [li.at_css("[data-roster-number]")&.text&.strip, li.text] }

      it "numbers the rows 1 to n in join order, bots included" do
        game.add_bot!("easy")
        create_player(game, name: "Cleo")
        numbered = rows
        expect(numbered.map(&:first)).to eq(%w[1 2 3 4])
        expect(numbered.map(&:last)).to match([/Alice/, /Bob/, /Easy bot/, /Cleo/])
      end

      it "sets each number in a fixed right-aligned tabular column in secondary text" do
        number = status.at_css("[data-roster] li [data-roster-number]")
        expect(number[:class]).to include("w-4", "text-right", "tabular-nums", "font-medium", "text-gray-400", "light:text-gray-600", "lg:w-[18px]", "lg:text-base")
      end

      it "renumbers the rest when a bot is removed" do
        bot = game.add_bot!("easy")
        create_player(game, name: "Cleo")
        game.remove_bot!(bot.id)
        numbered = rows
        expect(numbered.map(&:first)).to eq(%w[1 2 3])
        expect(numbered.last.last).to include("Cleo")
      end

      it "shows the voted line outlined on a green-700 tint" do
        post ready_game_path(game.code)
        line = status.css("p").find { |p| p.text.include?("Ready ✓ · waiting for 1 more") }
        expect(line[:class]).to include("border-green-700", "bg-green-700/12", "text-green-300")
      end

      it "drops the invite once playing" do
        game.start!
        expect(status.at_css("[data-controller='invite']")).to be_nil
        expect(status.at_css("dialog[data-invite-target='sheet']")).to be_nil
      end

      it "drops the invite once ended" do
        game.update!(status: :ended, board: [], deck: [], discard: [])
        expect(status.at_css("[data-controller='invite']")).to be_nil
      end
    end

    context "alone in the room" do
      let!(:alice) { sign_in_player }

      it "shows the waiting line and no I'm ready button" do
        s = status
        expect(s.text).to include("Waiting for more players to join…")
        expect(s.at_css("form[action='#{ready_game_path(game.code)}']")).to be_nil
        expect(s.at_css("[data-controller='invite']")).to be_present
      end
    end
  end
end
