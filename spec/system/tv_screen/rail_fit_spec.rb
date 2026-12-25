require "rails_helper"

# SPEC, TV screen > Size: the rail with 8 players of 20-character names while playing, with a claim, a Locked and
# a Forfeited row and two bots (DESIGN v30, Screens > TV screen).
RSpec.describe "TV screen rail fit", type: :system do
  include_context "tv screen"

  let(:game) { Game.create!(hide_scores: hide_scores) }
  let(:hide_scores) { false }

  before do
    players = LONG_NAMES.each_with_index.map do |name, i|
      create_player(game, name: name, last_seen_at: Time.current, bot_level: (:easy if i >= 6))
    end
    game.start!
    game.try_claim!(players[0])
    players[1].update!(locked_until: 1.hour.from_now)
    players[2].update!(forfeited_at: Time.current)
    players.each { |player| player.update!(score: 27) }
  end

  # The parts of a row, each whole inside it, in order and apart; a name cut only by its ellipsis.
  def row_faults
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-score-row]")].flatMap((row, n) => {
        const out = []
        const box = row.getBoundingClientRect()
        const parts = [...row.querySelectorAll("[data-score-dot], [data-score-name], [data-bot-mark], [data-locked-tag], [data-forfeited-tag], [data-score-value], [data-hidden-score]")]
        const rects = parts.map(e => e.getBoundingClientRect())
        rects.forEach((r, i) => {
          if (r.width <= 0 || r.left < box.left || r.right > box.right || r.top < box.top || r.bottom > box.bottom) out.push(`row ${n} part ${i} outside its row`)
          if (i && r.left < rects[i - 1].right) out.push(`row ${n} part ${i} over the one before`)
        })
        return out
      })
    JS
  end

  def names
    page.evaluate_script("[...document.querySelectorAll('[data-score-name]')].map(e => ({cut: e.scrollWidth > e.clientWidth, overflow: getComputedStyle(e).textOverflow, width: e.clientWidth}))")
  end

  def expect_rail_fits(*others)
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_room_path(game.code)
      expect(page).to have_css("[data-score-row]", count: 8)
      expect_no_page_scroll
      expect(tv_misfits([".tv-status", ".tv-tile", ".tv-players-line", "[data-score-row]"])).to eq([]), "#{width}x#{height}"
      expect(row_faults).to eq([]), "#{width}x#{height}"
      expect(names).to all(include("overflow" => "ellipsis"))
      expect(names.map { |name| name["width"] }).to all(be > vh(6))
      others.each { |check| check.call }
      expect(rect(".tv-rail")["width"]).to be_within(1).of(width * 0.26)
      expect(rect(".tv-column")["width"]).to be_within(1).of(width * 0.615)
      expect(rect("[data-score-row]")["height"]).to be_within(1).of(vh(7.6))
    end
  end

  it "fits the four TV windows, long names cut with an ellipsis" do
    expect_rail_fits(-> { expect(names.count { |name| name["cut"] }).to be >= 2 })
  end

  context "with Hide scores" do
    let(:hide_scores) { true }

    it "fits with Scores hidden on the Players line" do
      note_apart = -> { expect(rect("[data-scores-note]")["left"]).to be > rect(".tv-players-line h2")["right"] }
      expect_rail_fits(note_apart)
    end
  end

  it "draws the claiming, greyed and tagged rows in the TV's colors" do
    visit tv_room_path(game.code)
    expect(css(".tv-row-claiming", "background-color")).to eq("rgb(250, 204, 21)")
    expect(css(".tv-row-claiming", "color")).to eq("rgb(3, 7, 18)")
    expect(css(".tv-row-greyed", "color")).to eq("rgb(124, 131, 144)")
    expect(css(".tv-row-greyed [data-score-dot]", "opacity")).to eq("0.45")
    expect(css("[data-locked-tag]", "color")).to eq("rgb(248, 113, 113)")
    expect(css("[data-forfeited-tag]", "background-color")).to eq("rgb(31, 41, 55)")

    # The h1 is there and out of sight.
    expect(page).to have_css("h1", text: "Room #{game.code}", visible: :all)
    expect([rect("h1")["width"], rect("h1")["height"]]).to eq([1, 1])
  end
end
