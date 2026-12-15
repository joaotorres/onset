# The sentences a game screen's live region reads (SPEC Shared: 8. Views & UX, Announcements): each panel's
# own words without what moves on its own (seconds, votes, picks, the hint), and no "+1" or "−1" while
# scores are hidden. Rendered into data-announce inside the hook root; the announcer controller reads it.
module AnnouncementsHelper
  # The live region itself: one per game screen, outside every hook root, empty at load. `root` is the
  # id of the hook root whose redraws carry the sentence.
  def live_region_tag(root)
    tag.div("", role: "status", class: "sr-only",
      data: {controller: "announcer", announcer_root_value: root, action: "announcer:say@window->announcer#say"})
  end

  # The player screen's status slot, by the variant the slot renders.
  def status_announcement(game, player, variant)
    case variant
    when :claim then "Your SET! Tap 3 cards"
    when :other then "#{game.claiming_player.name} is calling SET!"
    when :no_set then "No Set called by #{game.no_set_caller.name}"
    when :refused
      refuser = game.no_set_refuser
      (refuser == player) ? "You say there's a Set" : "#{refuser.name} says there's a Set"
    when :found
      finder = game.flash_claim.player
      "#{(finder == player) ? "You" : finder.name} found a Set#{", +1" if game.scores_visible?}"
    when :forfeit_notice then "#{game.forfeit_notice.name} forfeited"
    when :locked
      claim = player.lockout_claim
      "#{claim&.expired? ? "Time's up!" : "Wrong!"}#{" −1" if claim&.penalized? && game.scores_visible?}"
    end
  end

  # The player screen's waiting room (ticket 238): the room's size until the player votes, then the voted
  # line's words, as the screen's own line counts them. Alone, the vote is not offered.
  def waiting_announcement(game, player)
    total = game.players.size
    return "Waiting for more players to join" if total < 2
    return "Ready, waiting for #{game.ready_waiting_count} more" if game.start_voters.include?(player.id)

    "#{total} players in the room"
  end

  # The player screen's game over: the winner line as it reads, without the star and the bot mark, until the
  # player votes Play again; then the voted line's words (ticket 239).
  def game_over_announcement(game, player)
    return "Ready, waiting for #{game.play_again_waiting_count} more" if game.start_voters.include?(player.id)

    winner = game.winner
    return "Game over. Tied for first at #{game.standings.first&.score}" unless winner

    "Game over. #{(winner == player) ? "You win" : "#{winner.name} wins"} with #{winner.score}"
  end

  # The big screen's game over: the headline's words.
  def big_game_over_announcement(game)
    winner = game.winner
    "Game over. #{winner ? "#{winner.name} wins" : "It's a tie"}"
  end

  # The big screen's band for a resolved claim: headline, reason and point.
  def result_announcement(game, claim)
    name = claim.player.name
    return "#{name} found a Set#{", +1" if game.scores_visible?}" if claim.correct?

    point = (claim.penalized? && game.scores_visible?) ? ", −1" : ""
    locked = "locked out for #{claim.lockout_seconds} seconds"
    if claim.expired?
      picked = claim.card_ids&.size || 0
      reason = picked.zero? ? "No cards picked" : "#{pluralize(picked, "card")} picked, not 3"
      "#{name}, Time's up! #{reason}, #{locked}#{point}"
    else
      "#{name}, Wrong! Not a Set, #{locked}#{point}"
    end
  end
end
