require "rails_helper"

# SPEC §11, Everyone else sees the picks, live; DESIGN v12, Components > Pick ring: dark theme.
RSpec.describe "Pick ring in dark", type: :system do
  include_context "pick ring"

  before { dark! }

  it "is the page color then the player's color on the big screen, for each of the 8 presets" do
    resize(1920, 1080)
    claim_on_big_screen
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)

    gap, gap_spread, ring, ring_spread = gap_and_ring(big_ring)
    expect_rgb(gap, page_rgb("gray-950"))
    expect([gap_spread, ring_spread]).to eq([3, 9])
    expect_rgb(ring, hex_rgb(Player::PRESET_COLORS.first))

    Player::PRESET_COLORS.each do |hex|
      caller_color!(big_ring, hex)
      _, _, ring, = gap_and_ring(big_ring)
      expect_rgb(ring, hex_rgb(hex))
    end
  end

  {
    "1024x640 (computer)" => [1024, 640, 2, 5],
    "375x667 (phone portrait)" => [375, 667, 1, 3],
    "667x375 (phone landscape)" => [667, 375, 1, 3]
  }.each do |name, (width, height, k, total)|
    it "spreads #{k} and #{total}px on the player screen at #{name}" do
      resize(width, height)
      watch_claim_as_alice
      expect(page).to have_css(player_ring, count: 2)

      gap, gap_spread, ring, ring_spread = gap_and_ring(player_ring)
      expect_rgb(gap, page_rgb("gray-950"))
      expect_rgb(ring, hex_rgb(Player::PRESET_COLORS[1]))
      expect([gap_spread, ring_spread]).to eq([k, total])
    end
  end

  it "never moves or resizes a card when the broadcast adds a ring" do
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

  it "draws no ring and keeps the blue selected ring on the claimer's own screen" do
    resize(375, 667)
    claim = setup_claim_state
    picked = claim.game.board.first
    claim.pick!([picked])
    visit game_controller_path(claim.game.code)
    expect(page).to have_css("button[aria-pressed='true']", count: 1)
    expect(page).not_to have_css("[data-pick-ring]")
    expect(page).to have_css("#board_card_#{picked}.ring-blue-400")
  end

  it "draws no blue selected ring on the other screens" do
    resize(375, 667)
    watch_claim_as_alice
    expect(page).to have_css(player_ring, count: 2)
    expect(page).not_to have_css("[aria-pressed], .ring-blue-400")
  end
end
