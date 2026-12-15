require "rails_helper"

# Ticket 233; DESIGN v26, Shared: Rules added in v26: the podium rank sits on a gray-950 chip with white text, the same
# in both themes and on every preset, the bar staying the player's color at 85% (SPEC §10 Visual system, 4.5:1).
RSpec.describe "Big screen podium rank chip", type: :system do
  include_context "big screen theme"

  before do
    create_player(game, name: "Ada", color: "#F1C40F", score: 9, last_seen_at: Time.current)
    create_player(game, name: "Bo", score: 7, last_seen_at: Time.current)
    create_player(game, name: "Cy", score: 5, last_seen_at: Time.current)
    game.update!(status: :ended)
  end

  # The first place bar, Ada's yellow, is the middle slot (2-1-3).
  def chip_style
    page.evaluate_script(<<~JS)
      (() => {
        const s = getComputedStyle(document.querySelector("[data-podium-bar='1'] [data-podium-rank]"))
        const b = getComputedStyle(document.querySelector("[data-podium-bar='1']"))
        return {bg: s.backgroundColor, color: s.color, font: s.fontSize, line: s.lineHeight,
          pad: [s.paddingTop, s.paddingRight, s.paddingBottom, s.paddingLeft], radius: s.borderTopLeftRadius,
          bar: b.backgroundColor}
      })()
    JS
  end

  def chip_fonts = page.evaluate_script("[...document.querySelectorAll('[data-podium-bar]')].map(b => [b.dataset.podiumBar, getComputedStyle(b.querySelector('[data-podium-rank]')).fontSize])").to_h

  def expect_chip_look(font)
    style = chip_style
    # Tailwind v4 computes gray-950 (#030712) as oklch, so the chip is compared with the token through a probe.
    expect(style).to include("bg" => color("gray-950"), "color" => "rgb(255, 255, 255)", "bar" => "rgba(241, 196, 15, 0.85)")
    expect(style["font"]).to eq("#{font}px")
    expect(style["line"]).to eq("#{font}px")
    style["pad"].zip([0.12, 0.32, 0.12, 0.32]).each { |px, em| expect(px.to_f).to be_within(0.05).of(em * font) }
    expect(style["radius"].to_f).to be_within(0.05).of(0.3 * font)
  end

  def chips_outside_bars
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-podium-bar]")].flatMap(bar => {
        const b = bar.getBoundingClientRect(), c = bar.querySelector("[data-podium-rank]").getBoundingClientRect()
        const inside = c.top >= b.top - 0.5 && c.bottom < b.bottom && c.left >= b.left - 0.5 && c.right <= b.right + 0.5
        return inside ? [] : [`bar ${bar.dataset.podiumBar}: chip ${c.top}..${c.bottom} in bar ${b.top}..${b.bottom}`]
      })
    JS
  end

  it "puts the rank on a gray-950 chip with white text, in dark and light, on a yellow bar" do
    resize(1920, 1080)
    visit_big_screen
    theme_cookie!("dark")
    visit_big_screen
    expect(color_scheme).to eq("dark")
    expect(all("[data-podium-bar]").map { |bar| bar.find("[data-podium-rank]").text }).to eq(["#2", "#1", "#3"])
    expect_chip_look(48)
    expect(chip_fonts).to eq("1" => "48px", "2" => "36px", "3" => "36px")
    expect(chips_outside_bars).to eq([])

    light!
    visit_big_screen
    expect(color_scheme).to eq("light")
    expect_chip_look(48)
  end

  it "keeps each chip inside its bar at 1280x720 and on a small window" do
    resize(1280, 720)
    visit_big_screen
    expect(chip_fonts).to eq("1" => "30px", "2" => "24px", "3" => "24px")
    expect_chip_look(30)
    expect(chips_outside_bars).to eq([])

    emulate_viewport(375, 667)
    expect(chip_fonts).to eq("1" => "22px", "2" => "22px", "3" => "22px")
    expect_chip_look(22)
    expect(chips_outside_bars).to eq([])
  end
end
