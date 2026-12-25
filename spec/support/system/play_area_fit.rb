# Shared by spec/system/big_screen_fit/: elements inside #board's box (SPEC §8 Big screen, Fit).
RSpec.shared_context "play area fit" do
  include_context "big screen theme"

  def rects_of(selector)
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll(#{selector.to_json})].map(e => {
        const r = e.getBoundingClientRect()
        return {top: r.top, bottom: r.bottom, left: r.left, right: r.right}
      })
    JS
  end

  def inside_board_misfits(selectors) = page.evaluate_script("(#{INSIDE_BOARD_JS})(#{selectors.to_json})")

  def expect_inside_board(*selectors)
    expect(inside_board_misfits(selectors)).to eq([])
  end

  def font_px(selector) = page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).fontSize")

  def height_of(selector) = rect(selector)["height"]

  # The address players really open (SPEC §8 Big screen, Fit), wider than the test server's, in the waiting hero's
  # scan and rules lines. A visit brings the server's own back.
  def show_real_address(host = REAL_ADDRESS)
    page.execute_script(<<~JS, host)
      document.querySelector("[data-hero-scan] span").textContent = arguments[0]
      document.querySelector("[data-hero-rules] span").textContent = `${arguments[0]}/how-to-play`
    JS
  end
end

REAL_ADDRESS = "onset.joaotorr.es"

FIT_SIZES = [[1280, 720], [1366, 768], [1280, 800], [1440, 900], [1280, 1024]].freeze

# Given a list of selectors, what sits outside #board's box (SPEC §8 Big screen, Fit): the board ending under the
# band's top, a selector matching nothing, and each match's top or bottom more than 0.5px outside the board's.
INSIDE_BOARD_JS = <<~JS.freeze
  selectors => {
    const board = document.querySelector("#board").getBoundingClientRect()
    const band = document.querySelector("#announcement").getBoundingClientRect()
    const out = []
    if (board.bottom > band.top) out.push(`board ends ${board.bottom} under the band ${band.top}`)
    for (const s of selectors) {
      const list = [...document.querySelectorAll(s)].map(e => e.getBoundingClientRect())
      if (!list.length) out.push(`no ${s}`)
      list.forEach(r => {
        if (r.top < board.top - 0.5 || r.bottom > board.bottom + 0.5) out.push(`${s} ${r.top}..${r.bottom} outside ${board.top}..${board.bottom}`)
      })
    }
    return out
  }
JS

WAITING_INSIDE_BOARD = ["[data-qr-tile]", "[data-join-here]", "[data-hero-text] > p", "#board li", "#start_button"].freeze
ENDED_INSIDE_BOARD = ["#board > p", "#board h2", "#board .w-56", "#board form", "#main_screen_link"].freeze

# Twenty characters each, the most a name may have (SPEC §4 `Player`).
LONG_NAMES = ["Bartholomew Nakamura", "Alexandria Pemberton", "Konstantin Rasmussen", "Maximilian Fairweath",
  "Evangeline Montagues", "Jacqueline Delacroix", "Christopher Ashworth", "Gwendolyn Whitehorse"].freeze

# Every height step the stylesheet declares (HeightSteps), 1px either side,
# plus 720 to 1080 in steps of 10 (SPEC §8 Big screen, Fit: every height between the named windows).
SWEEP_HEIGHTS = HeightSteps.sweep

# The widths a room with option lines is swept at (SPEC §8 Big screen, Fit).
OPTION_LINE_WIDTHS = [1280, 1366, 1440, 1536].freeze

# Shared by big_screen_fit/waiting*_spec.rb: 8 players, 4 start votes in.
# A spec sets player_names for another room, and bot_count to make its last players bots.
RSpec.shared_context "waiting fit" do
  include_context "play area fit"

  let(:player_names) { Array.new(8) { |i| "Player #{i + 1}" } }
  let(:bot_count) { 0 }

  before do
    players = player_names.each_with_index.map do |name, i|
      bot = i >= player_names.size - bot_count
      create_player(game, name: name, last_seen_at: Time.current, bot_level: (bot ? :easy : nil))
    end
    game.update!(start_voters: players.first(4).map(&:id))
  end

  # Every pill's box and the parts that must show in full, at the current window.
  def pills
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("#board li")].map(li => {
        const box = e => { const r = e.getBoundingClientRect(); return {top: r.top, bottom: r.bottom, left: r.left, right: r.right, width: r.width, height: r.height} }
        const name = li.querySelector("[data-pill-name]")
        const ul = li.parentElement
        const gap = parseFloat(getComputedStyle(ul).columnGap)
        return {
          box: box(li), bot: !!li.querySelector("[data-bot-mark]"),
          row: ul.getBoundingClientRect().width, gap: gap,
          name: name.textContent, font: getComputedStyle(name).fontSize,
          scroll: name.scrollWidth, client: name.clientWidth, overflow: getComputedStyle(name).textOverflow,
          parts: [...li.querySelectorAll("[data-pill-part], [data-bot-mark], [data-level-control], [data-remove-bot-button]")].map(box)
        }
      })
    JS
  end

  # SPEC §8 Big screen, Fit: the dot, the check, the bot mark and the remove control always show in full on a pill.
  def expect_pill_parts_whole
    pills.each do |pill|
      pill["parts"].each do |part|
        expect(part["width"]).to be > 0, "a part of #{pill["name"]}'s pill has no width"
        expect(part["left"]).to be >= pill["box"]["left"] - 0.5, "a part of #{pill["name"]}'s pill starts left of it"
        expect(part["right"]).to be <= pill["box"]["right"] + 0.5, "a part of #{pill["name"]}'s pill ends right of it"
        expect(part["top"]).to be >= pill["box"]["top"] - 0.5, "a part of #{pill["name"]}'s pill starts above it"
        expect(part["bottom"]).to be <= pill["box"]["bottom"] + 0.5, "a part of #{pill["name"]}'s pill ends below it"
      end
    end
  end

  # SPEC §8 Big screen, Fit: the cap, half the row under 1080px tall and a third from 1080px, but half again
  # in a room with a bot on a window under 1440px wide.
  def expect_pills_capped
    width, height = page.evaluate_script("[window.innerWidth, window.innerHeight]")
    list = pills
    half = height < HeightSteps.step("h-under-1080") || (width < 1440 && list.any? { |pill| pill["bot"] })
    list.each do |pill|
      cap = half ? (pill["row"] - pill["gap"]).fdiv(2) : (pill["row"] - 2 * pill["gap"]).fdiv(3)
      expect(pill["box"]["width"]).to be <= cap + 0.5, "#{pill["name"]} #{pill["box"]["width"]}px wider than its #{cap}px cap at #{height}px tall"
    end
  end

  # Everything the waiting play area holds, checked in one script so a sweep stays fast.
  def waiting_misfits
    page.evaluate_script(<<~JS)
      (() => {
        const out = (#{INSIDE_BOARD_JS})(#{WAITING_INSIDE_BOARD.to_json})
        document.querySelectorAll("#board li").forEach(li => {
          const pill = li.getBoundingClientRect()
          li.querySelectorAll("[data-pill-part], [data-bot-mark], [data-level-control], [data-remove-bot-button]").forEach(part => {
            const r = part.getBoundingClientRect()
            if (r.width <= 0 || r.left < pill.left - 0.5 || r.right > pill.right + 0.5 || r.top < pill.top - 0.5 || r.bottom > pill.bottom + 0.5) out.push(`a pill part ${r.left}..${r.right} outside its pill ${pill.left}..${pill.right}`)
          })
        })
        return out
      })()
    JS
  end

  # The waiting room at every sweep height and 1100px, at each width, with the server's own address and then the real
  # one: what does not fit, by window. Emulated windows, since a resize takes most of a sweep's time.
  def option_line_misfits(lines:, widths: OPTION_LINE_WIDTHS)
    visit_big_screen
    expect(page).to have_css("[data-hero-option]", count: lines)
    [nil, REAL_ADDRESS].flat_map do |address|
      show_real_address if address
      widths.product(SWEEP_HEIGHTS + [1100]).filter_map do |w, h|
        emulate_viewport(w, h)
        misfits = waiting_misfits + hero_text_misfits
        "#{w}x#{h} #{address || "own address"}: #{misfits.join("; ")}" if misfits.any?
      end
    end
  end

  # SPEC §8 Big screen, Fit: from 1280x720 up, the rules line and the option lines never under 16px.
  def hero_text_misfits
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-hero-rules], [data-hero-option]")]
        .map(p => parseFloat(getComputedStyle(p).fontSize)).filter(size => size < 16).map(size => `hero text ${size}px`)
    JS
  end

  # SPEC §8 Big screen, Fit: the QR never under 160px, the link on one line under its tile, no wider than it,
  # its font at most the tile's width over 13.8.
  def join_link_misfits
    page.evaluate_script(<<~JS)
      (() => {
        const out = []
        const tile = document.querySelector("[data-qr-tile]").getBoundingClientRect()
        const link = document.querySelector("[data-join-here]")
        const box = link.getBoundingClientRect()
        const qr = document.querySelector("[data-qr-tile] svg").getBoundingClientRect()
        if (qr.width < 160) out.push(`QR ${qr.width}px`)
        if (box.top < tile.bottom - 0.5) out.push(`link top ${box.top} above its tile's bottom ${tile.bottom}`)
        if (box.width > tile.width + 0.5) out.push(`link ${box.width}px wider than its ${tile.width}px tile`)
        const style = getComputedStyle(link)
        const line = parseFloat(style.lineHeight)
        if (box.height > line + 0.5) out.push(`link ${box.height}px tall, more than one ${line}px line`)
        const size = parseFloat(style.fontSize)
        if (size > tile.width / 13.8 + 0.5) out.push(`link font ${size}px over its ${tile.width}px tile's cap ${tile.width / 13.8}px`)
        return out
      })()
    JS
  end

  # The join link's face and line, by height step (SPEC §8 Big screen, Fit): the default sans, 24px from 1080px up,
  # a 32/32/28/24/20px line at each step, and under 768px tall a column no taller than before the link's size was set by hand.
  # The steps come from the stylesheet (HeightSteps); the pixel values are SPEC's.
  def join_link_style_misfits
    lines = {
      steps: [["h-under-1010", 32], ["h-under-900", 28], ["h-under-768", 24]].map { |name, px| [HeightSteps.step(name), px] },
      base: 20
    }
    page.evaluate_script(<<~JS)
      (() => {
        const height = window.innerHeight
        const lines = #{lines.to_json}
        const link = document.querySelector("[data-join-here]")
        const style = getComputedStyle(link)
        const out = []
        const family = getComputedStyle(document.body).fontFamily
        if (style.fontFamily !== family) out.push(`link font ${style.fontFamily} is not the body's ${family}`)
        if (style.fontFamily === getComputedStyle(document.querySelector("[data-room-code]")).fontFamily) out.push("link uses the room code's font")
        if (height >= #{HeightSteps.step("h-under-1080")} && style.fontSize !== "24px") out.push(`link font ${style.fontSize} at ${height}px tall, not 24px`)
        const step = lines.steps.find(([from]) => height >= from)
        const want = step ? step[1] : lines.base
        if (parseFloat(style.lineHeight) !== want) out.push(`link line ${style.lineHeight} at ${height}px tall, not ${want}px`)
        if (height < #{HeightSteps.step("h-under-768")}) {
          const column = link.parentElement
          const tile = document.querySelector("[data-qr-tile]").getBoundingClientRect().height
          const gap = parseFloat(getComputedStyle(column).rowGap)
          const taller = column.getBoundingClientRect().height - (tile + gap + lines.base)
          if (taller > 0.5) out.push(`QR column ${taller}px taller than its tile, gap and a ${lines.base}px line at ${height}px tall`)
        }
        return out
      })()
    JS
  end

  def expect_waiting_fits_at(width, height)
    resize(width, height)
    expect(waiting_misfits + join_link_misfits + join_link_style_misfits).to eq([]), "at #{width}x#{height}"
  end

  def expect_waiting_fits
    expect(page).to have_css("#start_button button")
    expect_inside_board(*WAITING_INSIDE_BOARD)
    expect_pill_parts_whole
    expect_join_link_under_qr
    expect_settings_in_corner
  end

  def expect_join_link_under_qr
    expect(join_link_misfits).to eq([])
    expect(join_link_style_misfits).to eq([])
  end
end

# Shared by big_screen_fit/ended*_spec.rb: 8 players, a long winner name, ended.
RSpec.shared_context "ended fit" do
  include_context "play area fit"

  before do
    players = add_players(8)
    players[0].update!(name: "Alexandria Pemberton", score: 9)
    players[1].update!(name: "Samuel Wainwright", score: 7)
    players[2].update!(name: "Priya Ramanathan", score: 5)
    game.update!(status: :ended)
  end

  # A 20-character capitals name the headline wraps to two lines at 1280px wide (measured at 1280x720:
  # 744px of room, "WILLIAM WOODWARD MMM wins" 96px tall; "Maximilian Fairweath wins" 608px, 48px, one line).
  let(:wrapping_winner) { "WILLIAM WOODWARD MMM" }

  def name_winner(name) = game.players.order(:id).first.update!(name: name)

  def expect_ended_fits(winner = "Alexandria Pemberton")
    expect(page).to have_button("Play again")
    expect_inside_board(*ENDED_INSIDE_BOARD)
    expect(rect("#main_screen_link")["top"]).to be >= rect("#board form")["bottom"]
    headline = page.evaluate_script("(() => { const h = document.querySelector('#board h2'); return [h.scrollWidth, h.clientWidth, getComputedStyle(h).textOverflow, h.textContent]; })()")
    expect(headline[0]).to be <= headline[1]
    expect(headline[2]).not_to eq("ellipsis")
    expect(headline[3]).to include(winner)
    expect_settings_in_corner
  end

  # "Game over", the headline, the podium and Play again inside #board.
  def ended_misfits = inside_board_misfits(ENDED_INSIDE_BOARD)
end

PLAYING_SIZES = [[1280, 720], [1366, 768], [1280, 800], [1440, 900], [1280, 1024], [1280, 1080], [1920, 1080]].freeze

# Shared by big_screen_fit/playing_spec.rb: the card grid of a playing game (SPEC §10 Big screen grid).
RSpec.shared_context "playing fit" do
  include_context "play area fit"

  def start_with_cards(count)
    add_players(2)
    game.start!
    game.update!(board: (0...count).to_a, deck: (count..80).to_a)
  end

  # Every card inside #board and left of the rail, under the deck line, above the band, one 5:7 size, never over 240px.
  def card_misfits
    page.evaluate_script(<<~JS)
      (() => {
        const r = s => document.querySelector(s).getBoundingClientRect()
        const board = r("#board"), rail = r("aside"), band = r("#announcement"), deck = r("#board > p")
        const cards = [...document.querySelectorAll("#board [data-board-card]")].map(e => e.getBoundingClientRect())
        const out = []
        if (!cards.length) out.push("no cards")
        cards.forEach(c => {
          if (c.left < board.left - 0.5) out.push(`card left ${c.left} < board ${board.left}`)
          if (c.right > board.right + 0.5) out.push(`card right ${c.right} > board ${board.right}`)
          if (c.right > rail.left + 0.5) out.push(`card right ${c.right} > rail ${rail.left}`)
          if (c.bottom > band.top + 0.5) out.push(`card bottom ${c.bottom} > band ${band.top}`)
          if (c.top < deck.bottom - 0.5) out.push(`card top ${c.top} < deck line ${deck.bottom}`)
          if (Math.abs(c.width / c.height - 5 / 7) > 0.01) out.push(`ratio ${c.width / c.height}`)
          if (c.height > 240.5) out.push(`height ${c.height} > 240`)
          if (Math.abs(c.height - cards[0].height) > 0.5) out.push("sizes differ")
        })
        const over = (#{OVERFLOW_JS})()
        if (over.some(n => n !== 0)) out.push(`overflow ${over}`)
        return out
      })()
    JS
  end
end
