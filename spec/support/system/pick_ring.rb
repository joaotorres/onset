# Shared by spec/system/pick_ring/: a claim's picks wear the claim border, yellow, on the
# big screen and every player screen, the claimer's own included, and red once the claim
# resolves wrong (SPEC §11, Everyone else sees the picks live, The result on the board;
# DESIGN v19, Components > Claim border).
RSpec.shared_context "pick ring" do
  include_context "big screen theme"
  include CallerShadeTables

  def big_ring = "#board [data-board-card][data-claim-border]"

  def player_ring = "[data-board] [data-claim-border]"

  def big_miss = "#board [data-board-card][data-claim-border='miss']"

  def player_miss = "[data-board] [data-claim-border='miss']"

  # The computed shadows of the first element matching the selector, top first:
  # [{"rgb" => [r, g, b], "spread" => px}, ...]. Colors go through a canvas, so oklch,
  # color-mix and rgb values compare alike.
  def shadows(selector)
    page.evaluate_script(<<~JS)
      ((el) => {
        const canvas = document.createElement("canvas")
        canvas.width = canvas.height = 1
        const ctx = canvas.getContext("2d", {willReadFrequently: true})
        const rgb = (c) => {
          ctx.clearRect(0, 0, 1, 1)
          ctx.fillStyle = "#000"
          ctx.fillStyle = c
          ctx.fillRect(0, 0, 1, 1)
          return [...ctx.getImageData(0, 0, 1, 1).data].slice(0, 3)
        }
        const s = getComputedStyle(el).boxShadow
        const parts = []
        let depth = 0, start = 0
        for (let i = 0; i < s.length; i++) {
          if (s[i] === "(") depth++
          else if (s[i] === ")") depth--
          else if (s[i] === "," && depth === 0) { parts.push(s.slice(start, i).trim()); start = i + 1 }
        }
        parts.push(s.slice(start).trim())
        return parts.map((p) => {
          const m = p.match(/^(.*?)\\s+(-?[\\d.]+)px\\s+(-?[\\d.]+)px\\s+(-?[\\d.]+)px\\s+(-?[\\d.]+)px/)
          return m ? {rgb: rgb(m[1]), spread: parseFloat(m[5])} : {raw: p}
        })
      })(document.querySelector(#{selector.to_json}))
    JS
  end

  # A Tailwind color as [r, g, b], as the page draws it.
  def page_rgb(name)
    page.evaluate_script(<<~JS)
      (() => {
        const canvas = document.createElement("canvas")
        canvas.width = canvas.height = 1
        const ctx = canvas.getContext("2d", {willReadFrequently: true})
        ctx.fillStyle = #{color(name).to_json}
        ctx.fillRect(0, 0, 1, 1)
        return [...ctx.getImageData(0, 0, 1, 1).data].slice(0, 3)
      })()
    JS
  end

  def hex_rgb(hex) = hex.delete("#").scan(/../).map(&:hex)

  def expect_rgb(actual, expected)
    expect(actual.zip(expected).map { |a, e| (a - e).abs }.max).to be <= 1, "expected #{actual} to be #{expected}"
  end

  # The gap then the ring: [gap rgb, gap spread, ring rgb, ring spread].
  def gap_and_ring(selector)
    gap, ring = shadows(selector)
    [gap["rgb"], gap["spread"], ring["rgb"], ring["spread"]]
  end

  # Jumps the arrival animation of the card at `selector` to its end, which it reaches 3 seconds in.
  def end_arrival(selector)
    ends_at = page.evaluate_script(<<~JS)
      (() => {
        const arrival = document.querySelector(#{selector.to_json}).getAnimations().find(a => a.animationName === "arrive")
        const { duration, iterations } = arrival.effect.getTiming()
        arrival.finish()
        return duration * iterations
      })()
    JS
    expect(ends_at).to eq(3000)
  end

  def dark! = emulate_color_scheme("dark")

  def rects(selector)
    page.evaluate_script("[...document.querySelectorAll(#{selector.to_json})].map(e => { const r = e.getBoundingClientRect(); return [r.left, r.top, r.width, r.height].map(n => Math.round(n * 100) / 100) })")
  end

  # A room playing on the big screen, claimed by its first player, who has picked the cards.
  def claim_on_big_screen(picks: [0, 5], players: 3, color: nil)
    people = Array.new(players) { |i| create_player(game, last_seen_at: Time.current, **((i.zero? && color) ? {color: color} : {})) }
    game.start!
    game.update!(board: (0..11).to_a, deck: (12..80).to_a)
    claim = game.try_claim!(people.first)
    claim.pick!(picks)
    claim
  end

  # Alice joins through the page and watches Bob's claim; returns Bob's claim.
  def watch_claim_as_alice(picks: [0, 5])
    room = host_joins(swatch: 0)
    code = room.code
    room.start!
    bob = create_player(room, name: "Bob", color: presets[1])
    room.update!(board: (0..11).to_a, deck: (12..80).to_a)
    claim = room.try_claim!(bob)
    claim.pick!(picks)
    visit game_controller_path(code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    claim
  end
end
