# Shared by spec/system/player_screen_top_row/: "Room CODE" and the settings
# button at the top of the player screen, the footer gone (SPEC §8 Player
# screen, Top row; DESIGN Shared: Rules added in v24; ticket 214).
RSpec.shared_context "player screen top row" do
  include_context "player screen theme"

  def visible_room_js = "[...document.querySelectorAll('[data-top-room-code]')].filter(e => e.getClientRects().length > 0)"

  def visible_room_codes = page.evaluate_script("#{visible_room_js}.length")

  def room_rect
    page.evaluate_script("(() => { const r = #{visible_room_js}[0].getBoundingClientRect(); return {left: r.left, right: r.right, top: r.top, bottom: r.bottom}; })()")
  end

  def settings_rect = rect('button[aria-label="Settings"]')

  # The deck line on screen: the count or, in a Deck levels room, the level.
  def visible_deck_line
    page.evaluate_script(<<~JS)
      (() => { const e = [...document.querySelectorAll("[data-deck-count], [data-deck-line]")].find(e => e.getClientRects().length > 0)
        const r = e.getBoundingClientRect(); return {left: r.left, right: r.right, top: r.top, bottom: r.bottom} })()
    JS
  end

  # The lowest bottom edge of anything drawn in main, within the x range given.
  def lowest_bottom(left: 0, right: 100_000)
    page.evaluate_script(<<~JS)
      Math.max(...[...document.querySelectorAll("main *")].map(e => e.getBoundingClientRect())
        .filter(r => r.width > 0 && r.height > 0 && r.left >= #{left} - 1 && r.right <= #{right} + 1).map(r => r.bottom))
    JS
  end

  # One "Room CODE" on screen, just before the settings button on its line, both
  # at the top under the color strip, the button at its size and `right` px in
  # from the window's right edge; no footer and no page scroll.
  def expect_top_row(state, right:, size: [40, 28])
    expect(page).to have_css('button[aria-label="Settings"]', visible: true)
    expect(page).to have_no_css('#controller_status button[aria-label="Settings"]')
    expect(page).to have_no_css("main > p")
    expect(visible_room_codes).to eq(1), state
    expect(page).to have_css("[data-top-room-code]", text: "Room #{game.code}", visible: true)
    button = settings_rect
    room = room_rect
    expect(button.values_at("width", "height")).to eq(size), state
    expect(page.evaluate_script("window.innerWidth") - button["right"]).to be_within(1).of(right), state
    expect(button["top"]).to be >= 4
    expect(button["top"]).to be < 70, state
    expect(button["left"] - room["right"]).to be_between(2, 12), state
    expect((room["top"] + room["bottom"]) / 2).to be_between(button["top"], button["bottom"]), state
    expect(overflow).to eq([0, 0, 0]), state
  end

  # The menu opens below the button, 8px under it, right-aligned to it; closed again by Escape.
  def expect_menu_below(state)
    open_settings
    menu = rect("#settings_menu")
    button = settings_rect
    expect(menu["top"] - button["bottom"]).to be_within(1).of(8), state
    expect(menu["right"]).to be_within(1).of(button["right"]), state
    yield menu if block_given?
    find("body").send_keys(:escape)
    expect(page).to have_no_css("#settings_menu", visible: true)
  end

  # Portrait and computer Waiting and Game over: the header's score right after the
  # name, "Room CODE" and the button at the header's right end; a 20-character name truncated with an ellipsis where
  # the row is too narrow for it, whole where it fits.
  def expect_score_after_name(state, truncated:)
    name = rect("header [data-header-name]")
    score = rect("header [data-header-score]")
    expect(score["left"] - name["right"]).to be_between(0, 16), state
    expect(room_rect["left"]).to be > score["right"]
    expect(style("header [data-header-name]", "text-overflow")).to eq("ellipsis")
    expect(name_overflows?).to be(truncated), state
  end

  def name_overflows? = page.evaluate_script("(n => n.scrollWidth > n.clientWidth)(document.querySelector('header [data-header-name]'))")

  # The host's Waiting screen with 3 of the 8 players bots: the add-bot control and the bot controls show.
  def host_waiting!
    waiting!
    game.update!(host_player_id: me.id)
    game.players.order(:id).last(3).zip(%w[easy medium hard]).each { |p, level| p.update!(bot_level: level) }
  end
end
