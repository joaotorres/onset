require "rails_helper"

# SPEC.md, AI opponent > Changing a bot's level (the level meter on the host's player screen roster); §8 Player screen
# (Waiting). DESIGN v21, Components > Level control, Roster variant, players/controller/_roster and Remove control.
RSpec.describe "The level meter on the host's roster", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  def meter_bars(bot)
    page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById("bot-level-#{bot.id}")
        const svg = el.querySelector("svg")
        return {
          hidden: svg && svg.getAttribute("aria-hidden"),
          filled: el.querySelectorAll("[data-level-bar=filled]").length,
          empty: el.querySelectorAll("[data-level-bar=empty]").length,
          text: el.textContent.trim()
        }
      })()
    JS
  end

  it "shows one, two or three filled bars for Easy, Medium and Hard, no level word, the name and id unchanged" do
    game = host_joins
    bots = %w[easy medium hard].map { |level| game.add_bot!(level) }
    expect(page).to have_css("[id^=bot-level-]", count: 3)

    bots.zip([1, 2, 3]).each do |bot, filled|
      expect(meter_bars(bot)).to eq("hidden" => "true", "filled" => filled, "empty" => 3 - filled, "text" => "")
    end
    expect(page).to have_css("#bot-level-#{bots[0].id}[aria-label='Change Easy bot to Medium']")
    expect(page).to have_css("#bot-level-#{bots[1].id}[aria-label='Change Medium bot to Hard']")
    expect(page).to have_css("#bot-level-#{bots[2].id}[aria-label='Change Hard bot to Easy']")
  end

  [[375, 667, 40, 24, 4], [667, 375, 40, 24, 4], [1024, 640, 52, 32, 8]].each do |w, h, width, height, gap|
    it "keeps the control #{width}x#{height} at every level, the meter and arrow inside, the row's parts #{gap}px apart at #{w}x#{h}" do
      resize(w, h)
      game = host_joins
      %w[easy medium hard].each { |level| game.add_bot!(level) }
      expect(page).to have_css("[id^=bot-level-]", count: 3)

      sizes = page.evaluate_script("[...document.querySelectorAll('[id^=bot-level-]')].map(el => [el.offsetWidth, el.offsetHeight])")
      expect(sizes).to eq([[width, height]] * 3)
      outside = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[id^=bot-level-]")].flatMap(el => {
          const box = el.getBoundingClientRect()
          return [el.querySelector("[data-level-meter]"), el.querySelector("[data-level-arrow]")].filter(part => {
            if (!part) return true
            const r = part.getBoundingClientRect()
            return r.width <= 0 || r.left < box.left || r.right > box.right || r.top < box.top || r.bottom > box.bottom
          }).map(part => el.id)
        })
      JS
      expect(outside).to eq([])
      hidden = page.evaluate_script("[...document.querySelectorAll('[id^=bot-level-] [data-level-arrow]')].map(el => el.getAttribute('aria-hidden'))")
      expect(hidden).to eq(["true"] * 3)
      gaps = page.evaluate_script("[...document.querySelectorAll('[data-roster] li')].map(li => getComputedStyle(li).columnGap)")
      expect(gaps).to all(eq("#{gap}px"))
      margins = page.evaluate_script("[...document.querySelectorAll('[id^=remove_bot_]')].map(el => getComputedStyle(el.form).marginLeft)")
      expect(margins).to eq(["-4px"] * 3)
    end
  end

  it "shows bots on another player's screen with no controls" do
    game = host_joins
    game.add_bot!("easy")
    on("phone") do
      join_as("Bob", code: game.code)
      expect(page).to have_css("[data-roster] li", text: "Easy bot")
      expect(page).not_to have_css("[id^=bot-level-]")
      expect(page).not_to have_css("[id^=remove_bot_]")
    end
  end

  it "keeps the level word in the big screen's bot pill" do
    resize(1920, 1080)
    game = host_big_screen
    bot = game.add_bot!("hard")
    expect(page).to have_css("#bot-level-#{bot.id}", text: "Hard")
    expect(page).not_to have_css("#bot-level-#{bot.id} [data-level-bar]")
  end
end
