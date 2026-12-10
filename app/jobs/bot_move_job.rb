# A bot's timer ran out (SPEC §12, AI opponent > How a bot plays, When it runs out): it acts only
# for the bot's latest draw while the room plays and no claim runs, calling SET! on a random Set on
# the board through the same lock a person's SET! takes. Meeting another bot's claim, it draws a new
# delay for itself; meeting a person's, it does nothing, since that claim's end draws for every bot.
class BotMoveJob < ApplicationJob
  SUBMIT_AFTER = 2.seconds

  queue_as :default

  def perform(bot, number)
    game = bot.game
    game.with_lock do
      return unless bot.reload.bot_timer == number && game.playing?
      return draw_again(bot) if game.found_set_showing?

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

    draw_again(bot)
  end

  # A found Set shows (frozen board): no claim can start, and the deal that ends it draws for every
  # bot (a bot's own Set, for that bot alone), so this bot draws a new delay for itself now.
  def draw_again(bot)
    Player.where(id: bot.id).raise_bot_timers.each { |drawn, number| drawn.enqueue_bot_move(number) }
  end
end
