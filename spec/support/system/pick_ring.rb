# Shared by spec/system/pick_ring/: another player's picks as a ring in their color on the
# big screen and the other player screens (SPEC §11, Everyone else sees the picks, live;
# DESIGN v12, Components > Pick ring).
RSpec.shared_context "pick ring" do
  include_context "big screen theme"
  include CallerShadeTables

  def big_ring = "#board [data-board-card][data-pick-ring]"

  def player_ring = "[data-board] [data-pick-ring]"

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

  # The wrapper's --caller, swapped in place, to read the ring a color gives.
  def caller_color!(selector, hex)
    page.execute_script("document.querySelector(#{selector.to_json}).style.setProperty('--caller', #{hex.to_json})")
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
    visit root_path
    click_button "Start a game"
    expect(page).to have_current_path(%r{\A/games/\w+/players/join\z})
    code = current_path.split("/")[2]
    fill_in "player[name]", with: "Alice"
    all("label.cursor-pointer").first.click
    click_button "Join"
    expect(page).to have_current_path(game_controller_path(code))

    room = Game.find_by!(code: code)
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
