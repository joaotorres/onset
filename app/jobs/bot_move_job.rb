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

      set = game.board_cards.combination(3).select { |trio| Card.valid_set?(*trio) }
        .sample(random: Player.bot_random)
      return unless set

      claim = game.try_claim!(bot)
      return unless claim

      claim.update!(card_ids: set.map(&:id))
      BotSubmitJob.set(wait: SUBMIT_AFTER).perform_later(claim)
    end
  end
end
