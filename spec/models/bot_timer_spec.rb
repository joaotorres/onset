require "rails_helper"

# SPEC.md, AI opponent > How a bot plays (Its timer); §4 `Player` (`bot_timer`); §12 `BotMoveJob`.
RSpec.describe "Bot timers" do
  include ActiveSupport::Testing::TimeHelpers

  # The seam: each draw takes the lowest delay of its range, so the job's time is exact.
  let(:lowest) { Class.new { def rand(arg) = arg.is_a?(Range) ? arg.min : 0 }.new }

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

  def set_on_board = game.reload.board_cards.combination(3).find { |t| Card.valid_set?(*t) }.map(&:id)

  def non_set_on_board = game.reload.board_cards.combination(3).find { |t| !Card.valid_set?(*t) }.map(&:id)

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
      Player.bot_random = lowest
      bot = game.add_bot!("hard")
      expect { game.start! }.to have_enqueued_job(BotMoveJob).with(bot, 1).at(6.seconds.from_now)
    ensure
      Player.bot_random = Random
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
      game.add_bot!("hard")
      Game.transaction do
        game.start!
        raise ActiveRecord::Rollback
      end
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

    it "a person's correct claim (a Set removed)" do
      claim = game.try_claim!(alice)
      expect_new_draw { claim.submit!(set_on_board) }
    end

    it "a person's wrong claim" do
      claim = game.try_claim!(alice)
      expect_new_draw { claim.submit!(non_set_on_board) }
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
      game.update!(board: set_on_board)
      ActiveJob::Base.queue_adapter.enqueued_jobs.clear
      claim.submit!(set_on_board)
      expect(game.reload).to be_ended
      expect(bot_jobs).to be_empty
    end
  end
end
