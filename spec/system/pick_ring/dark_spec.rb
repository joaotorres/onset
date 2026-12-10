require "rails_helper"

# SPEC §11, Everyone else sees the picks, live; DESIGN v19, Components > Claim border: dark theme.
RSpec.describe "Claim border in dark", type: :system do
  include_context "pick ring"

  before { dark! }

  it "is the page color then yellow-400 on the big screen, whoever claims" do
    resize(1920, 1080)
    claim_on_big_screen(color: Player::PRESET_COLORS[3])
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)

    gap, gap_spread, ring, ring_spread = gap_and_ring(big_ring)
    expect_rgb(gap, page_rgb("gray-950"))
    expect([gap_spread, ring_spread]).to eq([3, 9])
    expect_rgb(ring, page_rgb("yellow-400"))
  end

  {
    "1024x640 (computer)" => [1024, 640, 2, 5],
    "375x667 (phone portrait)" => [375, 667, 1, 3],
    "667x375 (phone landscape)" => [667, 375, 1, 3]
  }.each do |name, (width, height, k, total)|
    it "spreads #{k} and #{total}px, yellow-400, on another player's screen at #{name}" do
      resize(width, height)
      watch_claim_as_alice
      expect(page).to have_css(player_ring, count: 2)

      gap, gap_spread, ring, ring_spread = gap_and_ring(player_ring)
      expect_rgb(gap, page_rgb("gray-950"))
      expect_rgb(ring, page_rgb("yellow-400"))
      expect([gap_spread, ring_spread]).to eq([k, total])
    end
  end

  it "never moves or resizes a card when the broadcast adds a border" do
    resize(1920, 1080)
    claim = claim_on_big_screen(picks: [0])
    visit_big_screen
    expect(page).to have_css(big_ring, count: 1)
    before = rects("#board [data-board-card]")

    claim.pick!([0, 5, 9])
    expect(page).to have_css(big_ring, count: 3)
    expect(rects("#board [data-board-card]")).to eq(before)
  end

  it "leaves the card edge alone in dark" do
    resize(1920, 1080)
    claim_on_big_screen
    visit_big_screen
    expect(style("#{big_ring} > .card-edge", "box-shadow")).to eq("none")
  end

  it "borders the claimer's own picks yellow, with no blue ring and no scale" do
    resize(375, 667)
    claim = setup_claim_state
    picked = claim.game.board.first
    claim.pick!([picked])
    visit game_controller_path(claim.game.code)
    expect(page).to have_css("button[aria-pressed='true'][data-claim-border='pick']", count: 1)
    expect(page).not_to have_css(".ring-blue-400, .scale-95")
    gap, _, ring, = gap_and_ring("#board_card_#{picked}")
    expect_rgb(gap, page_rgb("gray-950"))
    expect_rgb(ring, page_rgb("yellow-400"))
    expect(style("#board_card_#{picked}", "transform")).to eq("none")
  end

  it "draws the border at once when the claimer taps a card, and takes it off on a second tap" do
    resize(375, 667)
    claim = setup_claim_state
    card = "#board_card_#{claim.game.board.first}"
    expect(page).to have_css(card)
    find(card).click
    expect(page).to have_css("#{card}[data-claim-border='pick']")
    find(card).click
    expect(page).to have_no_css("#{card}[data-claim-border]")
  end

  it "draws no blue selected ring on the other screens" do
    resize(375, 667)
    watch_claim_as_alice
    expect(page).to have_css(player_ring, count: 2)
    expect(page).not_to have_css("[aria-pressed], .ring-blue-400")
  end
end
