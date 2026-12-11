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

# What breaks the waiting state on a small window (SPEC §8 Big screen, Small windows; DESIGN v22, Screens > Big
# screen, Small windows, the parts): the hero, the pills and the start row outside #board or over each other, a pill
# part cut or outside its pill, a pill without its dot or a ready one without its ✓, a bot's pill without its mark and
# controls, a pill name over one line, the QR under 160px, the join link over one line or wider than its tile, a word
# broken across lines in the hero or the start row, Start game and its line on two rows, the add-bot buttons' words
# wider than their buttons.
SMALL_WAITING_MISFITS_JS = <<~JS.freeze
  () => {
    const out = []
    const box = e => e.getBoundingClientRect()
    const inside = (r, s) => r.left >= s.left - 0.5 && r.right <= s.right + 0.5 && r.top >= s.top - 0.5 && r.bottom <= s.bottom + 0.5
    const board = box(document.querySelector("#board"))
    const blocks = {hero: "[data-hero]", pills: "#board ul", start: "#start_button"}
    const rects = Object.fromEntries(Object.entries(blocks).map(([k, s]) => [k, box(document.querySelector(s))]))
    Object.entries(rects).forEach(([k, r]) => { if (!inside(r, board)) out.push(`${k} ${r.top}..${r.bottom} outside the board ${board.top}..${board.bottom}`) })
    if (rects.hero.bottom > rects.pills.top + 0.5) out.push("hero over the pills")
    if (rects.pills.bottom > rects.start.top + 0.5) out.push("pills over the start row")
    document.querySelectorAll("[data-hero] *").forEach(e => {
      const r = box(e)
      if (r.width === 0 && r.height === 0) return
      if (!inside(r, rects.hero)) out.push(`${e.tagName} ${e.textContent.trim().slice(0, 20)} outside the hero`)
    })
    document.querySelectorAll("#board li").forEach(li => {
      const pill = box(li)
      const name = li.querySelector("[data-pill-name]")
      const parts = [...li.querySelectorAll("[data-pill-part], [data-bot-mark], [data-level-control], [data-remove-bot-button]")]
      parts.forEach(part => {
        const r = box(part)
        if (r.width <= 0 || !inside(r, pill)) out.push(`a part of ${name.textContent}'s pill ${r.left}..${r.right} outside ${pill.left}..${pill.right}`)
      })
      if (!li.querySelector("[data-pill-part]")) out.push(`${name.textContent} has no dot`)
      if (!li.textContent.includes("✓") && !li.classList.contains("text-gray-400")) out.push(`${name.textContent} is ready with no ✓`)
      if (li.querySelector("[data-bot-mark]") && !(li.querySelector("[data-level-control]") && li.querySelector("[data-remove-bot-button]"))) out.push(`${name.textContent} lacks a control`)
      const ns = getComputedStyle(name)
      if (box(name).height > parseFloat(ns.lineHeight) + 0.5) out.push(`pill name ${name.textContent} over one line`)
      if (name.scrollWidth > name.clientWidth && ns.textOverflow !== "ellipsis") out.push(`pill name ${name.textContent} cut with no ellipsis`)
    })
    const tile = box(document.querySelector("[data-qr-tile]"))
    const qr = box(document.querySelector("[data-qr-tile] svg"))
    if (qr.width < 160 || qr.height < 160) out.push(`QR ${qr.width}x${qr.height}`)
    const link = document.querySelector("[data-join-here]")
    const lr = box(link), ls = getComputedStyle(link)
    if (lr.height > parseFloat(ls.lineHeight) + 0.5) out.push(`link ${lr.height}px tall, over one line`)
    if (lr.width > tile.width + 0.5) out.push(`link ${lr.width}px wider than its ${tile.width}px tile`)
    if (lr.top < tile.bottom - 0.5) out.push("link over its tile")
    if (parseFloat(ls.fontSize) > tile.width / 13.8 + 0.01) out.push(`link font ${ls.fontSize} over ${tile.width / 13.8}`)
    ;["[data-hero]", "#start_button"].forEach(s => {
      const walker = document.createTreeWalker(document.querySelector(s), NodeFilter.SHOW_TEXT)
      for (let node = walker.nextNode(); node; node = walker.nextNode()) {
        for (const m of node.textContent.matchAll(/\\S+/g)) {
          const range = document.createRange()
          range.setStart(node, m.index)
          range.setEnd(node, m.index + m[0].length)
          const tops = new Set([...range.getClientRects()].filter(r => r.width > 0).map(r => Math.round(r.top)))
          if (tops.size > 1) out.push(`"${m[0]}" broken across lines`)
        }
      }
    })
    const button = box(document.querySelector("#start_game_button"))
    const line = document.querySelector("#start_button p")
    const pr = box(line)
    if (pr.top < button.top - 0.5 || pr.bottom > button.bottom + 0.5) out.push(`start line ${pr.top}..${pr.bottom} off the button's row ${button.top}..${button.bottom}`)
    if (pr.right > rects.start.right + 0.5 || pr.right > board.right + 0.5) out.push("start line past the board")
    document.querySelectorAll("#room_tile [id^=add_bot_]:not(#add_bot_full)").forEach(b => {
      if (b.scrollWidth > b.clientWidth + 0.5) out.push(`${b.id} words ${b.scrollWidth}px in ${b.clientWidth}px`)
    })
    return out
  }
JS

# The waiting room the small-window waiting specs draw (SPEC §8 Big screen, Small windows): 8 players of 20-character
# names, the last 3 bots, Hide scores and Deck levels on, every person ready.
RSpec.shared_context "small waiting" do
  include_context "small big screen"

  def wait_long_names(bots: 3, ready: true)
    players = LONG_NAMES.each_with_index.map do |name, i|
      create_player(game, name: name, last_seen_at: Time.current, bot_level: ((i >= LONG_NAMES.size - bots) ? :medium : nil))
    end
    game.update!(hide_scores: true, deck_levels: true, start_voters: ready ? players.map(&:id) : [])
  end

  def waiting_small_misfits = page.evaluate_script("(#{SMALL_WAITING_MISFITS_JS})()")
end

# What breaks the ended state on a small window (SPEC §8 Big screen, Small windows; DESIGN v22, Screens > Big screen,
# Small windows, the parts: Ended): "Game over", the headline, a podium column, Play again or the link outside #board
# or over the next part; the headline over two lines or the name over one; a podium name over one line or cut with no
# ellipsis; a podium column's ★, name, bot mark, points or bar outside it.
SMALL_ENDED_MISFITS_JS = <<~JS.freeze
  () => {
    const out = []
    const box = e => e.getBoundingClientRect()
    const inside = (r, s) => r.left >= s.left - 0.5 && r.right <= s.right + 0.5 && r.top >= s.top - 0.5 && r.bottom <= s.bottom + 0.5
    const board = box(document.querySelector("#board"))
    const parts = ["#board > p", "#board h2", "[data-podium]", "#board form", "#main_screen_link"]
    const rects = parts.map(s => [s, document.querySelector(s)]).map(([s, e]) => [s, e && box(e)])
    rects.forEach(([s, r]) => {
      if (!r) return out.push(`no ${s}`)
      if (r.height <= 0 || !inside(r, board)) out.push(`${s} ${r.left},${r.top}..${r.right},${r.bottom} outside the board ${board.left},${board.top}..${board.right},${board.bottom}`)
    })
    rects.slice(1).forEach(([s, r], i) => {
      const [p, q] = rects[i]
      if (r && q && q.bottom > r.top + 0.5) out.push(`${p} over ${s}`)
    })
    const head = document.querySelector("#board h2")
    const line = parseFloat(getComputedStyle(head).lineHeight)
    if (box(head).height > 2 * line + 1) out.push(`headline ${box(head).height}px, over two ${line}px lines`)
    const name = head.querySelector("[data-ended-name-text]")
    if (name) {
      const ns = getComputedStyle(name)
      if (box(name).height > line + 1) out.push(`headline name ${box(name).height}px, over one line`)
      if (name.scrollWidth > name.clientWidth && ns.textOverflow !== "ellipsis") out.push("headline name cut with no ellipsis")
    }
    document.querySelectorAll("[data-podium-column]").forEach(column => {
      const c = box(column)
      const pn = column.querySelector("[data-podium-name]")
      const ps = getComputedStyle(pn)
      if (box(pn).height > parseFloat(ps.lineHeight) + 1) out.push(`podium name ${pn.textContent} over one line`)
      if (pn.scrollWidth > pn.clientWidth && ps.textOverflow !== "ellipsis") out.push(`podium name ${pn.textContent} cut with no ellipsis`)
      column.querySelectorAll("*").forEach(e => {
        const r = box(e)
        if (r.width === 0 && r.height === 0) return
        if (!inside(r, c)) out.push(`${e.tagName} ${e.textContent.trim().slice(0, 20)} outside ${pn.textContent}'s column`)
      })
      column.querySelectorAll("[data-bot-mark]").forEach(m => { if (box(m).width <= 0) out.push(`${pn.textContent}'s bot mark hidden`) })
    })
    return out
  }
JS

# The ended room the small-window ended specs draw (SPEC §8 Big screen, Small windows): 8 players of 20-character names,
# the winner "MAXIMILIANO WOLFGANG" as on small-big-ended-p-light, or a tie, or a bot winner.
RSpec.shared_context "small ended" do
  include_context "small big screen"

  let(:winner_name) { "MAXIMILIANO WOLFGANG" }

  def end_long_names(tie: false, bot: false)
    names = [winner_name] + LONG_NAMES.drop(1)
    players = names.each_with_index.map do |name, i|
      create_player(game, name: name, last_seen_at: Time.current, score: 12 - i, bot_level: ((bot && i.zero?) ? :hard : nil))
    end
    players[1].update!(score: 12) if tie
    game.update!(status: :ended)
  end

  def ended_small_misfits = page.evaluate_script("(#{SMALL_ENDED_MISFITS_JS})()")

  # Every small window in dark and light: no page scroll, nothing over anything, every part inside the state area.
  def expect_ended_fits
    %w[dark light].each do |theme|
      emulate_color_scheme(theme)
      (SMALL_PORTRAIT + SMALL_LANDSCAPE).each do |width, height|
        at(width, height)
        misfits = small_misfits + ended_small_misfits
        expect(misfits).to eq([]), "at #{width}x#{height} in #{theme}: #{misfits}"
        expect(page).to have_css("[data-podium-column]", count: 3)
      end
    end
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
