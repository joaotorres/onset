# Shared by spec/system/tap_feedback/card_*: the card pressed ring (SPEC §8 Tap
# feedback; DESIGN v25, Components > Card pressed ring), an overlay on the
# card's wrapper whose face is never restyled.
RSpec.shared_context "card ring" do
  include_context "tap feedback"

  # Ada plays on her player screen against Ben and Cy, the board 12 cards.
  def ada_playing
    game = Game.create!
    join_as("Ada", swatch: 0, code: game.code)
    create_player(game, name: "Ben", last_seen_at: Time.current)
    create_player(game, name: "Cy", last_seen_at: Time.current)
    game.start!
    game.update!(board: (0...12).to_a, deck: (12..80).to_a)
    game
  end

  # The ring's overlay (the wrapper's ::after) and the face, in one round trip.
  def ring_of(element)
    page.evaluate_script(<<~JS, element)
      (function(el) {
        const a = getComputedStyle(el, "::after"), r = el.getBoundingClientRect()
        const svg = el.querySelector("svg"), face = getComputedStyle(svg)
        return {
          shown: a.content !== "none" && a.display !== "none",
          width: a.borderTopWidth, style: a.borderTopStyle, color: a.borderTopColor,
          box: [a.top, a.left, a.width, a.height], wrapper: [r.width, r.height],
          animation: a.animationName, shadow: getComputedStyle(el).boxShadow,
          face: [svg.outerHTML, face.opacity, face.filter, face.visibility, getComputedStyle(el.firstElementChild).opacity]
        }
      }).apply(null, arguments)
    JS
  end
end
