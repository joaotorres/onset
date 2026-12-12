require "rails_helper"

# SPEC.md §8 Player screen, state 1 Waiting (the roster, no page scroll); DESIGN v23: on the host's screen, with
# 8 players of whom 3 are bots and both option lines, the roster scrolls inside itself and every fixed part stays
# on screen; a focused level or remove control's outline shows whole inside the scroll box.
RSpec.describe "The host's waiting roster scrolling inside itself", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  let(:fixed) do
    ["#controller_status h2", "[data-option-line]", "[data-option-line] + [data-option-line]",
      "[role=group][aria-label='Add a bot']", "#ready_button", "#invite_link_button"]
  end

  def outline_clipped
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-roster] [id^=bot-level-], [data-roster] [id^=remove_bot_]")].flatMap(el => {
        el.focus()
        if (!el.matches(":focus-visible")) return [`${el.id} not focus-visible`]
        const s = getComputedStyle(el), o = parseFloat(s.outlineWidth) + parseFloat(s.outlineOffset)
        const r = el.getBoundingClientRect(), box = document.querySelector("[data-roster]")
        const b = box.getBoundingClientRect(), left = b.left + box.clientLeft, top = b.top + box.clientTop
        const fits = r.left - o >= left - 0.5 && r.right + o <= left + box.clientWidth + 0.5 &&
          r.top - o >= top - 0.5 && r.bottom + o <= top + box.clientHeight + 0.5
        return fits ? [] : [`${el.id} ${r.left - o}..${r.right + o} x ${r.top - o}..${r.bottom + o} outside ${left}..${left + box.clientWidth} x ${top}..${top + box.clientHeight}`]
      })
    JS
  end

  it "keeps every fixed part on screen at 375x667 with both option lines, 8 players with 3 bots" do
    resize(375, 667)
    game = host_joins
    game.update!(hide_scores: true, deck_levels: true)
    4.times { |i| game.players.create!(name: "Player #{i}", color: game.free_colors.first) }
    %w[easy medium hard].each { |level| game.add_bot!(level) }
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-roster] li", count: 8)
    expect(page).to have_css("[data-option-line]", count: 2)
    expect_no_page_scroll
    expect(roster_scrolls?).to be(true)
    expect(outside_viewport(*fixed)).to eq([])
    expect(outline_clipped).to eq([])
  end

  it "shows every row of a 4-player room with no scroll inside the roster at 375x667" do
    resize(375, 667)
    game = host_joins
    2.times { |i| game.players.create!(name: "Player #{i}", color: game.free_colors.first) }
    game.add_bot!("easy")
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-roster] li", count: 4)
    expect(roster_scrolls?).to be(false)
  end
end
