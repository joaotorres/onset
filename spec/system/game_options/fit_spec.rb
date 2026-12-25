require "rails_helper"

# SPEC Options while waiting, Where it opens; DESIGN v31, Game options button and Game options sheet: measured as the
# host with 8 players of 20-character names, bots among them.
RSpec.describe "The Game options button and sheet, their fit", type: :system do
  include_context "game options"

  # Window, then the button's and the sheet's height.
  sizes = {[375, 667] => [30, 353], [667, 375] => [28, 188], [640, 360] => [28, 188], [1024, 640] => [36, 374], [1280, 800] => [36, 374]}

  def full_room
    game = host_joins("Alexandria Pemberton")
    4.times { |i| create_player(game, name: "Bartholomew Ashwor#{i}t") }
    %w[easy medium hard].each { |level| game.add_bot!(level) }
    expect(page).to have_css("[data-roster] li", count: 8)
    game
  end

  # Everything in the waiting body the button could cover, in the page's own boxes.
  def overlaps
    page.evaluate_script(<<~JS)
      (() => {
        const button = document.querySelector("#game_options_button"), b = button.getBoundingClientRect()
        return [...document.querySelectorAll("#controller_status h2, [data-option-line], [data-roster], [data-room-code], [data-waiting-top-row], main button, main a")]
          .filter(e => e !== button && e.checkVisibility() && !e.contains(button))
          .filter(e => { const r = e.getBoundingClientRect(); return r.width > 1 && Math.min(r.right, b.right) - Math.max(r.left, b.left) > 0.5 && Math.min(r.bottom, b.bottom) - Math.max(r.top, b.top) > 0.5 })
          .map(e => e.id || e.textContent.trim())
      })()
    JS
  end

  def roster_height(display = "")
    page.evaluate_script(<<~JS)
      (() => {
        const button = document.querySelector("#game_options_button")
        button.style.display = #{display.to_json}
        const height = document.querySelector("[data-roster]").getBoundingClientRect().height
        button.style.display = ""
        return height
      })()
    JS
  end

  it "takes no height from the roster and overlaps nothing, with one, two and three option lines" do
    game = full_room
    [{mode: :quick, win_by_two: true}, {hide_scores: true}, {deck_levels: true}].each.with_index(1) do |options, lines|
      game.update!(options)
      expect(page).to have_css("[data-option-line]", count: lines)
      sizes.each do |(width, height), (button_height, _)|
        resize(width, height)
        expect_no_page_scroll
        expect(overflow).to eq([0, 0, 0])
        expect(rect("#game_options_button")["height"]).to eq(button_height)
        expect(overlaps).to eq([]), "#{width}x#{height}, #{lines} lines: #{overlaps}"
        expect(outside_viewport("#game_options_button", "#ready_button")).to eq([])
        expect(roster_height).to eq(roster_height("none"))
      end
    end
  end

  it "fits the open sheet whole in every window, as tall with Standard as with First to 5" do
    game = full_room
    game.change_options!(mode: "quick")
    expect_on_when_open = -> { expect_on("quick") }
    open_options
    expect_on_when_open.call
    controls = [sheet, "#game_options_title", "#game_options_sheet [role=group]", option("deck_levels"), "#game_options_done"]
    tops = {}
    sizes.each_key do |size|
      resize(*size)
      expect(outside_viewport(*controls)).to eq([])
      expect(rect(sheet)["height"]).to be_within(1.5).of(sizes[size].last)
      expect(page.evaluate_script("(s => s.scrollHeight <= s.clientHeight && s.scrollWidth <= s.clientWidth)(document.querySelector('#{sheet}'))")).to be(true)
      tops[size] = [rect(sheet), rect(option("hide_scores")), rect("#game_options_done")]
    end
    find(option("standard")).click
    expect_on("standard")
    expect(page).to have_no_css(option("win_by_two"))
    sizes.each_key do |size|
      resize(*size)
      expect([rect(sheet), rect(option("hide_scores")), rect("#game_options_done")]).to eq(tops[size])
    end
  end
end
