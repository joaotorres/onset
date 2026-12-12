require "rails_helper"

# SPEC.md, §8 Player screen (no page scroll); DESIGN v10, Components > Remove control; v21, Level control, Roster variant:
# 8 players with 3 bots and the add-bot control on the host's own screen, each remove control at least 24x24 px, every
# bot row's parts whole, and in portrait "Easy bot" and "Hard bot" untruncated beside the level meter.
RSpec.describe "The host's player screen with remove controls", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  [[375, 667], [667, 375], [1024, 640]].each do |w, h|
    it "leaves no page scroll at #{w}x#{h}, 8 players with 3 bots" do
      resize(w, h)
      game = host_joins
      %w[easy medium hard].each { |level| game.add_bot!(level) }
      4.times { |i| game.players.create!(name: "Player #{i}", color: game.free_colors.first) }
      expect(page).to have_css("[data-roster] li", count: 8)
      expect(page).to have_css("[id^=remove_bot_]", count: 3)
      expect(page).to have_css("[id^=bot-level-]", count: 3)
      expect_no_page_scroll
      sizes = page.evaluate_script("[...document.querySelectorAll('[id^=remove_bot_]')].map((el) => Math.min(el.offsetWidth, el.offsetHeight))")
      expect(sizes).to all(be >= 24)
      # Every part of a bot's row shows whole inside it: the number, the dot, the bot mark, the level control and the
      # remove control, with no ✓; the level control follows the bot mark at the row's right end, before the remove
      # control (DESIGN v23, Level control, Remove control).
      misfits = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[id^=bot-level-]")].flatMap(el => {
          const li = el.closest("li"), row = li.getBoundingClientRect()
          const removeButton = li.querySelector("[id^=remove_bot_]"), remove = removeButton.getBoundingClientRect()
          const out = []
          const r = el.getBoundingClientRect()
          const mark = li.querySelector("[data-bot-mark]").getBoundingClientRect()
          if (li.querySelector("[aria-label=ready]")) out.push(`${el.id} row has a ✓`)
          if (r.left < mark.right) out.push(`${el.id} ${r.left} before the bot mark at ${mark.right}`)
          if (r.right > remove.left + 0.5) out.push(`${el.id} ${r.right} past the remove control at ${remove.left}`)
          if (el.form.nextElementSibling !== removeButton.form || removeButton.form.nextElementSibling) out.push(`${el.id} not at the row's end before the remove control`)
          const parts = [li.children[1], li.querySelector("[data-bot-mark]"), el, removeButton]
          parts.forEach((part, i) => {
            if (!part) return out.push(`${el.id} part ${i} missing`)
            const p = part.getBoundingClientRect()
            if (p.width <= 0 || part.scrollWidth > part.clientWidth + 0.5) out.push(`${el.id} part ${i} cut at ${p.width}px`)
            // The remove control's negative right margin sets its glyph, not its box, on the row's edge (DESIGN v10).
            const overhang = -Math.min(0, parseFloat(getComputedStyle(part.form || part).marginRight))
            if (p.left < row.left - 0.5 || p.right > row.right + overhang + 0.5) out.push(`${el.id} part ${i} ${p.left}..${p.right} outside ${row.left}..${row.right}`)
          })
          return out
        })
      JS
      expect(misfits).to eq([])
      next unless w == 375

      names = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[data-roster] li")].map(li => li.children[2])
          .filter(name => ["Easy bot", "Hard bot"].includes(name.textContent))
          .map(name => [name.textContent, name.scrollWidth <= name.clientWidth])
      JS
      expect(names).to eq([["Easy bot", true], ["Hard bot", true]])
    end
  end
end
