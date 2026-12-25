require "rails_helper"

# SPEC, TV screen > Size: the board at its fullest, 18 cards beside 8 players of 20-character names, with a border
# and an arrival outline on each corner card (DESIGN v30, Screens > TV screen, The board).
RSpec.describe "TV screen board fit", type: :system do
  include_context "tv screen"

  let(:game) { Game.create!(deck_levels: deck_levels) }
  let(:deck_levels) { false }
  # The corners of 6 columns of 3.
  let(:corners) { [0, 2, 15, 17] }

  before do
    players = LONG_NAMES.map { |name| create_player(game, name: name, last_seen_at: Time.current) }
    game.start!
    game.update!(board: (27..44).to_a, deck: (45..80).to_a)
    claim = game.try_claim!(players.first)
    # A real claim has 3 picks at most: 4 borders cover every corner at once.
    claim.update_columns(card_ids: corners.map { |i| 27 + i })
    # Just dealt too, so each border is at its widest.
    game.update!(last_dealt: claim.card_ids, last_dealt_at: Time.current)
  end

  # What is drawn, strokes included, in px: {card index => {card:, drawn:}}.
  def boxes
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll(".tv-board > g")].map(g => {
        const scale = g.getScreenCTM().a
        const box = (e) => {
          const r = e.getBBox(), m = e.getScreenCTM(), half = (parseFloat(getComputedStyle(e).strokeWidth) || 0) / 2
          return [m.e + (r.x - half) * m.a, m.f + (r.y - half) * m.d, m.e + (r.x + r.width + half) * m.a, m.f + (r.y + r.height + half) * m.d]
        }
        const rects = [...g.querySelectorAll(":scope > rect")].map(box)
        return {
          scale: scale,
          bordered: g.querySelector("[data-claim-border]") !== null,
          drawn: [Math.min(...rects.map(r => r[0])), Math.min(...rects.map(r => r[1])), Math.max(...rects.map(r => r[2])), Math.max(...rects.map(r => r[3]))]
        }
      })
    JS
  end

  def expect_board_fits
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_room_path(game.code)
      expect(page).to have_css(".tv-board > g", count: 18)
      size = "#{width}x#{height}"
      expect_no_page_scroll
      expect(tv_misfits([".tv-status", ".tv-board", ".tv-tile", ".tv-players-line", "[data-score-row]"])).to eq([]), size

      board = rect(".tv-board")
      expect(board["width"]).to be_within(0.5).of(width * 0.615)
      expect(board["height"]).to be_within(0.5).of(vh(65.5))
      # 263's band: 2vh under the board, 16vh tall, to the margin.
      expect(height * 0.95 - board["bottom"]).to be_within(0.5).of(vh(18))

      cards = boxes
      expect(cards.each_index.select { |i| cards[i]["bordered"] }).to eq(corners)
      expect(cards.map { |card| card["scale"] }.uniq.size).to eq(1)
      cards.each do |card|
        left, top, right, bottom = card["drawn"]
        expect(left).to be >= board["left"], size
        expect(top).to be >= board["top"], size
        expect(right).to be <= board["right"], size
        expect(bottom).to be <= board["bottom"], size
      end
      cards.map { |card| card["drawn"] }.combination(2) do |a, b|
        apart = a[2] < b[0] || b[2] < a[0] || a[3] < b[1] || b[3] < a[1]
        expect(apart).to be(true), "#{size}: #{a} touches #{b}"
      end

      expect_deck_line_fits
    end
  end

  # Its text and marker, whole inside the status row, at its right end.
  def expect_deck_line_fits
    line = rect(".tv-deck")
    row = rect(".tv-status")
    expect(line["right"]).to be_within(0.5).of(row["right"])
    expect(line["top"]).to be >= row["top"] - 0.5
    expect(line["bottom"]).to be <= row["bottom"] + 0.5
  end

  it "fits the four TV windows, no border cut or touching the next card's" do
    expect_board_fits
  end

  context "with Deck levels" do
    let(:deck_levels) { true }

    it "fits the level and its marker too" do
      expect_board_fits
      expect(rect("[data-deck-marker]")["height"]).to be_within(0.2).of(vh(3.3))
      expect(css("[data-deck-marker] [data-step=lit]", "fill")).to eq("rgb(255, 255, 255)")
      expect(css("[data-deck-marker] [data-step=unlit]", "stroke")).to eq("rgb(107, 114, 128)")
      expect(css("[data-deck-marker] [data-step=unlit]", "fill")).to eq("none")
    end
  end
end
