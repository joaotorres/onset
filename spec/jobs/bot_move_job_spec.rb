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

  def sets_on_board = game.reload.board_cards.combination(3).select { |t| Card.valid_set?(*t) }.map { |t| t.map(&:id) }

  it "claims for the bot with a random Set on the board when it is the latest draw" do
    described_class.perform_now(bot, latest)

    game.reload
    expect(game.claim_player_id).to eq(bot.id)
    claim = game.current_claim
    expect(claim.player).to eq(bot)
    expect(sets_on_board).to include(claim.card_ids)
  end

  it "chooses the Set through the seam" do
    Player.bot_random = Class.new { def rand(arg) = arg.is_a?(Range) ? arg.min : 0 }.new
    described_class.perform_now(bot, latest)
    expect(game.reload.current_claim.card_ids).to eq(sets_on_board.first)
  ensure
    Player.bot_random = Random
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

  it "does nothing for an older draw" do
    described_class.perform_now(bot, latest - 1)
    expect(game.reload).not_to be_claim_active
  end

  it "does nothing during a claim, and logs the lost race" do
    game.try_claim!(alice)
    allow(Rails.logger).to receive(:info)
    described_class.perform_now(bot, latest)
    expect(game.reload.claim_player_id).to eq(alice.id)
    expect(Rails.logger).to have_received(:info).with(/\Anear_tie game=#{game.code} winner=#{alice.id} loser=#{bot.id} late_ms=-?\d+\z/)
  end

  it "does nothing once the room has ended" do
    game.update!(status: :ended)
    described_class.perform_now(bot, latest)
    expect(game.reload.claims).to be_empty
  end

  it "does nothing with no Set on the board" do
    # Greedy: take each card that makes no Set with two already taken.
    no_set_board = (0..80).each_with_object([]) do |id, taken|
      taken << id unless taken.combination(2).any? { |a, b| Card.valid_set?(Card.new(a), Card.new(b), Card.new(id)) }
    end.first(12)
    game.update!(board: no_set_board)
    described_class.perform_now(bot, latest)
    expect(game.reload.claims).to be_empty
  end

  it "loses to a person's SET! that took the lock first" do
    claim = game.try_claim!(alice)
    expect { described_class.perform_now(bot, latest) }.not_to change { game.reload.claims.count }
    expect(game.current_claim).to eq(claim)
  end
end
