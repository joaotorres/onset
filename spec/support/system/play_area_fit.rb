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

  def expect_inside_board(*selectors)
    board = rect("#board")
    expect(board["bottom"]).to be <= rect("#announcement")["top"]
    selectors.each do |selector|
      list = rects_of(selector)
      expect(list).not_to be_empty, "no #{selector}"
      list.each do |r|
        expect(r["top"]).to be >= board["top"] - 0.5, "#{selector} top #{r["top"]} above board #{board["top"]}"
        expect(r["bottom"]).to be <= board["bottom"] + 0.5, "#{selector} bottom #{r["bottom"]} below board #{board["bottom"]}"
      end
    end
  end

  def font_px(selector) = page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).fontSize")

  def height_of(selector) = rect(selector)["height"]
end

FIT_SIZES = [[1280, 720], [1366, 768], [1280, 800], [1440, 900], [1280, 1024]].freeze

# Twenty characters each, the most a name may have (SPEC §4 `Player`).
LONG_NAMES = ["Bartholomew Nakamura", "Alexandria Pemberton", "Konstantin Rasmussen", "Maximilian Fairweath",
  "Evangeline Montagues", "Jacqueline Delacroix", "Christopher Ashworth", "Gwendolyn Whitehorse"].freeze

# Every height step the stylesheet declares (HeightSteps), 1px either side,
# plus 720 to 1080 in steps of 10 (SPEC §8 Big screen, Fit: every height between the named windows).
SWEEP_HEIGHTS = HeightSteps.sweep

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
          box: box(li),
          row: ul.getBoundingClientRect().width, gap: gap,
          name: name.textContent, font: getComputedStyle(name).fontSize,
          scroll: name.scrollWidth, client: name.clientWidth, overflow: getComputedStyle(name).textOverflow,
          parts: [...li.querySelectorAll("[data-pill-part], [data-bot-mark]")].map(box)
        }
      })
    JS
  end

  # SPEC §8 Big screen, Fit: the cap, half the row under 1080px tall and a third from 1080px.
  def expect_pills_capped
    height = page.evaluate_script("window.innerHeight")
    pills.each do |pill|
      cap = (height < 1080) ? (pill["row"] - pill["gap"]).fdiv(2) : (pill["row"] - 2 * pill["gap"]).fdiv(3)
      expect(pill["box"]["width"]).to be <= cap + 0.5, "#{pill["name"]} #{pill["box"]["width"]}px wider than its #{cap}px cap at #{height}px tall"
    end
  end

  # Everything the waiting play area holds, checked in one script so a sweep stays fast.
  def waiting_misfits
    page.evaluate_script(<<~JS)
      (() => {
        const box = s => [...document.querySelectorAll(s)].map(e => e.getBoundingClientRect())
        const board = document.querySelector("#board").getBoundingClientRect()
        const band = document.querySelector("#announcement").getBoundingClientRect()
        const out = []
        if (board.bottom > band.top) out.push(`board ends ${board.bottom} under the band ${band.top}`)
        for (const s of ["[data-qr-tile]", "[data-join-here]", "[data-hero-text] > p", "#board li", "#start_button"]) {
          const list = box(s)
          if (!list.length) out.push(`no ${s}`)
          list.forEach(r => {
            if (r.top < board.top - 0.5 || r.bottom > board.bottom + 0.5) out.push(`${s} ${r.top}..${r.bottom} outside ${board.top}..${board.bottom}`)
          })
        }
        const qr = document.querySelector("[data-qr-tile] svg").getBoundingClientRect()
        if (qr.width < 160) out.push(`QR ${qr.width}px`)
        const link = document.querySelector("[data-join-here]")
        const line = parseFloat(getComputedStyle(link).lineHeight)
        if (link.getBoundingClientRect().height > line + 0.5) out.push("link wraps")
        const tile = document.querySelector("[data-qr-tile]").getBoundingClientRect().width
        const size = parseFloat(getComputedStyle(link).fontSize)
        if (size > tile / 13.8 + 0.5) out.push(`link font ${size}px over its ${tile}px tile's cap ${tile / 13.8}px`)
        return out
      })()
    JS
  end

  def expect_waiting_fits_at(width, height)
    resize(width, height)
    expect(waiting_misfits).to eq([]), "at #{width}x#{height}"
  end

  def expect_waiting_fits
    expect(page).to have_css("#start_button button")
    expect_inside_board("[data-qr-tile]", "[data-join-here]", "[data-hero-text] > p", "#board li", "#start_button")
    expect_join_link_under_qr
    expect_settings_in_corner
  end

  # SPEC §8 Big screen, Fit: the QR never under 160px, the link on one line under its tile, no wider than it.
  def expect_join_link_under_qr
    expect(rect("[data-qr-tile] svg")["width"]).to be >= 160
    link = rect("[data-join-here]")
    qr = rect("[data-qr-tile]")
    expect(link["top"]).to be >= qr["bottom"]
    expect(link["width"]).to be <= qr["width"], "link #{link["width"]}px wider than its #{qr["width"]}px tile"
    line = page.evaluate_script("parseFloat(getComputedStyle(document.querySelector('[data-join-here]')).lineHeight)")
    expect(link["height"]).to be <= line + 0.5, "link #{link["height"]}px tall, more than one #{line}px line"
    size = page.evaluate_script("parseFloat(getComputedStyle(document.querySelector('[data-join-here]')).fontSize)")
    expect(size).to be <= qr["width"] / 13.8 + 0.5, "link font #{size}px over the cap of its #{qr["width"]}px tile (#{qr["width"] / 13.8}px)"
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

  def expect_ended_fits
    expect(page).to have_button("Play again")
    expect_inside_board("#board > p", "#board h2", "#board .w-56", "#board form")
    headline = page.evaluate_script("(() => { const h = document.querySelector('#board h2'); return [h.scrollWidth, h.clientWidth, getComputedStyle(h).textOverflow, h.textContent]; })()")
    expect(headline[0]).to be <= headline[1]
    expect(headline[2]).not_to eq("ellipsis")
    expect(headline[3]).to include("Alexandria Pemberton")
    expect_settings_in_corner
  end

  # "Game over", the headline, the podium and Play again inside #board, in one script for the sweep.
  def ended_misfits
    page.evaluate_script(<<~JS)
      (() => {
        const board = document.querySelector("#board").getBoundingClientRect()
        const band = document.querySelector("#announcement").getBoundingClientRect()
        const out = []
        if (board.bottom > band.top) out.push(`board ends ${board.bottom} under the band ${band.top}`)
        for (const s of ["#board > p", "#board h2", "#board .w-56", "#board form"]) {
          const list = [...document.querySelectorAll(s)].map(e => e.getBoundingClientRect())
          if (!list.length) out.push(`no ${s}`)
          list.forEach(r => {
            if (r.top < board.top - 0.5 || r.bottom > board.bottom + 0.5) out.push(`${s} ${r.top}..${r.bottom} outside ${board.top}..${board.bottom}`)
          })
        }
        return out
      })()
    JS
  end
end
