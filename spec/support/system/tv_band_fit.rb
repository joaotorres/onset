# Shared by spec/system/tv_screen/band_fit/: a band panel beside the fullest room (18 cards, 8 players of
# 20-character names), measured at the four windows (DESIGN v30, Screens > TV screen, The band).
RSpec.shared_context "tv band fit" do
  include_context "tv screen"

  let(:game) { Game.create! }
  let(:players) { LONG_NAMES.map { |name| create_player(game, name: name, score: 3, last_seen_at: Time.current) } }
  let(:caller) { players.first }

  before do
    players
    game.start!
    game.update!(board: (27..44).to_a, deck: (45..80).to_a)
  end

  # The band's parts in px, and what is wrong with them.
  def band_faults
    page.evaluate_script(<<~JS)
      (() => {
        const out = [], vh = window.innerHeight / 100
        const band = document.querySelector(".tv-band"), all = band.getBoundingClientRect()
        const near = (a, b) => Math.abs(a - b) <= 0.5
        if (!near(all.height, 16 * vh)) out.push(`band ${all.height} tall`)
        if (!near(all.bottom, 95 * vh)) out.push(`band ends at ${all.bottom}`)
        // Every part and every line of text, inside the band's padding and whole in its own box.
        band.querySelectorAll("div, p, span, svg").forEach(e => {
          const r = e.getBoundingClientRect(), name = e.getAttribute("class") || e.textContent
          if (r.left < all.left + 3 * vh - 0.5 || r.right > all.right - 3 * vh + 0.5 || r.top < all.top - 0.5 || r.bottom > all.bottom + 0.5) out.push(`${name} outside`)
          if (e.scrollWidth > e.clientWidth + 1 && e.clientWidth && !e.matches(".tv-band-name")) out.push(`${name} cut`)
        })
        const parts = [...band.children].map(e => e.getBoundingClientRect())
        parts.slice(1).forEach((r, i) => { if (r.left < parts[i].right - 0.5) out.push(`part ${i + 1} overlaps`) })
        const lines = e => Math.round(e.getBoundingClientRect().height / parseFloat(getComputedStyle(e).lineHeight))
        const headline = band.querySelector(".tv-headline")
        if (headline) {
          const one = band.matches(".tv-band-wrong, .tv-band-expired")
          if (lines(headline) > (one ? 1 : 2)) out.push(`headline of ${lines(headline)} lines`)
          band.querySelectorAll(".tv-band-rest, .tv-band-name, .tv-band-subline").forEach(e => { if (lines(e) !== 1) out.push(`${e.className} of ${lines(e)} lines`) })
        }
        const ring = band.querySelector(".tv-ring")
        if (ring && !(near(ring.offsetWidth, 11 * vh) && near(ring.offsetHeight, 11 * vh))) out.push("ring not 11vh")
        return out
      })()
    JS
  end

  def name_cut? = page.evaluate_script("(() => { const n = document.querySelector('.tv-band-name'); return n.scrollWidth > n.clientWidth })()")

  def name!(text) = page.execute_script("const n = document.querySelector('.tv-band-name'); if (n) n.textContent = arguments[0]", text)

  # Where the empty band leaves the board at each window, then the same for the panel the block brings.
  def expect_band_fits(selector)
    visit tv_room_path(game.code)
    expect(page).to have_css(".tv-band-idle")
    boards = TV_SIZES.to_h do |size|
      resize(*size)
      [size, rect(".tv-board")]
    end
    yield
    visit tv_room_path(game.code)
    expect(page).to have_css(selector)
    page.evaluate_async_script("document.fonts.ready.then(arguments[0])")

    TV_SIZES.each do |size|
      resize(*size)
      window = size.join("x")
      expect(band_faults).to eq([]), "#{window}: #{band_faults}"
      expect(tv_misfits([".tv-status", ".tv-board", ".tv-band", ".tv-tile", ".tv-players-line", "[data-score-row]"])).to eq([]), window
      expect(rect(".tv-board")).to eq(boards[size]), window
      expect(rect(".tv-band")["bottom"] - rect(".tv-status")["top"]).to be_within(0.5).of(vh(90)), window
      expect_no_page_scroll
      expect(name_cut?).to be(false), window

      # As wide as 20 characters come: only the name gives.
      name = page.evaluate_script("document.querySelector('.tv-band-name').textContent")
      name!("W" * 20)
      expect(band_faults).to eq([]), "#{window}, wide name: #{band_faults}"
      expect(rect(".tv-board")).to eq(boards[size]), window
      name!(name)
    end
  end

  def flash!(result, picks: 3, penalized: true, player: caller)
    claim = game.claims.create!(player: player, started_at: 2.seconds.ago, resolved_at: Time.current, result: result,
      penalized: penalized, card_ids: game.board.first(picks))
    game.update!(flash_claim_id: claim.id)
  end
end
