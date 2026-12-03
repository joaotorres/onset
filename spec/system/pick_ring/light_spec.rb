require "rails_helper"

# DESIGN v12, Shared: Tokens, Caller shades (ring) and Components > Pick ring: light theme.
RSpec.describe "Pick ring in light", type: :system do
  include_context "pick ring"

  # The "Light ring" column of docs/design-system.md, Shared: Tokens, in preset order.
  def light_rings = %w[#A2352A #208F4F #A9890A #6C3E7F #12846D #A31545 #008494 #618834]

  it "is gray-50 then the darker ring shade of each of the 8 presets" do
    resize(1920, 1080)
    claim_on_big_screen
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)

    gap, _, _, = gap_and_ring(big_ring)
    expect_rgb(gap, page_rgb("gray-50"))
    Player::PRESET_COLORS.zip(light_rings).each do |hex, light|
      caller_color!(big_ring, hex)
      _, _, ring, = gap_and_ring(big_ring)
      expect_rgb(ring, hex_rgb(light))
    end
  end

  it "uses the same gap and ring on the player screen" do
    resize(375, 667)
    watch_claim_as_alice
    expect(page).to have_css(player_ring, count: 2)

    gap, _, ring, = gap_and_ring(player_ring)
    expect_rgb(gap, page_rgb("gray-50"))
    expect_rgb(ring, hex_rgb(light_rings[1]))
  end

  it "drops the card edge on a ringed card and keeps it on the others" do
    resize(1920, 1080)
    claim_on_big_screen
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)

    expect(style("#{big_ring} > .card-edge", "box-shadow")).to eq("none")
    expect(style("#board [data-board-card]:not([data-pick-ring]) > .card-edge", "box-shadow")).not_to eq("none")
  end
end
