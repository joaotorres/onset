module TrackingHelper
  # Events for the track controller to send once, as [name, props] pairs.
  def tracked_events_tag(events)
    tag.div(hidden: true, data: {controller: "track", track_events_value: events.to_json}) if events.present?
  end

  # The game state events a player screen sends (game_events_controller.js).
  # Every player's screen keeps track of the status; only the person at the
  # top of the standings reports (a bot has no screen), so each event is
  # counted once.
  def game_events_tag(game, player)
    tag.div(hidden: true, data: {
      controller: "game-events",
      game_events_code_value: game.code,
      game_events_status_value: game.status,
      game_events_reporter_value: reporter(game) == player,
      game_events_props_value: game_event_props(game).to_json
    })
  end

  private

  # Join order while scores are hidden: a flag on the leader would give the lead away in the page source (SPEC, Hide scores).
  def reporter(game)
    game.scoreboard_players.find { |p| !p.bot? }
  end

  def game_event_props(game)
    props = {mode: game.mode, hide_scores: game.hide_scores, deck_levels: game.deck_levels, win_by_two: game.win_by_two, player_count: game.players.size, bot_count: game.players.to_a.count(&:bot?)}
    return props unless game.ended?

    props.merge(end_reason: end_reason(game), is_tie: game.winner.nil?)
  end

  # The props of the game_forfeited event, fired as the player taps Forfeit (SPEC, Forfeit):
  # ends_game is whether the forfeit leaves fewer than two in play or no person.
  def game_forfeited_props(game, player)
    others = game.players.select { |p| p.in_play? && p.id != player.id }
    {mode: game.mode, hide_scores: game.hide_scores, deck_levels: game.deck_levels, player_count: game.players.size,
     ends_game: others.size < 2 || others.none? { |p| !p.bot? }}
  end

  # What ended the room, told from its ended state, never from the final scores (SPEC §17): a forfeit
  # leaves fewer than two or no person in play; else only the quick-win rule ends a room whose deck
  # still holds cards; else the deck ran out, a win at the very deal that empties it included.
  def end_reason(game)
    in_play = game.players.select(&:in_play?)
    if in_play.size < 2 || in_play.none? { |p| !p.bot? }
      "forfeit"
    elsif game.quick? && game.deck.any?
      "quick_win"
    else
      "deck_exhausted"
    end
  end
end
