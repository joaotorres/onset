require "rails_helper"

# DESIGN v22, Shared: Rules added in v22 and Screens > Big screen, Small windows, Fit: the board's gap by step, the
# card size formula, and the claim border following the gap (Components > Claim border).
RSpec.describe "Big screen on small windows, board", type: :system do
  include_context "small big screen"
  include_context "pick ring"

  it "steps the gap: 8px on phones, 12px on a tablet, 16px on L2 and 24px from 1280x720" do
    play_long_names
    visit_big_screen
    {[375, 667] => 8, [667, 375] => 8, [768, 1024] => 12, [1280, 600] => 16, [1024, 768] => 16, [1280, 720] => 24}.each do |(width, height), gap|
      at(width, height)
      expect(board_gap).to be_within(0.5).of(gap), "at #{width}x#{height}"
    end
  end

  # Screens > Big screen, Small windows, Fit, playing with 18 cards.
  it "sizes 18 cards as the Fit table, within 2px" do
    play_long_names
    visit_big_screen
    {[360, 640] => [48, 67], [375, 667] => [51, 72], [390, 844] => [54, 76], [640, 800] => [63, 88], [768, 1024] => [108, 152],
     [640, 360] => [48, 68], [667, 375] => [52, 73], [844, 390] => [56, 78], [1280, 600] => [80, 112], [1024, 768] => [92, 129]}.each do |(width, height), (w, h)|
      at(width, height)
      sizes = card_sizes
      expect(sizes.size).to eq(18)
      expect(sizes.first[0]).to be_within(2).of(w), "card width at #{width}x#{height}"
      expect(sizes.first[1]).to be_within(2).of(h), "card height at #{width}x#{height}"
    end
  end

  it "sizes 12 cards 52x73 at 667x375" do
    play_long_names(cards: 12)
    at(667, 375)
    visit_big_screen
    width, height = card_sizes.first
    expect(width).to be_within(2).of(52)
    expect(height).to be_within(2).of(73)
  end

  it "keeps a pick's border inside half the gap, so two neighbouring picks never touch" do
    claim_on_big_screen(picks: [0, 1])
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)
    {[375, 667] => [1, 3], [667, 375] => [1, 3], [768, 1024] => [2, 5], [1280, 600] => [2, 6], [1280, 720] => [3, 9]}.each do |(width, height), spreads|
      at(width, height)
      _, gap_spread, _, ring_spread = gap_and_ring(big_ring)
      expect([gap_spread, ring_spread]).to eq(spreads), "at #{width}x#{height}"
      expect(ring_spread).to be < board_gap / 2.0
    end
  end
end
