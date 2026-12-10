require "rails_helper"

# DESIGN v19, Shared: Tokens, Claim border colors and Components > Claim border: light theme.
RSpec.describe "Claim border in light", type: :system do
  include_context "pick ring"

  it "is gray-50 then yellow-700 on the big screen" do
    resize(1920, 1080)
    claim_on_big_screen
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)

    gap, _, ring, = gap_and_ring(big_ring)
    expect_rgb(gap, page_rgb("gray-50"))
    expect_rgb(ring, page_rgb("yellow-700"))
  end

  it "uses the same gap and yellow on another player's screen and the claimer's own" do
    resize(375, 667)
    watch_claim_as_alice
    expect(page).to have_css(player_ring, count: 2)

    gap, _, ring, = gap_and_ring(player_ring)
    expect_rgb(gap, page_rgb("gray-50"))
    expect_rgb(ring, page_rgb("yellow-700"))
  end

  it "has no gray edge or soft shadow on a bordered card and keeps them on the others" do
    resize(1920, 1080)
    claim_on_big_screen
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)

    expect(style("#{big_ring} > .card-edge", "box-shadow")).to eq("none")
    expect(style("#board [data-board-card]:not([data-claim-border]) > .card-edge", "box-shadow")).not_to eq("none")
  end

  it "draws keyboard focus outside the border, at k plus w plus 1" do
    resize(375, 667)
    claim = setup_claim_state
    card = "#board_card_#{claim.game.board.first}"
    find(card).click
    expect(page).to have_css("#{card}[data-claim-border='pick']")
    find(card).send_keys(:shift)
    expect(page).to have_css("#{card}:focus-visible")
    expect(style(card, "outline-offset")).to eq("4px")
  end
end
