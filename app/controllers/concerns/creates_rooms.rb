# What creating a room on the landing and on the TV screen share, and the host's cookie and event, which a TV
# room's first join also writes (SPEC, TV screen > Who hosts it).
module CreatesRooms
  # SPEC §5, Rate limits, Room creation: one count for both places.
  ROOM_CREATION_LIMIT = {to: 10, within: 1.minute, scope: "room_creation"}.freeze
  TOO_MANY_ROOMS = "Too many new games. Try again in a minute."

  private

  # Makes this browser the room's host (SPEC §5).
  def host_room(game)
    cookies.encrypted[:host_game] = {value: game.code, httponly: true, same_site: :lax}
  end

  def track_game_created(game, bot_level:, created_from:)
    track_event("game_created", mode: game.mode, hide_scores: game.hide_scores, deck_levels: game.deck_levels, win_by_two: game.win_by_two, bot_level:, created_from:)
  end
end
