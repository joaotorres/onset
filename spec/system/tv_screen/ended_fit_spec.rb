require "rails_helper"

# SPEC, TV screen > Size: the ended room at its fullest, 8 players and a 20-character winner, bots on the podium
# (DESIGN v30, Screens > TV screen, Ended).
RSpec.describe "TV screen ended fit", type: :system do
  include_context "tv screen"

  let(:game) { Game.create! }
  let(:parts) do
    [".tv-status", ".tv-over", ".tv-ended-headline", ".tv-podium-star", ".tv-podium-who", ".tv-podium-points", ".tv-podium-bar",
      ".tv-vote", ".tv-tile", ".tv-players-line", "[data-score-row]"]
  end

  def end_room(names, scores: (1..8).to_a.reverse)
    players = names.each_with_index.map do |name, i|
      create_player(game, name: name, score: scores[i], last_seen_at: Time.current, bot_level: (:easy if i == 1))
    end
    game.reload.update!(status: :ended, board: [], deck: [], discard: [], start_voters: [players.last.id])
  end

  # Text out of its own box or of the column, and a podium name's parts not whole beside each other.
  def faults
    page.evaluate_script(<<~JS)
      (() => {
        const out = []
        const column = document.querySelector(".tv-column").getBoundingClientRect()
        const textRect = e => { const range = document.createRange(); range.selectNodeContents(e); return range.getBoundingClientRect() }
        document.querySelectorAll(".tv-ended-headline, .tv-vote > *, .tv-podium-points").forEach(e => {
          const r = textRect(e)
          if (r.left < column.left - 0.5 || r.right > column.right + 0.5) out.push(`${e.className} runs out of the column`)
        })
        const headline = document.querySelector(".tv-ended-headline")
        if (headline.scrollWidth > headline.clientWidth) out.push("the headline is cut")
        document.querySelectorAll(".tv-podium-who").forEach((who, n) => {
          const box = who.getBoundingClientRect()
          const place = who.closest(".tv-podium-column").getBoundingClientRect()
          if (box.left < place.left - 0.5 || box.right > place.right + 0.5) out.push(`name ${n} is wider than its column`)
          const rects = [...who.children].map(e => e.getBoundingClientRect())
          rects.forEach((r, i) => {
            if (r.width <= 0 || r.right > box.right + 0.5) out.push(`name ${n} part ${i} outside`)
            if (i && r.left < rects[i - 1].right) out.push(`name ${n} part ${i} over the one before`)
          })
        })
        return out
      })()
    JS
  end

  it "fits the four TV windows, the widest winner's whole name showing" do
    end_room(["W" * 20, *LONG_NAMES.drop(1)])
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_room_path(game.code)
      expect(page).to have_css(".tv-ended-headline", text: "#{"W" * 20} wins")
      expect(page).to have_css(".tv-podium-column", count: 3)
      expect(page).to have_css(".tv-podium-column [aria-label=bot]", count: 1)
      expect(page).to have_css("[data-score-row]", count: 8)
      expect(page).to have_text("waiting for 6 more")
      expect_no_page_scroll
      expect(tv_misfits(parts)).to eq([]), "#{width}x#{height}: #{tv_misfits(parts)}"
      expect(faults).to eq([]), "#{width}x#{height}: #{faults}"
      expect(css(".tv-ended-headline", "font-size").to_f).to be_within(0.1).of(vh(6.4))
      expect(rect(".tv-ended-headline")["height"]).to be <= vh(13.6) + 0.5
      expect(%w[1 2 3].map { |slot| rect(".tv-podium-bar[data-slot='#{slot}']")["height"] })
        .to match([32, 21, 14].map { |share| be_within(0.5).of(vh(share)) })
      expect(rect(".tv-podium-bar")["width"]).to be_within(0.5).of(width * 0.17)
    end
  end

  it "fits a short winner's name and a tie on one line, in the design's colors" do
    {"WWWWWWWW wins" => 5, "It's a tie" => 7}.each do |words, second|
      game.players.destroy_all
      end_room(["WWWWWWWW", *LONG_NAMES.drop(1)], scores: [7, second, 4, 3, 2, 1, 0, 0])
      shown = (second == 7) ? parts - [".tv-podium-star"] : parts
      TV_SIZES.each do |width, height|
        resize(width, height)
        visit tv_room_path(game.code)
        expect(page).to have_css(".tv-ended-headline", text: words)
        expect_no_page_scroll
        expect(tv_misfits(shown)).to eq([]), "#{width}x#{height}: #{tv_misfits(shown)}"
        expect(faults).to eq([]), "#{width}x#{height}: #{faults}"
        expect(rect(".tv-ended-headline")["height"]).to be_within(0.5).of(vh(10))
      end
    end

    expect(css(".tv-over", "color")).to eq("rgb(156, 163, 175)")
    expect(css(".tv-podium-rank", "background-color")).to eq("rgb(3, 7, 18)")
    expect(css(".tv-podium-rank", "color")).to eq("rgb(255, 255, 255)")
    expect(css(".tv-podium-bar", "background-color")).to end_with(", 0.85)")
    expect(css(".tv-vote-tap", "color")).to eq("rgb(209, 213, 219)")
  end
end
