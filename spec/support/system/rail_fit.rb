# Shared by spec/system/big_screen_theme/rail_fit_*_spec.rb (SPEC §8 Big screen,
# Scoreboard; DESIGN v25): with 8 players every row shows in full, inside the
# window's bottom padding, under 1000px tall too, and nothing in the rail runs
# under the settings button at the top right: the room tile beside it, 344px wide,
# or the add-bot tile under it at the rail's full 416px.
RSpec.shared_context "rail fit" do
  include_context "big screen theme"

  def rows
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("#scoreboard li")].map(e => {
        const r = e.getBoundingClientRect()
        return {top: r.top, bottom: r.bottom, height: r.height}
      })
    JS
  end

  def score_font_size = style("#scoreboard li:first-child .font-display", "font-size")

  def expect_rail_clear
    expect(page).to have_css("#scoreboard li", count: 8)
    window_height = page.evaluate_script("window.innerHeight")
    list = rows
    expect(list.first["top"]).to be >= 0
    expect(list.last["bottom"]).to be <= window_height - 40 + 0.5
    expect_settings_in_corner
    expect_rail_beside_button
  end

  def expect_rail_beside_button
    button = rect('button[aria-label="Settings"]')
    if page.has_css?("#room_tile [data-add-bot]", wait: 0)
      tile = rect("#room_tile [data-add-bot]")
      expect(tile["width"]).to be_within(1).of(416)
      expect(tile["top"]).to be_within(1).of(button["bottom"] + 16)
    else
      tile = rect("#room_tile [data-room-panel]")
      expect(tile["width"]).to be_within(1).of(344)
      expect(tile["top"]).to be_within(1).of(button["top"])
      expect(tile["right"]).to be_within(1).of(button["left"] - 16)
    end
    expect(rect("main > aside [data-players]")["top"]).to be >= button["bottom"]
  end

  def start_with_claim_and_lock
    game.start!
    game.update!(board: (0..17).to_a, deck: (18..80).to_a)
    game.players.second.update!(locked_until: 1.hour.from_now)
    game.players.third.update!(forfeited_at: Time.current) if game.players.size > 3
    game.try_claim!(game.players.first)
    expect(page).to have_content("is calling SET!")
    expect(page).to have_css("#scoreboard li", text: "Locked")
  end

  def gaps = rows.each_cons(2).map { |a, b| b["top"] - a["bottom"] }
end
