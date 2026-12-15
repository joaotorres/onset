require "rails_helper"

# SPEC, Accounts, Stats (What is kept) and Claim profile (At login); §2 Game end.
RSpec.describe GameResult do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create! }
  let(:ada) { User.create!(email_address: "ada@example.com") }
  let(:bob) { User.create!(email_address: "bob@example.com") }
  let!(:ada_player) { create_player(game, name: "Ada", user_id: ada.id) }
  let!(:bob_player) { create_player(game, name: "Bob", user_id: bob.id) }

  def correct_claim(player, started, seconds)
    game.claims.create!(player: player, started_at: started, resolved_at: started + seconds, result: :correct, card_ids: [0, 1, 2])
  end

  def end_room(scores = {})
    scores.each { |player, score| player.update!(score: score) }
    game.update!(status: :ended)
  end

  describe "Game#started_at" do
    it "is set by start!" do
      freeze_time do
        game.start!
        expect(game.reload.started_at).to eq(Time.current)
      end
    end

    it "is set by the ready vote that starts the room" do
      game.vote_start!(ada_player)
      expect(game.reload.started_at).to be_nil
      game.vote_start!(bob_player)
      expect(game.reload).to be_playing
      expect(game.started_at).to be_present
    end

    it "is set again by restart!" do
      game.start!
      first = game.reload.started_at
      end_room
      travel 5.minutes do
        game.restart!
        expect(game.reload.started_at).to be > first
      end
    end
  end

  describe "when a room ends" do
    before { game.start! }

    it "writes one row for each logged-in player, none for a guest or a bot" do
      create_player(game, name: "Guest")
      game.players.create!(name: "Easy bot", color: game.free_colors.first, bot_level: :easy)
      end_room
      expect(GameResult.pluck(:user_id)).to contain_exactly(ada.id, bob.id)
    end

    it "keeps the room's mode, options and counts, and when it ended" do
      game.update!(mode: :quick, hide_scores: true, deck_levels: true)
      game.players.create!(name: "Easy bot", color: game.free_colors.first, bot_level: :easy)
      freeze_time do
        end_room
        row = ada.game_results.sole
        expect(row).to have_attributes(mode: "quick", hide_scores: true, deck_levels: true, player_count: 3, bot_count: 1, finished_at: Time.current)
      end
    end

    it "marks a sole winner won and not tied" do
      end_room(ada_player => 4, bob_player => 2)
      expect(ada.game_results.sole).to have_attributes(won: true, tied: false)
      expect(bob.game_results.sole).to have_attributes(won: false, tied: false)
    end

    it "marks every player tied for first tied and not won" do
      carol = create_player(game, name: "Carol", user_id: User.create!(email_address: "carol@example.com").id)
      end_room(ada_player => 3, bob_player => 3, carol => 1)
      expect(ada.game_results.sole).to have_attributes(won: false, tied: true)
      expect(bob.game_results.sole).to have_attributes(won: false, tied: true)
      expect(GameResult.find_by(user_id: carol.user_id)).to have_attributes(won: false, tied: false)
    end

    it "counts correct claims and times the fastest from SET! to judged" do
      started = game.started_at + 1.second
      correct_claim(ada_player, started, 4.2)
      correct_claim(ada_player, started + 20.seconds, 2.4)
      correct_claim(bob_player, started + 40.seconds, 3)
      game.claims.create!(player: ada_player, started_at: started + 60.seconds, resolved_at: started + 61.seconds, result: :wrong, card_ids: [3, 4, 5])
      end_room(ada_player => 2, bob_player => 1)
      expect(ada.game_results.sole).to have_attributes(sets_found: 2, fastest_claim_ms: 2400)
      expect(bob.game_results.sole).to have_attributes(sets_found: 1, fastest_claim_ms: 3000)
    end

    it "has no fastest claim for a player who found none" do
      end_room
      expect(ada.game_results.sole).to have_attributes(sets_found: 0, fastest_claim_ms: nil)
    end

    it "counts a restarted room's claims of its own game only" do
      correct_claim(ada_player, game.started_at + 1.second, 1)
      end_room(ada_player => 1)
      travel 10.minutes do
        game.restart!
        correct_claim(ada_player, game.reload.started_at + 1.second, 5)
        end_room(ada_player => 1)
      end
      expect(ada.game_results.order(:id).map(&:sets_found)).to eq([1, 1])
      expect(ada.game_results.order(:id).last.fastest_claim_ms).to eq(5000)
    end

    it "writes nothing for a room with no started_at" do
      game.update_column(:started_at, nil)
      end_room
      expect(GameResult.count).to eq(0)
    end

    it "writes nothing when the room is updated again while ended" do
      end_room
      game.update!(updated_at: Time.current + 1)
      expect(GameResult.count).to eq(2)
    end

    it "writes nothing for a room that never ended" do
      game.update!(board: game.board)
      expect(GameResult.count).to eq(0)
    end

    it "leaves the rows when the idle cleanup deletes the room" do
      end_room
      game.update_column(:updated_at, 25.hours.ago)
      CleanupIdleGamesJob.perform_now
      expect(Game.exists?(game.id)).to be(false)
      expect(GameResult.count).to eq(2)
    end
  end

  # SPEC, Accounts, Deleting an account (a join or login claim racing the deletion): the race leaves a Player
  # whose user_id names no User; the room must still end.
  describe "with a Player whose account is gone" do
    let!(:orphan) do
      create_player(game, name: "Orphan").tap do |player|
        gone = User.create!(email_address: "gone@example.com")
        player.update_column(:user_id, gone.id)
        User.where(id: gone.id).delete_all
      end
    end

    it "ends the room and writes rows for the other players only" do
      game.start!
      expect { game.update!(status: :ended) }.not_to raise_error
      expect(game.reload).to be_ended
      expect(GameResult.pluck(:user_id)).to contain_exactly(ada.id, bob.id)
    end

    # Ticket 148's guard through the real ways a room ends (SPEC Accounts > Deleting an account).
    describe "through the real ways a room ends" do
      before { game.start! }

      def found!(finder)
        claim = game.try_claim!(finder)
        claim.submit!(set_ids(game))
        claim.reload
      end

      def expect_ended_with_live_rows_only
        expect(game.reload).to be_ended
        expect(GameResult.pluck(:user_id)).to contain_exactly(ada.id, bob.id)
      end

      it "ends at the found Set's deal that empties the deck" do
        game.update!(board: (0..11).to_a, deck: [12, 13, 14])
        claim = found!(ada_player)
        expect { ClearClaimFlashJob.perform_now(claim) }.not_to raise_error
        expect_ended_with_live_rows_only
      end

      it "ends at the deal after a quick-mode finder's fifth Set" do
        game.update!(mode: :quick, board: (0..11).to_a, deck: (12..80).to_a)
        ada_player.update!(score: 4)
        claim = found!(ada_player)
        expect { ClearClaimFlashJob.perform_now(claim) }.not_to raise_error
        expect_ended_with_live_rows_only
      end

      it "ends at the No Set resolution that deals the deck's last cards" do
        game.update!(board: (0..11).to_a, deck: [12, 13, 14])
        game.call_no_set!(ada_player)
        expect { game.resolve_no_set! }.not_to raise_error
        expect_ended_with_live_rows_only
      end
    end

    it "writes nothing for the orphan and raises nothing" do
      game.start!
      game.update_column(:status, Game.statuses[:ended])
      expect { GameResult.write_for(game, [orphan]) }.not_to raise_error
      expect(GameResult.count).to eq(0)
    end
  end

  describe "at login" do
    let(:guest) { create_player(game, name: "Guest") }

    it "leaves the guest alone and writes nothing for a User whose row is gone" do
      game.start!
      game.update!(status: :ended)
      before = GameResult.count
      gone = User.create!(email_address: "gone@example.com")
      User.where(id: gone.id).delete_all
      expect { Player.claim_for(gone, guest.session_token) }.not_to raise_error
      expect(guest.reload.user_id).to be_nil
      expect(GameResult.count).to eq(before)
    end

    it "writes the claimed Player's result once when its room has ended" do
      game.start!
      correct_claim(guest, game.started_at + 1.second, 2)
      guest.update!(score: 1)
      game.update!(status: :ended)
      expect(GameResult.count).to eq(2)

      Player.claim_for(ada_other = User.create!(email_address: "cy@example.com"), guest.session_token)
      Player.claim_for(ada_other, guest.session_token)
      expect(ada_other.game_results.sole).to have_attributes(sets_found: 1, won: true, fastest_claim_ms: 2000)
    end

    it "writes nothing while the room is still playing or waiting" do
      user = User.create!(email_address: "cy@example.com")
      Player.claim_for(user, guest.session_token)
      game.start!
      other = create_player(game, name: "Dee")
      Player.claim_for(User.create!(email_address: "dee@example.com"), other.session_token)
      expect(GameResult.where.not(user_id: [ada.id, bob.id])).to be_empty
    end
  end
end
