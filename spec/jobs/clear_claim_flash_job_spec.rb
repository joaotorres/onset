require "rails_helper"

# SPEC §6 (the diagram, Key invariants), §12 `ClearClaimFlashJob`: the end of a claim's result showing.
# For a correct claim it is the deal: the three cards leave, up to 12 are dealt, the room may end.
RSpec.describe ClearClaimFlashJob do
  let(:game) {
    Game.create!.tap { |g| g.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: []) }
  }
  let(:player) { create_player(game, name: "Alice") }

  # A correct claim resolved and showing.
  def found!
    claim = game.try_claim!(player)
    claim.submit!(set_ids(game))
    claim.reload
  end

  describe "a correct claim whose cards are on the board" do
    it "replaces the three cards with three new ones and clears the showing" do
      claim = found!
      described_class.perform_now(claim)
      game.reload
      expect(game.board).not_to include(*claim.card_ids)
      expect(game.board.size).to eq(12)
      expect(game.last_dealt).to eq([12, 13, 14])
      expect(game.discard).to eq(claim.card_ids)
      expect(game.deck).to eq((15..80).to_a)
      expect(game.flash_claim_id).to be_nil
      expect(game).to be_playing
    end

    it "enqueues the clearing of the arrival outline" do
      claim = found!
      expect { described_class.perform_now(claim) }.to have_enqueued_job(ClearLastDealtJob).with(game, [12, 13, 14])
    end

    it "clears this board's No Set refusal" do
      claim = found!
      game.update!(no_set_refuser_id: player.id, no_set_refused_at: Time.current)
      described_class.perform_now(claim)
      expect(game.reload.no_set_refuser_id).to be_nil
      expect(game.no_set_refused_at).to be_nil
    end

    it "deals nothing on a 15-card board, which leaves it at 12" do
      game.update!(board: (0..14).to_a, deck: (15..80).to_a)
      claim = found!
      described_class.perform_now(claim)
      game.reload
      expect(game.board.size).to eq(12)
      expect(game.last_dealt).to eq([])
      expect(game.deck.size).to eq(66)
      expect(game).to be_playing
    end

    it "deals nothing on an 18-card board, which leaves it at 15" do
      game.update!(board: (0..17).to_a, deck: (18..80).to_a)
      claim = found!
      described_class.perform_now(claim)
      expect(game.reload.board.size).to eq(15)
      expect(game.last_dealt).to eq([])
    end

    it "ends the room when the deal empties the deck, even if the new board holds a Set" do
      game.update!(deck: [12, 13, 14])
      claim = found!
      expect(game.reload).to be_playing
      described_class.perform_now(claim)
      game.reload
      expect(game.deck).to be_empty
      expect(game).to be_ended
      expect(player.reload.score).to eq(1)
    end

    it "ends the room when the last cards are only part of the replacements" do
      game.update!(deck: [12])
      claim = found!
      described_class.perform_now(claim)
      expect(game.reload).to be_ended
    end

    it "ends a room already playing with an empty deck" do
      game.update!(deck: [])
      claim = found!
      described_class.perform_now(claim)
      expect(game.reload).to be_ended
    end

    it "ends a First to 5 room at the deal after the finder's fifth Set" do
      game.update!(mode: :quick)
      player.update!(score: 4)
      claim = found!
      expect(game.reload).to be_playing
      expect(player.reload.score).to eq(5)
      described_class.perform_now(claim)
      expect(game.reload).to be_ended
    end

    it "keeps a First to 5 room playing below 5" do
      game.update!(mode: :quick)
      claim = found!
      described_class.perform_now(claim)
      expect(game.reload).to be_playing
    end

    it "does nothing when the claim is no longer the showing one" do
      claim = found!
      game.reload.update!(flash_claim_id: nil)
      board = game.board
      described_class.perform_now(claim)
      expect(game.reload.board).to eq(board)
    end
  end

  describe "a correct claim whose cards are no longer on the board (resolved before a deploy)" do
    it "deals nothing and only clears the showing" do
      claim = found!
      game.update!(board: game.board - claim.card_ids + [70, 71, 72])
      board = game.board.dup
      deck = game.deck.dup
      described_class.perform_now(claim)
      game.reload
      expect(game.board).to eq(board)
      expect(game.deck).to eq(deck)
      expect(game.flash_claim_id).to be_nil
    end
  end

  describe "a wrong claim" do
    it "only clears the showing" do
      claim = game.try_claim!(player)
      claim.submit!(non_set_ids(game))
      board = game.reload.board.dup
      described_class.perform_now(claim)
      game.reload
      expect(game.board).to eq(board)
      expect(game.flash_claim_id).to be_nil
    end
  end
end
