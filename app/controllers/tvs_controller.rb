# SPEC, TV screen: a room's screen for a TV's own browser, however old, with a layout, stylesheet and markup of
# its own. `new` is the code form at /tv, a plain GET back to itself; `show` is the room at /tv/:code.
class TvsController < ApplicationController
  ROOM_NOT_FOUND = "Room not found"

  layout "tv"

  # A code sent, blank included, is a submit: it keeps the card colors with it, whether the room is there or not.
  def new
    return unless params.key?(:code)

    choose_display_preference(:card_colors, params[:card_colors])
    code = params[:code].to_s.strip.upcase
    return redirect_to(tv_room_path(code)) if Game.exists?(code: code)

    flash.now[:alert] = ROOM_NOT_FOUND
  end

  def show
    @game = Game.find_by(code: params[:code])
    redirect_to tv_path, alert: ROOM_NOT_FOUND unless @game
  end

  private

  def open_to_old_browsers? = true
end
