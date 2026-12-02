# Bot draws in specs (SPEC.md, AI opponent > How a bot plays).
module BotDraws
  LOWEST = Class.new { def rand(arg) = arg.is_a?(Range) ? arg.min : 0 }.new

  # Every draw takes the lowest delay of its range, and the seam is put back after.
  def with_lowest_bot_draws
    Player.bot_random = LOWEST
    yield
  ensure
    Player.bot_random = Random
  end

  # Runs the bot's latest draw now.
  def run_bot_move(bot) = BotMoveJob.perform_now(bot, bot.reload.bot_timer)
end

%i[model job request system].each do |type|
  RSpec.configure { |config| config.include BotDraws, type: type }
end
