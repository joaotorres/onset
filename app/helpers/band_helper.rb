# The announcement band's choices and words (SPEC §8, Big screen, Announcement band), one source for the big
# screen's band and the TV screen's.
module BandHelper
  # What each headline says after the player's name; Wrong and Time's up put a "·" between the two.
  BAND_WORDS = {
    found: "found a Set", expired: "Time's up!", wrong: "Wrong!", claiming: "is calling SET!",
    no_set: "called No Set", refused: "says there's a Set", forfeited: "forfeited"
  }.freeze

  BAND_IDLE = "Spot a Set? Hit SET! on your screen."

  # The panel to show and the player its headline names, nil when none shows. A resolved claim comes first.
  # Asked once per render: the refusal and the forfeit notice end by the clock.
  def band_panel(game, flash_claim)
    if flash_claim
      panel = if flash_claim.correct? then :found
      elsif flash_claim.expired? then :expired
      else :wrong
      end
      return [panel, flash_claim.player]
    end
    return unless game.playing?
    return [:claiming, game.claiming_player] if game.claim_active?
    return [:no_set, game.no_set_caller] if game.no_set_active?
    return [:refused, game.no_set_refuser] if game.no_set_blocked?

    forfeiter = game.forfeit_notice
    [:forfeited, forfeiter] if forfeiter
  end

  def band_subline(panel, flash_claim)
    case panel
    when :no_set then "Agree on your screen, or find one first"
    when :refused then "No Set is back when the ring runs out"
    when :wrong, :expired then "#{claim_miss_reason(flash_claim)} · locked out for #{flash_claim.lockout_seconds} seconds"
    end
  end

  # The point a resolved claim won or cost, nil when none did or the room hides its scores.
  def band_points(game, flash_claim)
    return unless flash_claim && game.scores_visible?
    return "+1" if flash_claim.correct?

    "−1" if flash_claim.penalized?
  end

  # Why a wrong or expired claim missed.
  def claim_miss_reason(claim)
    return "Not a Set" unless claim.expired?

    picked = claim.card_ids&.size || 0
    picked.zero? ? "No cards picked" : "#{pluralize(picked, "card")} picked, not 3"
  end
end
