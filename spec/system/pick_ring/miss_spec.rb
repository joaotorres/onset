require "rails_helper"

# SPEC §11, The result on the board (Wrong or time's up); DESIGN v19, Components > Claim border:
# a wrong claim's cards, or a time's up's picks, wear the same border in red.
RSpec.describe "Claim border after a wrong claim or a time's up", type: :system do
  include_context "pick ring"

  before { dark! }

  def room_with_bob_claiming(picks)
    room = host_joins(swatch: 0)
    room.start!
    bob = create_player(room, name: "Bob", color: presets[1])
    room.update!(board: (0..11).to_a, deck: (12..80).to_a)
    claim = room.try_claim!(bob)
    claim.pick!(picks)
    [room, claim]
  end

  def visit_big_screen_of(room)
    visit game_path(room.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
  end

  it "turns a wrong claim's three cards red in place on a player screen, then clears on the next SET!" do
    resize(375, 667)
    room, claim = room_with_bob_claiming(non_set_ids(Game.new(board: (0..11).to_a)))
    visit game_controller_path(room.code)
    expect(page).to have_css(player_ring, count: 3)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    before = rects("[data-board] [data-card-id]")

    claim.expire!
    expect(page).to have_css(player_miss, count: 3)
    expect(page).not_to have_css("[data-board] [data-claim-border='pick']")
    gap, gap_spread, ring, ring_spread = gap_and_ring(player_miss)
    expect_rgb(gap, page_rgb("gray-950"))
    expect_rgb(ring, page_rgb("red-500"))
    expect([gap_spread, ring_spread]).to eq([1, 3])
    expect(rects("[data-board] [data-card-id]")).to eq(before)

    cy = create_player(room.reload, name: "Cy", color: presets[2])
    room.try_claim!(cy)
    expect(page).to have_no_css(player_miss)
  end

  it "borders a time's up's two picks red on the big screen, and none for no picks" do
    resize(1920, 1080)
    room, claim = room_with_bob_claiming([0, 4])
    visit_big_screen_of(room)
    expect(page).to have_css(big_ring, count: 2)

    claim.expire!
    expect(page).to have_css(big_miss, count: 2)
    expect(page).to have_css("#announcement", text: "2 cards picked, not 3")
    expect(page).to have_no_css("#announcement svg")
    _, _, ring, ring_spread = gap_and_ring(big_miss)
    expect_rgb(ring, page_rgb("red-500"))
    expect(ring_spread).to eq(9)

    cy = create_player(room.reload, name: "Cy", color: presets[2])
    room.try_claim!(cy)
    expect(page).to have_no_css(big_miss)
    expect(page).to have_css("#announcement", text: "is calling SET!")
  end

  it "borders nothing for a time's up with no picks, and clears after 5 seconds" do
    resize(1920, 1080)
    room, claim = room_with_bob_claiming([])
    visit_big_screen_of(room)
    claim.expire!
    expect(page).to have_css("#announcement", text: "No cards picked")
    expect(page).to have_no_css("#board [data-claim-border]")
    expect(room.reload.flash_claim_id).to eq(claim.id)

    ClearClaimFlashJob.perform_now(claim)
    expect(page).to have_no_css("#announcement", text: "No cards picked")
    expect(room.reload.flash_claim_id).to be_nil
  end

  it "draws the red border in light too: red-600 on gray-50" do
    resize(1920, 1080)
    emulate_color_scheme("light")
    room, claim = room_with_bob_claiming([0, 4])
    claim.expire!
    visit_big_screen_of(room)
    expect(page).to have_css(big_miss, count: 2)
    gap, _, ring, = gap_and_ring(big_miss)
    expect_rgb(gap, page_rgb("gray-50"))
    expect_rgb(ring, page_rgb("red-600"))
    expect(room.reload.flash_claim_id).to eq(claim.id)
  end
end
