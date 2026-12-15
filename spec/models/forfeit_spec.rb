require "rails_helper"

# SPEC Forfeit: a person stops playing for the rest of the game, the room ends when too few remain in play.
RSpec.describe "Forfeit" do
  include ActiveSupport::Testing::TimeHelpers
  include LogCapture

  let(:game) { Game.create!.tap(&:start!) }
  let!(:alice) { create_player(game, name: "Alice", last_seen_at: Time.current) }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:carol) { create_player(game, name: "Carol", last_seen_at: Time.current) }

  def set_ids = Card.sets_among(game.reload.board_cards).first.map(&:id)

  def ended_room_clean?
    game.reload.then do |g|
      g.ended? && g.claim_player_id.nil? && g.claim_started_at.nil? && !g.no_set_active? && g.no_set_caller_id.nil? &&
        g.no_set_voters == [] && g.no_set_refuser_id.nil? && g.no_set_refused_at.nil? && g.flash_claim_id.nil? && g.ended_at.present?
    end
  end

  describe "#forfeit!" do
    it "sets forfeited_at and returns the room for a person in play" do
      expect(game.forfeit!(alice)).to eq(game)
      expect(alice.reload.forfeited_at).to be_present
      expect(alice).to be_forfeited
      expect(alice).not_to be_in_play
    end

    it "writes the game's updated_at in the same update" do
      before = game.reload.updated_at
      travel_to(1.second.from_now) { game.forfeit!(alice) }
      expect(game.reload.updated_at).to be > before
    end

    it "returns nil and changes nothing for a bot, a forfeited player, and a waiting or ended room" do
      bot = game.players.create!(name: "Bot", color: game.free_colors.first, bot_level: :easy)
      expect(game.forfeit!(bot)).to be_nil
      expect(bot.reload.forfeited_at).to be_nil

      game.forfeit!(alice)
      stamp = alice.reload.forfeited_at
      expect(game.forfeit!(alice)).to be_nil
      expect(alice.reload.forfeited_at).to eq(stamp)

      waiting = Game.create!
      dana = create_player(waiting, name: "Dana")
      expect(waiting.forfeit!(dana)).to be_nil
      expect(dana.reload.forfeited_at).to be_nil

      game.update!(status: :ended)
      expect(game.forfeit!(bob)).to be_nil
      expect(bob.reload.forfeited_at).to be_nil
    end
  end

  describe "ending the room" do
    it "keeps it playing with two or more in play, at least one a person, and freezes the score" do
      alice.update!(score: 3)
      game.forfeit!(alice)
      expect(game.reload).to be_playing
      expect(alice.reload.score).to eq(3)
    end

    it "keeps it playing with one person and one bot left" do
      carol.destroy!
      bot = game.players.create!(name: "Bot", color: game.free_colors.first, bot_level: :easy)
      game.forfeit!(alice)
      expect(game.reload).to be_playing
      expect(bot.reload.forfeited_at).to be_nil
    end

    it "ends it in the same update when one player is left in play, clearing everything running" do
      carol.destroy!
      game.update!(no_set_refuser_id: bob.id, no_set_refused_at: Time.current)
      game.try_claim!(bob)
      game.update!(flash_claim_id: game.claims.last.id)
      game.forfeit!(alice)
      expect(ended_room_clean?).to be true
      expect(game.claims.last).to be_pending
    end

    it "ends it when only bots would remain in play" do
      carol.destroy!
      bob.destroy!
      game.players.create!(name: "Bot", color: game.free_colors.first, bot_level: :easy)
      game.forfeit!(alice)
      expect(ended_room_clean?).to be true
    end

    it "ends it when the last person forfeits whatever the bots" do
      carol.destroy!
      bob.destroy!
      game.players.create!(name: "Bot 1", color: game.free_colors.first, bot_level: :easy)
      game.players.create!(name: "Bot 2", color: game.free_colors.first, bot_level: :hard)
      game.forfeit!(alice)
      expect(ended_room_clean?).to be true
    end

    it "clears a running No Set call and leaves the four jobs nothing to do" do
      carol.destroy!
      game.call_no_set!(alice)
      game.forfeit!(alice)
      expect(ended_room_clean?).to be true
      board = game.reload.board

      claim = game.claims.create!(player: bob, started_at: Time.current, result: :pending)
      ExpireClaimJob.perform_now(claim)
      ExpireNoSetJob.perform_now(game)
      UnblockNoSetJob.perform_now(game)
      ClearClaimFlashJob.perform_now(claim)
      expect(game.reload).to be_ended
      expect(game.board).to eq(board)
      expect(bob.reload.score).to eq(0)
      expect(claim.reload).to be_pending
    end

    it "writes the results, the forfeiter's row included, with won only for a sole winner" do
      user = User.create!(email_address: "alice@example.com")
      other = User.create!(email_address: "bob@example.com")
      alice.update!(user_id: user.id, score: 4)
      bob.update!(user_id: other.id, score: 1)
      carol.destroy!
      game.forfeit!(alice)
      expect(GameResult.find_by!(user: user)).to have_attributes(won: true, player_count: 2)
      expect(GameResult.find_by!(user: other)).to have_attributes(won: false)

      tied = Game.create!.tap(&:start!)
      ann = User.create!(email_address: "ann@example.com")
      a = create_player(tied, name: "Ann", user_id: ann.id, score: 2)
      create_player(tied, name: "Ben", score: 2)
      tied.forfeit!(a)
      expect(GameResult.find_by!(user: ann)).to have_attributes(won: false, tied: true)
    end
  end

  describe "the running claim" do
    it "drops the forfeiter's own claim unjudged: no point, no lockout, the claim pending" do
      alice.update!(score: 2)
      claim = game.try_claim!(alice)
      game.forfeit!(alice)
      expect(game.reload.claim_player_id).to be_nil
      expect(game.claim_started_at).to be_nil
      expect(claim.reload).to be_pending
      expect(alice.reload).to have_attributes(score: 2, locked_until: nil)
      expect(game).to be_playing
      ExpireClaimJob.perform_now(claim)
      expect(claim.reload).to be_pending
      expect(alice.reload.score).to eq(2)
    end

    it "leaves another player's claim running" do
      claim = game.try_claim!(bob)
      game.forfeit!(alice)
      expect(game.reload.claim_player_id).to eq(bob.id)
      expect(game.current_claim).to eq(claim)
    end

    it "leaves a found Set's showing running, the forfeiter's own point included" do
      claim = game.try_claim!(alice)
      claim.update!(card_ids: set_ids)
      claim.submit!(set_ids)
      expect(game.reload).to be_found_set_showing
      game.forfeit!(alice)
      expect(game.reload).to be_found_set_showing
      expect(alice.reload.score).to eq(1)
      expect(game.flash_claim_id).to eq(claim.id)
    end
  end

  describe "No Set" do
    it "resolves a running call at once when the last player who had not agreed forfeits" do
      game.call_no_set!(alice)
      game.join_no_set!(bob)
      deck = game.reload.deck.size
      game.forfeit!(carol)
      expect(game.reload.no_set_active?).to be false
      expect(game.board.size).to eq(15)
      expect(game.deck.size).to eq(deck - 3)
    end

    it "keeps the call running while another active player in play has not agreed" do
      game.call_no_set!(alice)
      game.forfeit!(carol)
      expect(game.reload.no_set_active?).to be true
      expect(game.board.size).to eq(12)
    end

    it "counts only players in play in the agreed total" do
      game.call_no_set!(alice)
      game.join_no_set!(carol)
      game.forfeit!(carol)
      expect(game.reload.active_players_in_play.map(&:name)).to contain_exactly("Alice", "Bob")
      expect(game.no_set_voters).to eq([alice.id])
    end

    it "refuses a forfeited player's call, agreement and refusal" do
      game.forfeit!(carol)
      expect(game.call_no_set!(carol)).to be_nil
      game.call_no_set!(alice)
      expect(game.join_no_set!(carol)).to be_nil
      expect(game.can_refuse_no_set?(carol.reload)).to be false
      expect(game.refuse_no_set!(carol)).to be_nil
      expect(game.reload.no_set_voters).to eq([alice.id])
      expect(game.can_refuse_no_set?(bob)).to be true
    end

    it "refuses a call from a stale copy of the player, as the lock checks the database" do
      stale = Player.find(carol.id)
      game.forfeit!(carol)
      expect(game.call_no_set!(stale)).to be_nil
    end
  end

  describe "SET!" do
    it "changes nothing and logs no near_tie for a forfeited player, whatever is running" do
      game.forfeit!(carol)
      expect(game.try_claim!(carol)).to be_nil
      expect(game.reload.claim_player_id).to be_nil

      game.try_claim!(bob)
      lines = capture_log { expect(game.try_claim!(carol)).to be_nil }
      expect(lines).not_to include("near_tie")
      expect(game.reload.claim_player_id).to eq(bob.id)
    end
  end

  describe "Play again" do
    it "counts the forfeiter's vote as any active player's, and restart! clears every forfeited_at" do
      carol.destroy!
      alice.update!(score: 3)
      game.forfeit!(alice)
      expect(game.reload).to be_ended
      expect(game.play_again_waiting_count).to eq(2)
      game.vote_play_again!(alice)
      expect(game.play_again_waiting_count).to eq(1)
      game.vote_play_again!(bob)
      expect(game.reload).to be_playing
      expect(game.players.map(&:forfeited_at)).to all(be_nil)
      expect(game.players.map(&:score)).to all(eq(0))
    end
  end
end
