# A forfeit's notice is over (SPEC, Forfeit, The notice): rebroadcast so it goes from the band and every
# status slot. No write: Game#forfeit_notice reads the clock, so a later forfeit's notice shows on.
class ClearForfeitNoticeJob < ApplicationJob
  queue_as :default

  def perform(game)
    game.reload
    game.broadcast_game_state if game.playing?
  end
end
