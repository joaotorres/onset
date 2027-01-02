# Shared by the leave_link specs in spec/system/big_screen_fit/ and spec/system/big_screen_small/: the big screen's
# Back to the main screen link while the room waits and plays (DESIGN v32, Components > Back to the main screen link).
RSpec.shared_context "leave link" do
  def leave_link = "#leave_room_link"

  # What the link touches, its focus outline (2px, 2px off its box) included, or that it leaves the window. The
  # heading and the note count by their words, since their boxes run the column's width.
  def leave_link_misfits
    page.evaluate_script(<<~JS)
      (() => {
        const out = []
        const words = e => { const range = document.createRange(); range.selectNodeContents(e); return range.getBoundingClientRect() }
        const link = document.querySelector("#{leave_link}")
        const box = link.getBoundingClientRect(), text = words(link)
        const l = {left: box.left - 4, right: box.right + 4, top: box.top - 4, bottom: box.bottom + 4}
        if (l.left < 0 || l.top < 0 || l.right > window.innerWidth || l.bottom > window.innerHeight) out.push("the link's outline leaves the window")
        if (text.left < box.left - 0.5 || text.right > box.right + 0.5) out.push("the link's words leave its box")
        const over = (name, r) => {
          if (r.width > 0 && l.left < r.right - 0.5 && r.left < l.right - 0.5 && l.top < r.bottom - 0.5 && r.top < l.bottom - 0.5) out.push(`the link touches ${name}`)
        }
        const others = {"the board": "#board", "the scoreboard rows": "[data-score-row]", "the room tile": "#room_tile > *", "the settings button": 'button[aria-label="Settings"]', "the band": "#announcement"}
        Object.entries(others).forEach(([name, s]) => document.querySelectorAll(s).forEach(e => over(name, e.getBoundingClientRect())))
        document.querySelectorAll("[data-players] > h2, [data-scores-note]").forEach(e => over(e.textContent.trim(), words(e)))
        return out
      })()
    JS
  end

  # Nothing on the screen stands elsewhere with the link than without it.
  def moved_by_the_link
    page.evaluate_script(<<~JS)
      (() => {
        const link = document.querySelector("#{leave_link}")
        const places = () => [...document.querySelectorAll("main *")].filter(e => e !== link).map(e => {
          const r = e.getBoundingClientRect()
          return [r.left, r.top, r.width, r.height].join()
        })
        const shown = places()
        link.style.display = "none"
        const hidden = places()
        link.style.display = ""
        return shown.filter((place, i) => place !== hidden[i])
      })()
    JS
  end

  def leave_link_place = rect(leave_link).values_at("left", "top", "width", "height")

  def leave_link_words_width
    page.evaluate_script("(() => { const range = document.createRange(); range.selectNodeContents(document.querySelector('#{leave_link}')); return range.getBoundingClientRect().width })()")
  end

  def expect_leave_link_fits(window)
    expect(leave_link_misfits).to eq([]), window
    expect(moved_by_the_link).to eq([]), window
  end

  def leave_link_text = %w[font-size line-height text-underline-offset].map { |property| style(leave_link, property) }
end
