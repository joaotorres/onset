require "rails_helper"

# SPEC §10 Visual system, Animations keep their clock (ticket 191): one-shot animations in a
# broadcast region start from the server's stamp, so a redraw does not restart them.
RSpec.describe "Animations keep their clock", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }

  before { game.start! }

  def delay_of(node) = node["style"].to_s[/animation-delay: -?[\d.]+s/]

  def claim!(player, result, ago:)
    game.claims.create!(player: player, result: result, card_ids: game.board.first(3), penalized: false,
      started_at: (ago + 1).seconds.ago, resolved_at: ago.seconds.ago)
  end

  describe "a found Set" do
    [0.2, 1.0, 2.5].each do |ago|
      it "starts both panels #{ago} seconds in" do
        freeze_time do
          game.update!(flash_claim_id: claim!(bob, :correct, ago: ago).id)
          expected = format("animation-delay: -%.3fs", ago)
          expect(delay_of(status.at_css("[data-found-panel]"))).to eq(expected)
          expect(delay_of(big_screen.at_css("[data-band-panel='result']"))).to eq(expected)
        end
      end
    end

    it "gives a wrong claim's band panel no delay" do
      game.update!(flash_claim_id: claim!(bob, :wrong, ago: 1).id)
      expect(delay_of(big_screen.at_css("[data-band-panel='result']"))).to be_nil
    end
  end

  describe "the locked-out panel" do
    it "starts from the lockout claim's resolution, past the shake" do
      freeze_time do
        claim!(alice, :wrong, ago: 1)
        alice.update!(locked_until: 5.seconds.from_now)
        panel = status.at_css("[data-status-slot] > .animate-shake")
        expect(panel["style"]).to include("animation-delay: -1.000s")
      end
    end
  end

  describe "just-dealt cards" do
    before { game.update!(last_dealt: game.board.first(3)) }

    it "start from last_dealt_at on both boards" do
      freeze_time do
        game.update!(last_dealt_at: 1.25.seconds.ago)
        arrived = status.css("[data-board] .animate-arrive")
        big = big_screen.css("#board .animate-arrive")
        expect(arrived.size).to eq(3)
        expect(big.size).to eq(3)
        (arrived.to_a + big.to_a).each { |card| expect(card["style"]).to include("animation-delay: -1.250s") }
      end
    end

    it "keep the class and carry no delay without last_dealt_at" do
      cards = status.css("[data-board] .animate-arrive") + big_screen.css("#board .animate-arrive")
      expect(cards.size).to eq(6)
      cards.each { |card| expect(card["style"]).to be_nil }
    end

    it "leave cards that were not just dealt without a delay" do
      game.update!(last_dealt_at: 1.second.ago)
      others = status.css("[data-board] [data-card-id]").reject { |c| c["class"].include?("animate-arrive") }
      expect(others).not_to be_empty
      others.each { |card| expect(card["style"]).to be_nil }
    end
  end
end
