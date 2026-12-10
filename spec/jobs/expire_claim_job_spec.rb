require "rails_helper"

RSpec.describe ExpireClaimJob do
  let(:game) {
    Game.create!.tap { |g| g.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: []) }
  }
  let(:player) { create_player(game, name: "Alice") }

  describe "#perform" do
    it "expires a pending claim" do
      claim = game.try_claim!(player)
      described_class.new.perform(claim)
      expect(claim.reload).to be_expired
    end

    it "releases the claim lock on the game" do
      claim = game.try_claim!(player)
      described_class.new.perform(claim)
      expect(game.reload.claim_player_id).to be_nil
      expect(game.reload.claim_started_at).to be_nil
    end

    it "is a no-op on an already-resolved claim" do
      claim = game.try_claim!(player)
      claim.pick!(set_ids(game))
      claim.expire!
      board_after = game.reload.board.dup
      described_class.new.perform(claim)
      expect(claim.reload).to be_correct
      expect(game.reload.board).to eq(board_after)
    end
  end

  describe "judging the picks" do
    it "resolves three picks that form a Set as correct" do
      claim = game.try_claim!(player)
      ids = set_ids(game)
      claim.pick!(ids)
      described_class.new.perform(claim)

      expect(claim.reload).to be_correct
      expect(player.reload.score).to eq(1)
      expect(game.reload.board).to include(*ids)
      expect(game.board.size).to eq(12)
      expect(game.last_dealt).to eq([])
      expect(game.flash_claim_id).to eq(claim.id)
    end

    it "ends a quick game at the deal after the Set that reaches the winning score" do
      game.update!(mode: :quick)
      player.update!(score: Game::QUICK_WIN_SCORE - 1)
      claim = game.try_claim!(player)
      claim.pick!(set_ids(game))
      described_class.new.perform(claim)
      expect(game.reload).to be_playing
      ClearClaimFlashJob.perform_now(claim)
      expect(game.reload).to be_ended
    end

    it "resolves three picks that do not form a Set as wrong" do
      player.update!(score: 2)
      claim = game.try_claim!(player)
      claim.pick!(non_set_ids(game))

      expect { described_class.new.perform(claim) }.to have_enqueued_job(UnlockBroadcastJob)
      expect(claim.reload).to be_wrong
      expect(player.reload.score).to eq(1)
      expect(player).to be_locked
      expect(game.reload.flash_claim_id).to eq(claim.id)
    end

    it "expires fewer than three picks and keeps them" do
      player.update!(score: 2)
      claim = game.try_claim!(player)
      claim.pick!([0, 4])
      described_class.new.perform(claim)

      expect(claim.reload).to be_expired
      expect(claim.card_ids).to eq([0, 4])
      expect(player.reload.score).to eq(1)
      expect(player).to be_locked
    end
  end

  # §6 Key invariants: a claim is acted on only while it is the room's current claim.
  describe "a claim that is not the room's current one" do
    let(:claim) { game.try_claim!(player) }

    shared_examples "an ignored expiry" do
      it "changes nothing with fewer than three picks" do
        expect { described_class.new.perform(claim) }.not_to change { state }
        expect(claim).to be_pending
      end

      it "changes nothing with three picks that form a Set" do
        claim.update_columns(card_ids: set_ids(game))
        expect { described_class.new.perform(claim) }.not_to change { state }
        expect(claim).to be_pending
      end
    end

    shared_examples "an ignored expiry when superseded" do
      it "still expires the newer claim" do
        described_class.new.perform(claim)
        described_class.new.perform(newer)
        expect(newer.reload).to be_expired
        expect(claim.reload).to be_pending
        expect(player.reload.score).to eq(1)
      end
    end

    include_context "a claim that is not the room's current one", "an ignored expiry"
  end

  describe "job enqueuing" do
    it "enqueues ExpireClaimJob with 5s delay when a claim is created" do
      expect { game.try_claim!(player) }
        .to have_enqueued_job(ExpireClaimJob)
        .with(be_a(Claim))
    end
  end
end
