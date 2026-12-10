require "rails_helper"

# SPEC §8 Big screen, Fit: the remove control always shows in full on a pill; DESIGN v10, Components > Remove control
# (28px on the small pill, never under 24px). 8 players with 20-character names, 3 of them bots.
RSpec.describe "Big screen waiting fit, remove controls", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }

  [[1280, 800], [1280, 720]].each do |w, h|
    it "keeps each remove control whole, 28px, inside its pill and the play area at #{w}x#{h}" do
      resize(w, h)
      visit_big_screen
      expect_waiting_fits
      expect(page).to have_css("[id^=remove_bot_]", count: 3)
      board = rect("#board")
      pill_boxes = pills.map { |pill| pill["box"] }
      controls = rects_of("[id^=remove_bot_]")
      controls.each do |r|
        expect([r["right"] - r["left"], r["bottom"] - r["top"]]).to eq([28, 28])
        expect(r["left"]).to be >= board["left"] - 0.5
        expect(r["right"]).to be <= board["right"] + 0.5
        expect(r["top"]).to be >= board["top"] - 0.5
        expect(r["bottom"]).to be <= board["bottom"] + 0.5
        expect(pill_boxes).to(be_any { |b| r["left"] >= b["left"] - 0.5 && r["right"] <= b["right"] + 0.5 && r["top"] >= b["top"] - 0.5 && r["bottom"] <= b["bottom"] + 0.5 })
      end
    end

    it "keeps the add-bot tile inside the window above the rail's rows at #{w}x#{h}" do
      resize(w, h)
      visit_big_screen
      expect_waiting_fits
      tile = rect("#room_tile")
      window = page.evaluate_script("[window.innerWidth, window.innerHeight]")
      expect(tile["left"]).to be >= 0
      expect(tile["top"]).to be >= 0
      expect(tile["right"]).to be <= window[0]
      expect(tile["bottom"]).to be <= window[1]
      expect(tile["bottom"]).to be <= rects_of("#scoreboard li").first["top"] + 0.5
    end
  end

  context "with a bot's name too wide for its pill" do
    let(:player_names) { LONG_NAMES.first(7) + ["W" * 20] }

    it "ends the name in an ellipsis and shows the remove control whole within the pill" do
      resize(1280, 800)
      visit_big_screen
      bot = pills.last
      expect(bot["name"]).to eq("W" * 20)
      expect(bot["scroll"]).to be > bot["client"]
      expect(bot["overflow"]).to eq("ellipsis")
      controls = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("#board li")]
          .filter(li => li.querySelector("[data-pill-name]").textContent === #{bot["name"].to_json})
          .flatMap(li => [...li.querySelectorAll("[data-remove-bot-button]")].map(e => {
            const r = e.getBoundingClientRect()
            return {top: r.top, bottom: r.bottom, left: r.left, right: r.right, width: r.width}
          }))
      JS
      expect(controls.size).to eq(1)
      control = controls.first
      expect(control["width"]).to be > 0
      expect(control["left"]).to be >= bot["box"]["left"]
      expect(control["right"]).to be <= bot["box"]["right"]
      expect(control["top"]).to be >= bot["box"]["top"]
      expect(control["bottom"]).to be <= bot["box"]["bottom"]
    end
  end
end
