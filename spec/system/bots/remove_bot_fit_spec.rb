require "rails_helper"

# SPEC.md, §8 Player screen (no page scroll); DESIGN v10, Components > Remove control: 8 players with 3 bots
# and the add-bot control on the host's own screen, each remove control at least 24x24 px.
RSpec.describe "The host's player screen with remove controls", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  [[375, 667], [667, 375], [1024, 640]].each do |w, h|
    it "leaves no page scroll at #{w}x#{h}, 8 players with 3 bots" do
      resize(w, h)
      game = host_joins
      3.times { game.add_bot!("medium") }
      4.times { |i| game.players.create!(name: "Player #{i}", color: game.free_colors.first) }
      expect(page).to have_css("[data-roster] li", count: 8)
      expect(page).to have_css("[id^=remove_bot_]", count: 3)
      expect(page).to have_css("[id^=bot-level-]", count: 3)
      expect_no_page_scroll
      sizes = page.evaluate_script("[...document.querySelectorAll('[id^=remove_bot_]')].map((el) => Math.min(el.offsetWidth, el.offsetHeight))")
      expect(sizes).to all(be >= 24)
      # The level control shows whole inside its row, before the remove control (DESIGN v20, Level control).
      misfits = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[id^=bot-level-]")].flatMap(el => {
          const r = el.getBoundingClientRect(), row = el.closest("li").getBoundingClientRect()
          const remove = el.closest("li").querySelector("[id^=remove_bot_]").getBoundingClientRect()
          const out = []
          if (el.scrollWidth > el.clientWidth || r.width < 24) out.push(`${el.id} cut at ${r.width}px`)
          if (r.left < row.left - 0.5 || r.right > remove.left + 0.5) out.push(`${el.id} ${r.left}..${r.right} outside ${row.left}..${remove.left}`)
          return out
        })
      JS
      expect(misfits).to eq([])
    end
  end
end
