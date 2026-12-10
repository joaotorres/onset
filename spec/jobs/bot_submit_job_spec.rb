require "rails_helper"

# SPEC.md, AI opponent > How a bot plays (Its claim, It never votes); §12 `BotSubmitJob`; §11.
RSpec.describe BotSubmitJob do
  let(:game) { Game.create! }
  let!(:alice) { create_player(game, name: "Alice", last_seen_at: Time.current) }
  let!(:bot) { game.add_bot!("hard") }

  before do
    game.start!
    game.update!(board: (0..11).to_a, deck: (12..80).to_a)
    run_bot_move(bot)
  end

  let(:claim) { game.reload.current_claim }

  it "submits the bot's Set: +1 at once, the cards stay and draw nothing, then the deal draws for the bot" do
    picks = claim.card_ids
    timer = bot.reload.bot_timer

    expect { described_class.perform_now(claim) }.not_to have_enqueued_job(BotMoveJob)

    expect(claim.reload).to be_correct
    expect(bot.reload.score).to eq(1)
    game.reload
    expect(game.board & picks).to eq(picks)
    expect(game.claim_player_id).to be_nil
    expect(bot.locked_until).to be_nil

    expect { ClearClaimFlashJob.perform_now(claim) }.to have_enqueued_job(BotMoveJob).with(bot, timer + 1)
    game.reload
    expect(game.board & picks).to be_empty
    expect(game.board.size).to eq(12)
  end

  it "draws again at the deal for that bot alone, the other bots keeping their draw" do
    other = create_player(game, name: "Easy bot", bot_level: "easy")
    other_timer = other.reload.bot_timer
    timer = bot.reload.bot_timer

    described_class.perform_now(claim)
    expect { ClearClaimFlashJob.perform_now(claim) }.to have_enqueued_job(BotMoveJob).exactly(:once)

    expect(bot.reload.bot_timer).to eq(timer + 1)
    expect(other.reload.bot_timer).to eq(other_timer)
  end

  it "does nothing for a claim that is no longer current" do
    ExpireClaimJob.perform_now(claim)
    expect(claim.reload).to be_correct
    score = bot.reload.score
    described_class.perform_now(claim)
    expect(bot.reload.score).to eq(score)
  end

  it "never leaves a bot in any vote" do
    described_class.perform_now(claim)
    game.reload
    expect(game.no_set_voters).not_to include(bot.id)
    expect(game.no_set_refuser_id).not_to eq(bot.id)
  end
end
