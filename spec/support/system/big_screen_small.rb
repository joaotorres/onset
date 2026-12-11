# Shared by spec/system/big_screen_small/: the big screen under 1280x720 (SPEC §8 Big screen, Small windows;
# DESIGN v22, Shared: Rules added in v22). Every size is emulated, so phones under 500px are reached too.
SMALL_PORTRAIT = [[360, 640], [375, 667], [390, 844], [640, 800], [768, 1024]].freeze
SMALL_LANDSCAPE = [[640, 360], [667, 375], [844, 390], [1280, 600], [1024, 768]].freeze

# What breaks a small window's layout, in one script so a sweep stays fast: page scroll, two parts
# overlapping, a scoreboard row out of sight or not one line, a card outside the board or under the band.
SMALL_MISFITS_JS = <<~JS.freeze
  () => {
    const out = []
    const box = e => e.getBoundingClientRect()
    const width = window.innerWidth, height = window.innerHeight
    const root = document.documentElement, main = document.querySelector("main")
    const over = [root.scrollHeight - height, root.scrollWidth - width, main.scrollHeight - main.clientHeight]
    if (over.some(n => n !== 0)) out.push(`overflow ${over}`)
    const parts = {
      players: document.querySelector("#scoreboard").parentElement,
      board: document.querySelector("#board"),
      band: document.querySelector("#announcement"),
      room: document.querySelector("#room_tile"),
      settings: document.querySelector('button[aria-label="Settings"]')
    }
    const rects = Object.fromEntries(Object.entries(parts).map(([k, e]) => [k, box(e)]))
    const names = Object.keys(rects)
    names.forEach((a, i) => names.slice(i + 1).forEach(b => {
      const r = rects[a], s = rects[b]
      if (r.height === 0 || s.height === 0) return
      if (r.left < s.right - 0.5 && s.left < r.right - 0.5 && r.top < s.bottom - 0.5 && s.top < r.bottom - 0.5) out.push(`${a} overlaps ${b}`)
    }))
    Object.entries(rects).forEach(([k, r]) => {
      if (r.left < -0.5 || r.top < -0.5 || r.right > width + 0.5 || r.bottom > height + 0.5) out.push(`${k} outside the window`)
    })
    const rows = [...document.querySelectorAll("#scoreboard > li:not([data-scores-note])")]
    rows.forEach(li => {
      const r = box(li)
      if (r.height <= 0 || r.top < rects.players.top - 0.5 || r.bottom > rects.players.bottom + 0.5 || r.right > rects.players.right + 0.5) out.push(`row ${li.textContent.trim()} out of the scoreboard`)
      const name = li.querySelector("[data-score-name]")
      if (name && box(name).height > parseFloat(getComputedStyle(name).lineHeight) + 0.5) out.push(`name ${name.textContent} on more than one line`)
    })
    const band = rects.band, board = rects.board
    if (board.bottom > band.top + 0.5 && band.height > 0) out.push(`board ends ${board.bottom} under the band ${band.top}`)
    document.querySelectorAll("#board [data-board-card]").forEach(c => {
      const r = box(c)
      if (r.left < board.left - 0.5 || r.right > board.right + 0.5 || r.top < board.top - 0.5 || r.bottom > board.bottom + 0.5) out.push(`card ${r.left},${r.top} outside the board`)
    })
    return out
  }
JS

RSpec.shared_context "small big screen" do
  include_context "playing fit"

  # 8 players of 20-character names, playing with this many cards.
  def play_long_names(cards: 18)
    LONG_NAMES.each { |name| create_player(game, name: name, last_seen_at: Time.current) }
    game.start!
    game.update!(board: (0...cards).to_a, deck: (cards..80).to_a)
  end

  def at(width, height) = emulate_viewport(width, height)

  def small_misfits = page.evaluate_script("(#{SMALL_MISFITS_JS})()")

  def card_sizes
    rects_of("#board [data-board-card]").map { |c| [c["right"] - c["left"], c["bottom"] - c["top"]] }
  end

  # The board's gap: the space between the first card and the one under it (the grid fills columns).
  def board_gap
    first, second = rects_of("#board [data-board-card]")
    second["top"] - first["bottom"]
  end
end

# The band's windows (DESIGN v22, Shared: Rules added in v22): 144px, a 112px window 450px tall, 80px.
BAND_WINDOWS = [[375, 667], [390, 844], [768, 1024], [800, 450], [667, 375], [640, 360], [844, 390]].freeze

# What breaks a compact band panel: a part outside the band, page scroll, a headline over two lines, the name not
# a one-line ellipsis on the headline's first line, a word broken across lines.
BAND_MISFITS_JS = <<~JS.freeze
  () => {
    const out = []
    const band = document.querySelector("#announcement").getBoundingClientRect()
    const root = document.documentElement, main = document.querySelector("main")
    const over = [root.scrollHeight - window.innerHeight, root.scrollWidth - window.innerWidth, main.scrollHeight - main.clientHeight]
    if (over.some(n => n !== 0)) out.push(`overflow ${over}`)
    if (!document.querySelector("#announcement [data-band-panel]")) out.push("no panel")
    document.querySelectorAll("#announcement *").forEach(e => {
      const r = e.getBoundingClientRect()
      if (r.width === 0 && r.height === 0) return
      if (r.left < band.left - 0.5 || r.right > band.right + 0.5 || r.top < band.top - 0.5 || r.bottom > band.bottom + 0.5) out.push(`${e.tagName} ${e.textContent.trim().slice(0, 20)} ${r.left},${r.top}..${r.right},${r.bottom} outside the band ${band.left},${band.top}..${band.right},${band.bottom}`)
    })
    const head = document.querySelector("#announcement [data-band-headline]")
    const line = parseFloat(getComputedStyle(head).lineHeight)
    const hr = head.getBoundingClientRect()
    if (hr.height > 2 * line + 1) out.push(`headline ${hr.height}px, over two ${line}px lines`)
    const name = head.querySelector("[data-band-name]")
    const ns = getComputedStyle(name), nr = name.getBoundingClientRect()
    if (ns.textOverflow !== "ellipsis" || ns.whiteSpace !== "nowrap" || ns.display !== "inline-block") out.push(`name ${ns.display} ${ns.whiteSpace} ${ns.textOverflow}`)
    if (nr.height > line + 1) out.push(`name ${nr.height}px, over one line`)
    if (Math.abs(nr.top - hr.top) > line / 2) out.push("name not on the first line")
    if (nr.right > hr.right + 0.5) out.push("name wider than the headline")
    const walker = document.createTreeWalker(document.querySelector("#announcement"), NodeFilter.SHOW_TEXT)
    for (let node = walker.nextNode(); node; node = walker.nextNode()) {
      for (const m of node.textContent.matchAll(/\\S+/g)) {
        const range = document.createRange()
        range.setStart(node, m.index)
        range.setEnd(node, m.index + m[0].length)
        const tops = new Set([...range.getClientRects()].filter(r => r.width > 0).map(r => Math.round(r.top)))
        if (tops.size > 1) out.push(`"${m[0]}" broken across lines`)
      }
    }
    return out
  }
JS

# The announcement band's panels on small windows (DESIGN v22): each state set up on the room of
# play_long_names, so the caller has a 20-character name.
RSpec.shared_context "small band panels" do
  include_context "small big screen"

  def band_misfits = page.evaluate_script("(#{BAND_MISFITS_JS})()")

  def band_caller = game.players.order(:id).first

  def claiming! = game.try_claim!(band_caller)

  def no_set!
    game.call_no_set!(band_caller)
    game.update!(no_set_voters: game.players.order(:id).first(3).map(&:id))
  end

  def refused! = game.update!(no_set_refuser_id: band_caller.id, no_set_refused_at: Time.current)

  def flash!(result, card_ids)
    claim = game.claims.create!(player: band_caller, result: result, card_ids: card_ids, penalized: result != :correct,
      started_at: Time.current, resolved_at: Time.current)
    game.update!(flash_claim_id: claim.id)
  end

  def correct! = flash!(:correct, [0, 1, 2])

  def wrong! = flash!(:wrong, [0, 1, 2])

  def time_up! = flash!(:expired, [0, 4])

  # Every band window in dark and light: the panel inside the band, its headline within two lines.
  def expect_panel_fits
    %w[dark light].each do |theme|
      emulate_color_scheme(theme)
      BAND_WINDOWS.each do |width, height|
        at(width, height)
        expect(band_misfits).to eq([]), "at #{width}x#{height} in #{theme}"
      end
    end
  end
end
