require "rails_helper"

# SPEC Forfeit, The notice; §8 Big screen, Announcement band; DESIGN v29: a 20-character name stays inside the band
# on every window, the headline within 2 lines.
RSpec.describe "The forfeit notice's band panel", type: :system do
  include ActiveSupport::Testing::TimeHelpers

  include_context "small band panels"

  before do
    driven_by :selenium, using: :headless_chrome
    play_long_names
  end

  # The notice shows for 5 s of the server's clock: freeze it, so the sweep of windows runs inside it.
  def while_noticed(&)
    travel_to(Time.current, with_usec: true) do
      game.forfeit!(band_caller)
      visit_big_screen
      expect(page).to have_css("#announcement [data-band-panel='forfeited']", text: "forfeited")
      yield
    end
  end

  it "fits the compact band's windows in dark and light, the name cut with an ellipsis where it does not fit" do
    while_noticed { expect_panel_fits }
  end

  it "keeps the headline within 2 lines and inside the band at 1280x800 and 1920x1080, the play area as before" do
    while_noticed do
      %w[dark light].each do |theme|
        emulate_color_scheme(theme)
        [[1280, 800], [1280, 720], [1920, 1080]].each do |width, height|
          at(width, height)
          out = page.evaluate_script(<<~JS)
            (() => {
              const out = [], band = document.querySelector("#announcement").getBoundingClientRect()
              const root = document.documentElement
              if (root.scrollHeight > window.innerHeight || root.scrollWidth > window.innerWidth) out.push("page scrolls")
              document.querySelectorAll("#announcement *").forEach(e => {
                const r = e.getBoundingClientRect()
                if (r.width === 0 && r.height === 0) return
                if (r.left < band.left - 0.5 || r.right > band.right + 0.5 || r.top < band.top - 0.5 || r.bottom > band.bottom + 0.5) out.push(`${e.tagName} outside the band`)
              })
              const head = document.querySelector("#announcement [data-band-headline]")
              const line = parseFloat(getComputedStyle(head).lineHeight)
              if (head.getBoundingClientRect().height > 2 * line + 1) out.push("headline over 2 lines")
              return out
            })()
          JS
          expect(out).to eq([]), "at #{width}x#{height} in #{theme}"
        end
      end
    end
  end

  it "sizes the flag circle and the headline as DESIGN v29 draws them" do
    while_noticed do
      {[1280, 800] => [72, "48px"], [1920, 1080] => [96, "60px"], [375, 667] => [80, "22px"], [667, 375] => [56, "17px"]}.each do |(w, h), (circle, font)|
        at(w, h)
        expect(rect("#announcement [data-band-flag]")["width"]).to eq(circle), "circle at #{w}x#{h}"
        expect(font_px("#announcement [data-band-headline]")).to eq(font), "headline at #{w}x#{h}"
      end
    end
  end
end
