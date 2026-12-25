require "rails_helper"

# SPEC, TV screen > Size: the waiting room at its fullest, 8 players of 20-character names, 3 of them bots, and all
# three option lines (DESIGN v30, Screens > TV screen, Waiting).
RSpec.describe "TV screen waiting fit", type: :system do
  include_context "tv screen"

  let(:game) { Game.create!(mode: :quick, hide_scores: true, deck_levels: true, win_by_two: true) }
  let(:parts) do
    [".tv-status", ".tv-qr", ".tv-scan", ".tv-code-big", ".tv-rules", ".tv-option-line", ".tv-pill", ".tv-vote", ".tv-players-line", "[data-score-row]"]
  end

  def fill_room(names = LONG_NAMES)
    players = names.each_with_index.map do |name, i|
      create_player(game, name: name, last_seen_at: Time.current, bot_level: (:easy if i >= 5))
    end
    players.first(3).each { |player| game.vote_start!(player) }
  end

  # Text that runs out of its own box, and pill parts not whole inside their pill or out of order.
  def faults
    page.evaluate_script(<<~JS)
      (() => {
        const out = []
        const inside = (r, box) => r.left >= box.left && r.right <= box.right && r.top >= box.top && r.bottom <= box.bottom
        document.querySelectorAll(".tv-hero-text > *, .tv-vote > *").forEach(e => {
          const range = document.createRange()
          range.selectNodeContents(e)
          const right = document.querySelector(".tv-column").getBoundingClientRect().right
          if (range.getBoundingClientRect().right > right) out.push(`${e.className} runs out of the column`)
        })
        document.querySelectorAll(".tv-pill").forEach((pill, n) => {
          const box = pill.getBoundingClientRect()
          const rects = [...pill.children].map(e => e.getBoundingClientRect())
          rects.forEach((r, i) => {
            if (r.width <= 0 || !inside(r, box)) out.push(`pill ${n} part ${i} outside`)
            if (i && r.left < rects[i - 1].right) out.push(`pill ${n} part ${i} over the one before`)
          })
        })
        return out
      })()
    JS
  end

  it "fits the four TV windows, the QR scannable and the marks whole" do
    fill_room(["W" * 20, *LONG_NAMES.drop(1)])
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_room_path(game.code)
      expect(page).to have_css(".tv-pill", count: 8)
      expect(page).to have_css(".tv-pill [aria-label=ready]", count: 6)
      expect(page).to have_css(".tv-pill [aria-label=bot]", count: 3)
      expect_no_page_scroll
      expect(tv_misfits(parts)).to eq([]), "#{width}x#{height}"
      expect(faults).to eq([]), "#{width}x#{height}"

      qr = rect(".tv-qr svg")
      expect(qr["width"]).to be >= 160
      expect([qr["width"], qr["height"]]).to all(be_within(0.5).of(vh(30)))
      expect(rect(".tv-pill")["width"]).to be_within(0.5).of(width * 0.302)
      expect(rect(".tv-pill")["height"]).to be_within(0.5).of(vh(6))
      expect(css(".tv-pill .tv-bot", "width").to_f).to be_within(0.1).of(vh(2.7))
    end
  end

  it "centres the content under the status row and draws it in the TV's colors" do
    fill_room
    resize(1280, 720)
    visit tv_room_path(game.code)
    above = rect(".tv-hero")["top"] - rect(".tv-status")["bottom"] - vh(2)
    below = 720 * 0.95 - rect(".tv-vote")["bottom"]
    expect(above).to be_within(1).of(below)
    expect(below).to be > 0

    expect(css(".tv-qr", "background-color")).to eq("rgb(255, 255, 255)")
    expect(css(".tv-pill", "background-color")).to eq("rgb(17, 24, 39)")
    expect(css(".tv-pill:nth-child(1)", "color")).to eq("rgb(255, 255, 255)")
    expect(css(".tv-pill:nth-child(4)", "color")).to eq("rgb(156, 163, 175)")
    expect(css(".tv-pill [aria-label=ready]", "color")).to eq("rgb(74, 222, 128)")
    expect(css(".tv-pill-name", "text-overflow")).to eq("ellipsis")
  end

  # The line of a room made on the TV screen, the longer of the two an empty room can have.
  it "fits a room with no players, which has no pills, its line on one line" do
    game.update!(first_joiner_hosts: true)
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_room_path(game.code)
      expect(page).to have_text("The first to join picks the game options")
      expect(rect(".tv-vote-why")["height"]).to be < vh(5.1)
      expect_no_page_scroll
      expect(tv_misfits(parts - [".tv-pill", "[data-score-row]"])).to eq([]), "#{width}x#{height}"
      expect(faults).to eq([]), "#{width}x#{height}"
    end
  end
end
