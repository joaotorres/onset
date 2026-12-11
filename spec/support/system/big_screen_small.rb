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
