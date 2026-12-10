require "rails_helper"

RSpec.describe Claim do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) {
    Game.create!.tap { |g| g.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: []) }
  }
  let(:player) { create_player(game, name: "Alice") }
  let(:claim) { game.try_claim!(player) }

  # The claim is judged when its time runs out (§11): pick, then expire.
  def judge(ids)
    claim.pick!(ids)
    claim.expire!
  end

  describe "#expire! on three picks that form a Set" do
    it "marks the claim as correct" do
      judge(set_ids(game))
      expect(claim.reload).to be_correct
    end

    it "increments the player score by 1" do
      expect { judge(set_ids(game)) }
        .to change { player.reload.score }.by(1)
    end

    it "removes the 3 cards from the board" do
      ids = set_ids(game)
      judge(ids)
      expect(game.reload.board).not_to include(*ids)
    end

    it "deals replacement cards so the board stays at 12" do
      judge(set_ids(game))
      expect(game.reload.board.size).to eq(12)
    end

    it "records the replacement cards as just dealt" do
      judge(set_ids(game))
      expect(game.reload.last_dealt).to eq([12, 13, 14])
    end

    it "deals nothing new when the board had more than 12 cards" do
      game.update!(board: (0..14).to_a, deck: (15..80).to_a)
      judge(set_ids(game))
      expect(game.reload.last_dealt).to eq([])
    end

    it "moves submitted cards to discard" do
      ids = set_ids(game)
      judge(ids)
      expect(game.reload.discard).to include(*ids)
    end

    it "releases the claim lock on the game" do
      judge(set_ids(game))
      expect(game.reload.claim_player_id).to be_nil
    end

    it "clears this board's No Set refusal" do
      game.update!(no_set_refuser_id: player.id, no_set_refused_at: Time.current)
      judge(set_ids(game))
      game.reload
      expect(game.no_set_refuser_id).to be_nil
      expect(game.no_set_refused_at).to be_nil
    end
  end

  describe "#expire! on a Set that empties the deck (§2 Game end)" do
    it "ends the game even when the new board holds a Set, the Set still scoring first" do
      game.update!(deck: [12, 13, 14])
      ids = set_ids(game)
      judge(ids)
      game.reload
      expect(Card.any_set_on?(game.board_cards)).to be true
      expect(game.deck).to be_empty
      expect(game).to be_ended
      expect(player.reload.score).to eq(1)
    end

    it "ends the game when the last cards are only part of the replacements" do
      game.update!(deck: [12])
      judge(set_ids(game))
      expect(game.reload).to be_ended
    end

    it "does not end a standard game that leaves cards in the deck" do
      game.update!(deck: [12, 13, 14, 15])
      judge(set_ids(game))
      expect(game.reload).to be_playing
    end

    it "does not end the game on a board of 15 with cards left in the deck, dealing nothing" do
      game.update!(board: (0..14).to_a, deck: (15..80).to_a)
      judge(set_ids(game))
      expect(game.reload).to be_playing
      expect(game.last_dealt).to eq([])
    end

    it "ends a room already playing with an empty deck at its next correct Set" do
      game.update!(deck: [])
      judge(set_ids(game))
      expect(game.reload).to be_ended
    end

    it "ends a quick game when a deal empties the deck before anyone reaches 5" do
      game.update!(mode: :quick, deck: [12, 13, 14])
      judge(set_ids(game))
      expect(game.reload).to be_ended
    end
  end

  describe "#expire! on three picks that do not form a Set" do
    it "marks the claim as wrong" do
      judge(non_set_ids(game))
      expect(claim.reload).to be_wrong
    end

    it "decrements the player score by 1" do
      player.update!(score: 3)
      expect { judge(non_set_ids(game)) }
        .to change { player.reload.score }.by(-1)
    end

    it "does not reduce score below zero" do
      player.update!(score: 0)
      judge(non_set_ids(game))
      expect(player.reload.score).to eq(0)
    end

    it "locks a player at 0 out for the claim time" do
      freeze_time
      expect { judge(non_set_ids(game)) }.to have_enqueued_job(UnlockBroadcastJob)
        .with(player).at(Game::CLAIM_TIMEOUT.seconds.from_now)
      expect(player.reload).to be_locked
      expect(player.locked_until).to eq(Game::CLAIM_TIMEOUT.seconds.from_now)
    end

    it "locks a player who lost a point out for the short lockout" do
      player.update!(score: 2)
      freeze_time
      expect { judge(non_set_ids(game)) }.to have_enqueued_job(UnlockBroadcastJob)
        .with(player).at(Game::SHORT_LOCKOUT.seconds.from_now)
      expect(player.reload.locked_until).to eq(Game::SHORT_LOCKOUT.seconds.from_now)
      expect(Game::SHORT_LOCKOUT).to eq(3)
    end

    it "lets a player claim again once the short lockout has passed, and not before" do
      player.update!(score: 2)
      judge(non_set_ids(game))
      expect(game.reload.try_claim!(player.reload)).to be_nil
      travel_to((Game::SHORT_LOCKOUT + 1).seconds.from_now) do
        expect(game.reload.try_claim!(player.reload)).to be_a(Claim)
      end
    end

    it "does not change the board" do
      board_before = game.board.dup
      judge(non_set_ids(game))
      expect(game.reload.board).to eq(board_before)
    end

    it "releases the claim lock on the game" do
      judge(non_set_ids(game))
      expect(game.reload.claim_player_id).to be_nil
    end
  end

  describe "#expire! on fewer than three picks" do
    it "marks the claim as expired" do
      claim.expire!
      expect(claim.reload).to be_expired
    end

    it "decrements the player score by 1" do
      player.update!(score: 3)
      expect { claim.expire! }.to change { player.reload.score }.by(-1)
    end

    it "does not reduce score below zero" do
      player.update!(score: 0)
      claim.expire!
      expect(player.reload.score).to eq(0)
    end

    it "locks a player at 0 out for the claim time" do
      claim
      freeze_time
      expect { claim.expire! }.to have_enqueued_job(UnlockBroadcastJob)
        .with(player).at(Game::CLAIM_TIMEOUT.seconds.from_now)
      expect(player.reload).to be_locked
      expect(player.locked_until).to eq(Game::CLAIM_TIMEOUT.seconds.from_now)
    end

    it "locks a player who lost a point out for the short lockout" do
      player.update!(score: 2)
      claim
      freeze_time
      expect { claim.expire! }.to have_enqueued_job(UnlockBroadcastJob)
        .with(player).at(Game::SHORT_LOCKOUT.seconds.from_now)
      expect(player.reload.locked_until).to eq(Game::SHORT_LOCKOUT.seconds.from_now)
    end

    it "releases the claim lock on the game" do
      claim.expire!
      expect(game.reload.claim_player_id).to be_nil
      expect(game.reload.claim_started_at).to be_nil
    end

    it "does not change the board" do
      board_before = game.board.dup
      claim.expire!
      expect(game.reload.board).to eq(board_before)
    end
  end

  describe "penalty in the announcement" do
    def announcement_for(claim)
      ApplicationController.render(partial: "games/announcement", locals: {game: game.reload, flash_claim: claim.reload})
    end

    it "is not shown for a wrong claim at score 0" do
      player.update!(score: 0)
      judge(non_set_ids(game))
      expect(claim.reload).not_to be_penalized
      expect(announcement_for(claim)).not_to include("−1")
    end

    it "is shown for a wrong claim at score 2" do
      player.update!(score: 2)
      judge(non_set_ids(game))
      expect(claim.reload).to be_penalized
      expect(announcement_for(claim)).to include("−1")
    end

    it "is not shown for a timeout at score 0" do
      player.update!(score: 0)
      claim.expire!
      expect(claim.reload).not_to be_penalized
      expect(announcement_for(claim)).not_to include("−1")
    end
  end

  describe "#expire! on a Set in quick mode" do
    let(:game) {
      Game.create!(mode: :quick).tap { |g| g.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: []) }
    }

    it "ends the game when a player reaches 5 points" do
      player.update!(score: 4)
      judge(set_ids(game))
      expect(game.reload).to be_ended
    end

    it "does not end the game if the player has fewer than 5 points" do
      player.update!(score: 2)
      judge(set_ids(game))
      expect(game.reload).to be_playing
    end
  end

  describe "#pick!" do
    it "stores one or two picks and leaves the claim pending" do
      claim.pick!([0])
      expect(claim.reload.card_ids).to eq([0])
      claim.pick!([0, 5])
      expect(claim.reload.card_ids).to eq([0, 5])
      expect(claim).to be_pending
    end

    it "stores three picks that form a Set without judging them" do
      ids = set_ids(game)
      expect { claim.pick!(ids) }.not_to change { player.reload.score }
      expect(claim.reload).to be_pending
      expect(claim.card_ids).to eq(ids)
      expect(claim.resolved_at).to be_nil
      expect(game.reload.board).to eq((0..11).to_a)
    end

    it "replaces the picks, so an unpick shrinks them" do
      claim.pick!([0, 1, 2])
      claim.pick!([0, 2])
      expect(claim.reload.card_ids).to eq([0, 2])
    end

    it "ignores a card not on the board" do
      claim.pick!([0])
      expect { claim.pick!([0, 50]) }.not_to change { claim.reload.card_ids }
    end

    it "ignores a duplicate" do
      claim.pick!([0])
      expect { claim.pick!([0, 0]) }.not_to change { claim.reload.card_ids }
    end

    it "ignores more than three cards" do
      claim.pick!([0])
      expect { claim.pick!([0, 1, 2, 3]) }.not_to change { claim.reload.card_ids }
    end

    it "is a no-op on an already-resolved claim" do
      judge(set_ids(game))
      expect { claim.pick!([3]) }.not_to change { claim.reload.card_ids }
    end
  end

  describe "#expire! judging the picks it finds" do
    it "sets the flash on a correct Set" do
      judge(set_ids(game))
      expect(game.reload.flash_claim_id).to eq(claim.id)
    end

    it "sets the flash and schedules the unlock broadcast on a wrong Set" do
      expect { judge(non_set_ids(game)) }.to have_enqueued_job(UnlockBroadcastJob)
      expect(game.reload.flash_claim_id).to eq(claim.id)
      expect(player.reload.locked_until).to be_within(1.second).of(Game::CLAIM_TIMEOUT.seconds.from_now)
    end

    it "keeps fewer than three picks on an expired claim" do
      judge([0, 4])
      expect(claim.reload).to be_expired
      expect(claim.card_ids).to eq([0, 4])
    end
  end

  describe "the result's time on the board (SPEC §6, Server-side timers)" do
    it "clears the flash after Game::RESULT_TIME for a correct, a wrong and an expired claim" do
      expect(Game::RESULT_TIME).to eq(5)
      travel_to(Time.current.change(usec: 0)) do
        [set_ids(game), non_set_ids(game), [0, 4]].each do |ids|
          game.update!(claim_player_id: nil, claim_started_at: nil, flash_claim_id: nil, board: (0..11).to_a, deck: (12..80).to_a)
          player.update!(locked_until: nil)
          expect { game.try_claim!(player).tap { |c| c.pick!(ids) }.expire! }
            .to have_enqueued_job(ClearClaimFlashJob).at(Game::RESULT_TIME.seconds.from_now)
        end
      end
    end
  end

  describe "the claim border" do
    it "is the current claim's picks, yellow" do
      claim.pick!([0, 5])
      expect(game.reload.claim_border).to eq([:pick, [0, 5]])
    end

    it "is a wrong claim's three cards, red, while the flash holds it" do
      ids = non_set_ids(game)
      judge(ids)
      expect(game.reload.claim_border).to eq([:miss, ids])
    end

    it "is a time's up's picks, red" do
      judge([0, 4])
      expect(game.reload.claim_border).to eq([:miss, [0, 4]])
    end

    it "is nothing for a time's up with no picks" do
      claim.expire!
      expect(game.reload.claim_border).to eq([:miss, []])
    end

    it "is nothing for a correct claim, whose green border is ticket 187's" do
      judge(set_ids(game))
      expect(game.reload.claim_border).to eq([:pick, []])
    end

    it "clears a wrong claim's flash when the next claim opens, in the update that opens it" do
      judge(non_set_ids(game))
      player.update!(locked_until: nil)
      bob = create_player(game, name: "Bob")
      expect(game.reload.flash_claim_id).to eq(claim.id)
      next_claim = game.try_claim!(bob)
      expect(game.reload.flash_claim_id).to be_nil
      expect(game.claim_player_id).to eq(bob.id)
      expect(next_claim).to be_pending
    end

    it "clears an expired claim's flash the same way" do
      judge([0, 4])
      player.update!(locked_until: nil)
      game.try_claim!(create_player(game, name: "Bob"))
      expect(game.reload.flash_claim_id).to be_nil
    end

    it "leaves a correct claim's flash for the found-set banner" do
      judge(set_ids(game))
      found = claim
      game.try_claim!(create_player(game, name: "Bob"))
      expect(game.reload.flash_claim_id).to eq(found.id)
    end
  end

  describe "#submit!" do
    it "judges a submitted Set at once, as expiry would" do
      ids = set_ids(game)
      claim.submit!(ids)
      expect(claim.reload).to be_correct
      expect(claim.card_ids).to eq(ids)
      expect(claim.resolved_at).to be_present
      expect(player.reload.score).to eq(1)
      expect(game.reload.board).not_to include(*ids)
      expect(game.claim_player_id).to be_nil
      expect(game.flash_claim_id).to eq(claim.id)
    end

    it "judges a submitted non-Set as wrong with the lockout" do
      player.update!(score: 2)
      ids = non_set_ids(game)
      claim.submit!(ids)
      expect(claim.reload).to be_wrong
      expect(claim.card_ids).to eq(ids)
      expect(player.reload.score).to eq(1)
      expect(player.locked_until).to be_within(1.second).of(Game::SHORT_LOCKOUT.seconds.from_now)
      expect(game.reload.claim_player_id).to be_nil
    end

    it "judges the submitted selection, not the stored picks" do
      ids = set_ids(game)
      claim.pick!((game.board - ids).first(2))
      claim.submit!(ids)
      expect(claim.reload).to be_correct
      expect(claim.card_ids).to eq(ids)
    end

    it "ignores a selection that is not 3 distinct board cards" do
      ids = set_ids(game)
      [ids.first(2), ids + [ids.first], [ids[0], ids[0], ids[1]], [ids[0], ids[1], 50], nil, [], ["a", 1, 2]].each do |bad|
        claim.submit!(bad)
        expect(claim.reload).to be_pending
        expect(claim.card_ids).to be_nil
      end
      expect(player.reload.score).to eq(0)
      expect(game.reload.claim_player_id).to eq(player.id)
    end

    it "ignores a submit once the claim is no longer pending" do
      claim.expire!
      expect { claim.submit!(set_ids(game)) }.not_to change { [claim.reload.attributes, player.reload.score] }
      expect(claim).to be_expired
    end

    it "ignores a second submit" do
      ids = set_ids(game)
      claim.submit!(ids)
      expect { claim.submit!(non_set_ids(game)) }.not_to change { [claim.reload.attributes, player.reload.score, game.reload.board] }
    end

    it "leaves nothing for ExpireClaimJob to judge after a submit" do
      claim.submit!(set_ids(game))
      expect { ExpireClaimJob.new.perform(claim) }.not_to change { [claim.reload.attributes, player.reload.score, game.reload.board] }
    end

    it "holds the game lock while judging" do
      expect(claim.game).to receive(:with_lock).and_call_original
      claim.submit!(set_ids(game))
    end
  end

  # §6 Key invariants: a claim is acted on only while it is the room's current claim.
  describe "a claim that is not the room's current one" do
    shared_examples "an ignored claim" do
      it "ignores submit! with a valid Set" do
        expect { claim.submit!(set_ids(game)) }.not_to change { state }
        expect(claim).to be_pending
      end

      it "ignores submit! with a wrong selection" do
        expect { claim.submit!(non_set_ids(game)) }.not_to change { state }
        expect(claim).to be_pending
      end

      it "ignores pick!" do
        expect { claim.pick!([0, 1]) }.not_to change { state }
        expect(claim.card_ids).to be_nil
      end
    end

    shared_examples "an ignored claim when superseded" do
      it "still judges the newer claim" do
        ids = set_ids(game)
        claim.submit!(ids)
        newer.pick!(ids.first(2))
        expect(newer.reload.card_ids).to eq(ids.first(2))
        newer.submit!(ids)
        expect(newer.reload).to be_correct
        expect(claim.reload).to be_pending
        expect(player.reload.score).to eq(3)
      end
    end

    include_context "a claim that is not the room's current one", "an ignored claim"
  end

  describe "card_ids validation" do
    def claim_with(result, ids)
      game.claims.new(player: player, result: result, card_ids: ids, started_at: Time.current)
    end

    it "accepts one or two picks while pending or expired" do
      expect(claim_with(:pending, [0])).to be_valid
      expect(claim_with(:pending, [0, 1])).to be_valid
      expect(claim_with(:expired, [0, 1])).to be_valid
    end

    it "requires exactly three once correct or wrong" do
      expect(claim_with(:correct, [0, 1])).not_to be_valid
      expect(claim_with(:wrong, [0])).not_to be_valid
      expect(claim_with(:wrong, [0, 1, 3])).to be_valid
    end

    it "rejects duplicates, ids outside 0..80 and more than three" do
      expect(claim_with(:pending, [0, 0])).not_to be_valid
      expect(claim_with(:pending, [81])).not_to be_valid
      expect(claim_with(:pending, [0, 1, 2, 3])).not_to be_valid
    end
  end
end
