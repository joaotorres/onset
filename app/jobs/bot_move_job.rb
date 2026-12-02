# A bot's timer ran out (SPEC §12, AI opponent > How a bot plays): if it is still the bot's latest
# draw and the room is playing, the bot calls SET! on a random Set on the board, through the same
# lock a person's SET! takes. A call that meets a running claim loses and is logged as any lost SET!.
class BotMoveJob < ApplicationJob
  SUBMIT_AFTER = 2.seconds

  queue_as :default

  def perform(bot, number)
    game = bot.game
    game.with_lock do
      return unless bot.reload.bot_timer == number && game.playing?

      set = Card.sets_among(game.board_cards).to_a.sample(random: Player.bot_random)
      return unless set

      claim = game.try_claim!(bot)
      return redraw_after_bot_claim(bot, game) unless claim

      claim.update!(card_ids: set.map(&:id))
      BotSubmitJob.set(wait: SUBMIT_AFTER).perform_later(claim)
    end
  end

  private

  # The claim running is another bot's: its end restarts no one else, so this bot draws a new delay
  # for itself. A person's claim is left alone, since its end draws for every bot.
  def redraw_after_bot_claim(bot, game)
    return unless game.claiming_player&.bot?

    Player.where(id: bot.id).update_all("bot_timer = bot_timer + 1")
    bot.enqueue_bot_move(bot.reload.bot_timer)
  end
end
