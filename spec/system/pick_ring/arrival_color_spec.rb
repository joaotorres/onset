require "rails_helper"

# DESIGN v28, Components > Claim border, Arrival outline: cyan, a shade per theme, none of the
# claim borders' colors (SPEC §11, The result on the board).
RSpec.describe "The arrival outline's color", type: :system do
  include_context "pick ring"

  def hold_at_start(selector)
    page.execute_script("document.querySelector(#{selector.to_json}).getAnimations().forEach(a => { a.pause(); a.currentTime = 0 })")
  end

  it "is #67E8F9 on the dark player screen" do
    dark!
    resize(375, 667)
    watch_claim_as_alice.game.update!(last_dealt: [0, 9])
    visit current_path
    expect(page).to have_css("[data-board] .animate-arrive", minimum: 1)
    hold_at_start("[data-board] [data-card-id='9']")
    expect_rgb(page.evaluate_script(<<~JS), hex_rgb("#67E8F9"))
      (() => {
        const canvas = document.createElement("canvas")
        canvas.width = canvas.height = 1
        const ctx = canvas.getContext("2d", {willReadFrequently: true})
        ctx.fillStyle = getComputedStyle(document.querySelector("[data-board] [data-card-id='9']")).outlineColor
        ctx.fillRect(0, 0, 1, 1)
        return [...ctx.getImageData(0, 0, 1, 1).data].slice(0, 3)
      })()
    JS
    expect(style("[data-board] [data-card-id='9']", "outline-color")).to eq(rgb("#67E8F9"))
  end

  it "is #155E75 on the light big screen at 1280x800" do
    resize(1280, 800)
    claim_on_big_screen
    game.update!(last_dealt: [0, 9])
    visit_big_screen
    expect(page).to have_css("#board .animate-arrive", minimum: 1)
    hold_at_start("#board [data-board-card]:nth-child(10)")
    expect(style("#board [data-board-card]:nth-child(10)", "outline-color")).to eq(rgb("#155E75"))
    expect(style("#board [data-board-card]:nth-child(10)", "outline-width")).to eq("4px")
  end
end
