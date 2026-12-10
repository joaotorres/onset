# The host's bot controls (SPEC, AI opponent). The host is the browser holding
# the room's host_game cookie, checked on every action as Start game checks it.
class BotsController < ApplicationController
  # SPEC.md §5, Rate limits: adding, changing a level and removing are one count, apart from Start game and Play again's.
  # Declared before anything looks up the room, so a request for an unknown code is counted too.
  rate_limit to: 30, within: 1.minute, by: :host_limit_key, name: "bots", with: :refuse_over_limit

  def create
    game = Game.find_by!(code: params[:game_code])
    head :forbidden and return unless host?(game)

    # Ignored, still 204, unless the room is waiting, the level is one of the three and a color is free.
    game.add_bot!(params[:level])
    head :no_content
  end

  def update
    game = Game.find_by!(code: params[:game_code])
    head :forbidden and return unless host?(game)

    # Ignored, still 204, unless the room is waiting, the id is a bot of this room and the level is
    # one of the three and not the bot's own (SPEC, AI opponent > Changing a bot's level).
    game.change_bot_level!(params[:id], params[:level])
    head :no_content
  end

  def destroy
    game = Game.find_by!(code: params[:game_code])
    head :forbidden and return unless host?(game)

    # Ignored, still 204, unless the room is waiting and the id is a bot of this room.
    game.remove_bot!(params[:id])
    head :no_content
  end
end
