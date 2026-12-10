require "rails_helper"

# SPEC.md, AI opponent > How a bot plays (Its timer); §4 `Player` (`bot_timer`); §12 `BotMoveJob`.
RSpec.describe "Bot timers" do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create! }
  let!(:alice) { create_player(game, name: "Alice", last_seen_at: Time.current) }

  before { freeze_time }

  def bot_jobs
    ActiveJob::Base.queue_adapter.enqueued_jobs.select { |j| j["job_class"] == "BotMoveJob" }
  end

  def delay_of(job) = Time.zone.parse(job["scheduled_at"]) - Time.current

  def playing_on_known_board
    game.start!
    game.update!(board: (0..11).to_a, deck: (12..80).to_a)
  end

  it "is 0 for a person and for a bot that has not drawn" do
    bot = game.add_bot!("easy")
    expect([alice.reload.bot_timer, bot.reload.bot_timer]).to eq([0, 0])
  end

  describe "starting the room" do
    {"hard" => 6.0..15.0, "medium" => 15.0..30.0, "easy" => 30.0..50.0}.each do |level, range|
      it "enqueues one BotMoveJob for a #{level} bot within #{range}" do
        bot = game.add_bot!(level)
        game.start!

        expect(bot.reload.bot_timer).to eq(1)
        expect(bot_jobs.size).to eq(1)
        expect(delay_of(bot_jobs.first)).to be_between(range.min, range.max)
      end
    end

    it "draws through the seam, the job carrying the bot and the new number" do
      with_lowest_bot_draws do
        bot = game.add_bot!("hard")
        expect { game.start! }.to have_enqueued_job(BotMoveJob).with(bot, 1).at(6.seconds.from_now)
      end
    end

    it "draws for every bot, each on its own number" do
      bots = %w[easy hard].map { |level| game.add_bot!(level) }
      game.start!
      expect(bots.map { |b| b.reload.bot_timer }).to eq([1, 1])
      expect(bot_jobs.size).to eq(2)
    end

    it "draws nothing in a room without bots, and never raises a person's count" do
      game.start!
      expect(bot_jobs).to be_empty
      expect(alice.reload.bot_timer).to eq(0)
    end

    it "draws nothing when the change rolls back" do
      bot = game.add_bot!("hard")
      Game.transaction do
        game.start!
        raise ActiveRecord::Rollback
      end
      expect(bot_jobs).to be_empty
      expect(bot.reload.bot_timer).to eq(0)
    end
  end

  # Ticket 96: the raise is part of the change's transaction, the enqueue follows its commit.
  describe "the raise commits with the change" do
    let!(:bot) { game.add_bot!("medium") }

    # Runs the block where the room's after-commit work starts: after the commit, before the enqueue.
    def during_broadcast(&block)
      allow_any_instance_of(Game).to receive(:broadcast_game_state) { block.call }
    end

    def claims_and_board = [Claim.count, game.reload.claim_player_id, game.board]

    describe "before the room's broadcasts run" do
      before do
        playing_on_known_board
        ActiveJob::Base.queue_adapter.enqueued_jobs.clear
      end

      def expect_raised_at_commit
        before_count = bot.reload.bot_timer
        seen = []
        during_broadcast { seen << [bot.reload.bot_timer, bot_jobs.size] }
        yield
        expect(seen).to eq([[before_count + 1, 0]])
        expect(bot_jobs.size).to eq(1)
        expect(bot_jobs.first["arguments"].last).to eq(before_count + 1)
      end

      it "the deal that ends a correct claim's showing" do
        claim = game.try_claim!(alice)
        claim.submit!(set_ids(game.reload))
        expect_raised_at_commit { ClearClaimFlashJob.perform_now(claim) }
      end

      it "a wrong claim" do
        claim = game.try_claim!(alice)
        expect_raised_at_commit { claim.submit!(non_set_ids(game.reload)) }
      end

      it "a claim expiring" do
        claim = game.try_claim!(alice)
        expect_raised_at_commit { ExpireClaimJob.perform_now(claim) }
      end

      it "the deal that ends a bot's own claim's showing" do
        claim = game.try_claim!(bot)
        claim.update!(card_ids: set_ids(game.reload))
        BotSubmitJob.perform_now(claim)
        expect_raised_at_commit { ClearClaimFlashJob.perform_now(claim) }
      end

      it "No Set dealing cards" do
        game.call_no_set!(alice)
        expect_raised_at_commit { ExpireNoSetJob.perform_now(game) }
      end

      it "Play again from the big screen" do
        game.update!(status: :ended)
        ActiveJob::Base.queue_adapter.enqueued_jobs.clear
        expect_raised_at_commit { game.restart! }
      end

      it "Play again by the ready vote" do
        game.update!(status: :ended)
        ActiveJob::Base.queue_adapter.enqueued_jobs.clear
        expect_raised_at_commit { game.vote_play_again!(alice) }
      end
    end

    it "is raised before the broadcasts when the host starts the room" do
      seen = []
      during_broadcast { seen << bot.reload.bot_timer }
      game.start!
      expect(seen).to eq([1])
    end

    it "is raised before the broadcasts when the ready vote starts the room, with one job" do
      seen = []
      during_broadcast { seen << bot.reload.bot_timer }
      game.vote_start!(alice)
      expect(game.reload).to be_playing
      expect(seen).to eq([1])
      expect(bot_jobs.map { |j| j["arguments"].last }).to eq([1])
    end

    describe "an old BotMoveJob run between the commit and the enqueue does nothing" do
      it "after a correct claim" do
        playing_on_known_board
        old_number = bot.reload.bot_timer
        claim = game.try_claim!(alice)
        after_change = nil
        during_broadcast do
          after_change ||= claims_and_board
          BotMoveJob.perform_now(bot, old_number)
        end

        claim.submit!(set_ids(game.reload))

        expect(after_change[1]).to be_nil
        expect(claims_and_board).to eq(after_change)
      end

      it "after the room starts" do
        ran = false
        during_broadcast do
          ran = true
          BotMoveJob.perform_now(bot, 0)
        end

        game.start!

        expect(ran).to be(true)
        expect(game.reload).to be_playing
        expect(Claim.count).to eq(0)
        expect(game.claim_player_id).to be_nil
      end

      it "after the room restarts" do
        playing_on_known_board
        old_number = bot.reload.bot_timer
        game.update!(status: :ended)
        during_broadcast { BotMoveJob.perform_now(bot, old_number) }

        game.restart!

        expect(Claim.count).to eq(0)
        expect(game.reload.claim_player_id).to be_nil
      end
    end

    it "enqueues one job per bot, on the latest number, for the deal after a correct Submit, and none for the Submit" do
      other = game.add_bot!("hard")
      playing_on_known_board
      claim = game.try_claim!(alice)
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear

      claim.submit!(set_ids(game.reload))
      expect(bot_jobs).to be_empty

      ClearClaimFlashJob.perform_now(claim)
      expect(bot_jobs.map { |j| j["arguments"].last }).to eq([bot, other].map { |b| b.reload.bot_timer })
    end

    it "enqueues one job per bot, on the latest number, when one transaction changes the game twice" do
      playing_on_known_board
      game.try_claim!(alice)
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear

      game.with_lock do
        game.update!(board: (3..14).to_a)
        game.release_claim!
      end

      expect(bot_jobs.map { |j| j["arguments"].last }).to eq([bot.reload.bot_timer])
    end
  end

  # Ticket 115: a bot's own Set restarts that bot alone.
  describe "a bot's own Set" do
    let!(:hard) { game.add_bot!("hard") }
    let!(:medium) { game.add_bot!("medium") }
    let!(:easy) { game.add_bot!("easy") }

    before do
      playing_on_known_board
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear
    end

    # The bot's Set shows, then the deal ends the showing: the draw happens at the deal.
    def submit_bot_set(bot)
      claim = game.try_claim!(bot)
      claim.update!(card_ids: set_ids(game.reload))
      BotSubmitJob.perform_now(claim)
      expect(bot_jobs).to be_empty
      ClearClaimFlashJob.perform_now(claim)
    end

    it "raises that bot's number and enqueues one job for it alone" do
      counts = [medium, easy].map { |b| b.reload.bot_timer }
      hard_count = hard.reload.bot_timer

      submit_bot_set(hard)

      expect(hard.reload.bot_timer).to eq(hard_count + 1)
      expect([medium, easy].map { |b| b.reload.bot_timer }).to eq(counts)
      expect(bot_jobs.size).to eq(1)
      expect(bot_jobs.first["arguments"].last).to eq(hard_count + 1)
      expect(delay_of(bot_jobs.first)).to be_between(6.0, 15.0)
    end

    it "draws nothing when the Set ends the game" do
      game.update!(deck: [])
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear
      claim = game.try_claim!(hard)
      game.update!(board: set_ids(game.reload))
      claim.update!(card_ids: set_ids(game.reload))
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear
      BotSubmitJob.perform_now(claim)
      ClearClaimFlashJob.perform_now(claim)
      expect(game.reload).to be_ended
      expect(bot_jobs).to be_empty
    end

    it "lets the slower bots' queued jobs take their Sets in turn" do
      numbers = [hard, medium, easy].map { |b| b.reload.bot_timer }
      [hard, medium, easy].each do |b|
        run_bot_move(b)
        claim = game.reload.current_claim
        BotSubmitJob.perform_now(claim)
        ClearClaimFlashJob.perform_now(claim)
      end

      expect([hard, medium, easy].map { |b| b.reload.score }).to eq([1, 1, 1])
      expect(numbers).to all(be >= 1)
    end

    it "is still every bot's draw when a person finds the Set, at the deal" do
      claim = game.try_claim!(alice)
      claim.submit!(set_ids(game.reload))
      expect(bot_jobs).to be_empty
      ClearClaimFlashJob.perform_now(claim)
      expect(bot_jobs.size).to eq(3)
    end

    it "draws nothing at the correct claim's resolution, a bot's or a person's" do
      claim = game.try_claim!(hard)
      claim.update!(card_ids: set_ids(game.reload))
      timers = [hard, medium, easy].map { |b| b.reload.bot_timer }
      BotSubmitJob.perform_now(claim)
      expect([hard, medium, easy].map { |b| b.reload.bot_timer }).to eq(timers)
      expect(bot_jobs).to be_empty
    end
  end

  describe "each draw trigger raises every bot's number" do
    let!(:bot) { game.add_bot!("medium") }

    before do
      playing_on_known_board
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear
    end

    def expect_new_draw
      before_count = bot.reload.bot_timer
      yield
      expect(bot.reload.bot_timer).to eq(before_count + 1)
      expect(bot_jobs.size).to eq(1)
      expect(bot_jobs.first["arguments"].last).to eq(before_count + 1)
      expect(delay_of(bot_jobs.first)).to be_between(15.0, 30.0)
    end

    it "the deal that ends a person's found Set" do
      claim = game.try_claim!(alice)
      claim.submit!(set_ids(game.reload))
      expect_new_draw { ClearClaimFlashJob.perform_now(claim) }
    end

    it "a person's wrong claim" do
      claim = game.try_claim!(alice)
      expect_new_draw { claim.submit!(non_set_ids(game.reload)) }
    end

    it "a person's claim expiring" do
      claim = game.try_claim!(alice)
      expect_new_draw { ExpireClaimJob.perform_now(claim) }
    end

    it "No Set dealing 3 cards" do
      game.call_no_set!(alice)
      expect_new_draw { ExpireNoSetJob.perform_now(game) }
    end

    it "Play again" do
      game.update!(status: :ended)
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear
      expect_new_draw { game.restart! }
    end

    it "not a claim being taken" do
      game.try_claim!(alice)
      expect(bot_jobs).to be_empty
    end

    it "not a No Set call or its refusal" do
      bob = create_player(game, name: "Bob", last_seen_at: Time.current)
      game.call_no_set!(alice)
      game.refuse_no_set!(bob)
      expect(bot_jobs).to be_empty
    end

    it "not once the room ends" do
      game.update!(deck: [])
      claim = game.try_claim!(alice)
      game.update!(board: set_ids(game.reload))
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear
      claim.submit!(set_ids(game.reload))
      ClearClaimFlashJob.perform_now(claim)
      expect(game.reload).to be_ended
      expect(bot_jobs).to be_empty
    end
  end
end
