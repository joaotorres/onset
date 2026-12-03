require "rails_helper"

# The arrival outline never changes a card's size on the big screen (SPEC §10, the board's
# card size). A missing space before the arrive classes once fused them into the width
# class, so the 3 new cards lost their width and grew past the board (build 107 until 104).
RSpec.describe "Just-dealt cards keep the board's card size on the big screen", type: :system do
  include_context "pick ring"

  it "draws just-dealt cards, picked or not, at the size of every other card" do
    resize(1920, 1080)
    claim_on_big_screen(picks: [0])
    game.update!(last_dealt: [0, 9, 10, 11])
    visit_big_screen
    expect(page).to have_css("#board [data-board-card].animate-arrive", count: 4)

    sizes = page.evaluate_script(<<~JS)
      [...document.querySelectorAll("#board [data-board-card]")].map((el) => {
        const r = el.getBoundingClientRect()
        return [Math.round(r.width), Math.round(r.height)]
      })
    JS
    expect(sizes.size).to eq(12)
    expect(sizes.uniq.size).to eq(1)
  end
end
