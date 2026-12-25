# The waiting room's options, changed by its host (SPEC, Options while waiting). The host is the browser holding
# the room's host_game cookie, as for the bot controls.
class OptionsController < ApplicationController
  # SPEC.md §5, Rate limits: a count of its own. Declared before anything looks up the room, so a request for an
  # unknown code is counted too.
  rate_limit to: 30, within: 1.minute, by: :host_limit_key, name: "options", with: :refuse_over_limit

  def update
    game = Game.find_by!(code: params[:game_code])
    head :forbidden and return unless host?(game)

    # Ignored, still 204, unless the room is waiting and a value is one its option takes and does not have.
    game.change_options!(params.permit(*Game::OPTIONS))
    head :no_content
  end
end
