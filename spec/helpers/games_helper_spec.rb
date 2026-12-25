require "rails_helper"

RSpec.describe GamesHelper, type: :helper do
  describe "#join_qr_svg" do
    let(:game) { Game.create! }

    before { allow(RQRCode::QRCode).to receive(:new).and_call_original }

    # Drawing the code takes about 15 ms, and every waiting player's update shows it twice.
    it "draws a room's code once, however often it is shown" do
      first = helper.join_qr_svg(game, "size-44")

      expect(helper.join_qr_svg(Game.find(game.id), "size-44")).to eq(first).and be_html_safe
      expect(RQRCode::QRCode).to have_received(:new).once
    end

    it "keeps each place's own size and attributes" do
      small = helper.join_qr_svg(game, "size-44", "aria-hidden": "true")
      full = helper.join_qr_svg(game, "size-full")

      expect(small).to include("size-44", "aria-hidden")
      expect(full).to include("size-full")
      expect(full).not_to include("aria-hidden")
    end

    it "draws another code for another room, and for the same room at another address" do
      here = helper.join_qr_svg(game, "size-44")
      other_room = helper.join_qr_svg(Game.create!, "size-44")
      allow(helper).to receive(:join_game_players_url).and_return("http://elsewhere.test/games/#{game.code}/players/join")

      expect([here, other_room, helper.join_qr_svg(game, "size-44")].uniq.size).to eq(3)
    end
  end
end
