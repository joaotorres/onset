require "rails_helper"

# SPEC.md, AI opponent > How a bot plays (When it runs out, Its claim); §12 `BotMoveJob`; §6 Lost races are logged.
RSpec.describe BotMoveJob do
  let(:game) { Game.create! }
  let!(:alice) { create_player(game, name: "Alice", last_seen_at: Time.current) }
  let!(:bot) { game.add_bot!("hard") }

  before do
    game.start!
    game.update!(board: (0..11).to_a, deck: (12..80).to_a)
  end

  def latest = bot.reload.bot_timer

  def sets_on_board = Card.sets_among(game.reload.board_cards).map { |t| t.map(&:id) }.to_a

  it "claims for the bot with a random Set on the board when it is the latest draw" do
    described_class.perform_now(bot, latest)

    game.reload
    expect(game.claim_player_id).to eq(bot.id)
    claim = game.current_claim
    expect(claim.player).to eq(bot)
    expect(sets_on_board).to include(claim.card_ids)
  end

  it "chooses the Set through the seam" do
    with_lowest_bot_draws { described_class.perform_now(bot, latest) }
    expect(game.reload.current_claim.card_ids).to eq(sets_on_board.first)
  end

  it "enqueues the bot's submit 2 seconds after the claim, and the usual expiry" do
    expect { described_class.perform_now(bot, latest) }
      .to have_enqueued_job(BotSubmitJob).at(a_value_within(1).of(2.seconds.from_now))
      .and have_enqueued_job(ExpireClaimJob)
  end

  it "cancels a running No Set call" do
    game.call_no_set!(alice)
    described_class.perform_now(bot, latest)
    expect(game.reload).not_to be_no_set_active
    expect(game.claim_player_id).to eq(bot.id)
  end

  it "meeting a found Set showing draws a new delay for itself, and claims nothing" do
    claim = game.try_claim!(alice)
    claim.submit!(set_ids(game.reload))
    timer = latest
    expect { described_class.perform_now(bot, timer) }.to have_enqueued_job(BotMoveJob).with(bot, timer + 1).exactly(:once)
    expect(latest).to eq(timer + 1)
    expect(game.reload).not_to be_claim_active
  end

  it "does nothing for an older draw" do
    described_class.perform_now(bot, latest - 1)
    expect(game.reload).not_to be_claim_active
  end

  it "does nothing during a person's claim, and logs the lost race" do
    game.try_claim!(alice)
    timer = latest
    allow(Rails.logger).to receive(:info)
    expect { described_class.perform_now(bot, timer) }.not_to have_enqueued_job(BotMoveJob)
    expect(game.reload.claim_player_id).to eq(alice.id)
    expect(latest).to eq(timer)
    expect(Rails.logger).to have_received(:info).with(/\Anear_tie game=#{game.code} winner=#{alice.id} loser=#{bot.id} late_ms=-?\d+\z/)
  end

  it "draws a new delay for itself alone during another bot's claim, and logs the lost race" do
    other = create_player(game, name: "Medium bot", bot_level: "medium")
    game.try_claim!(other)
    timer = latest
    other_timer = other.reload.bot_timer
    allow(Rails.logger).to receive(:info)

    expect { described_class.perform_now(bot, timer) }
      .to have_enqueued_job(BotMoveJob).with(bot, timer + 1).exactly(:once)

    expect(latest).to eq(timer + 1)
    expect(other.reload.bot_timer).to eq(other_timer)
    expect(game.reload.claim_player_id).to eq(other.id)
    expect(Rails.logger).to have_received(:info).with(/\Anear_tie game=#{game.code} winner=#{other.id} loser=#{bot.id} late_ms=-?\d+\z/)
  end

  it "does nothing once the room has ended" do
    game.update!(status: :ended)
    described_class.perform_now(bot, latest)
    expect(game.reload.claims).to be_empty
  end

  it "does nothing with no Set on the board" do
    game.update!(board: set_free_ids.first(12))
    described_class.perform_now(bot, latest)
    expect(game.reload.claims).to be_empty
  end

  it "loses to a person's SET! that took the lock first" do
    claim = game.try_claim!(alice)
    expect { described_class.perform_now(bot, latest) }.not_to change { game.reload.claims.count }
    expect(game.current_claim).to eq(claim)
  end
end
