# SPEC, TV screen: a room's screen for a TV's own browser, however old, with a layout, stylesheet and markup of
# its own. `new` is the start page at /tv, whose Room code goes in a plain GET back to itself and whose Create a
# room is the POST `create`; `show` is the room at /tv/:code; `state` is the room alone, which its page (tv.js) asks
# for every second.
class TvsController < ApplicationController
  include CreatesRooms

  ROOM_NOT_FOUND = "Room not found"

  layout "tv"

  rate_limit(**ROOM_CREATION_LIMIT, only: :create, with: :refuse_create)
  rate_limit to: 300, within: 1.minute, only: :state, name: "tv_state", with: :refuse_over_limit
  # A request every second writes nothing: no session row and, with no layout, no cookie.
  skip_before_action :resume_session, only: :state

  # A code sent, blank included, is a submit: it keeps the card colors with it, whether the room is there or not.
  def new
    return unless params.key?(:code)

    choose_display_preference(:card_colors, params[:card_colors])
    code = params[:code].to_s.strip.upcase
    return redirect_to(tv_room_path(code)) if Game.exists?(code: code)

    flash.now[:alert] = ROOM_NOT_FOUND
  end

  # A Standard room with every option off, hosted by the first person to join and never by this browser, which gets
  # no host cookie: the options it sends, if any, are ignored.
  def create
    choose_display_preference(:card_colors, params[:card_colors])
    redirect_to tv_room_path(Game.create!(first_joiner_hosts: true).code)
  end

  def show
    @game = Game.find_by(code: params[:code])
    redirect_to tv_path, alert: ROOM_NOT_FOUND unless @game
  end

  # The same body, byte for byte, while nothing in the room changes: the page swaps the room when it differs.
  def state
    response.headers["Cache-Control"] = "no-store"
    game = Game.find_by(code: params[:code])
    return head(:not_found) unless game

    render partial: "tvs/room", formats: :html, locals: {game: game}
  end

  private

  def refuse_create
    choose_display_preference(:card_colors, params[:card_colors])
    @create_error = TOO_MANY_ROOMS
    render :new, status: :too_many_requests
  end

  def open_to_old_browsers? = true
end
