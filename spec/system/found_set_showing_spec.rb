require "rails_helper"

# SPEC §6 (the diagram, Key invariants), §11 The result on the board (Found Set); DESIGN v19,
# Components > Claim border: a found Set stays on a frozen board, bordered green, until the deal.
RSpec.describe "A found Set showing", type: :system do
  include_context "pick ring"

  before { dark! }

  def found_set_by_bob
    room = host_joins(swatch: 0)
    room.start!
    bob = create_player(room, name: "Bob", color: presets[1])
    room.update!(board: (0..11).to_a, deck: (12..80).to_a)
    claim = room.try_claim!(bob)
    ids = set_ids(room.reload)
    [room, claim, ids]
  end

  def found = "[data-claim-border='found']"

  it "borders the three cards green on the big screen, then deals the replacements" do
    resize(1920, 1080)
    room, claim, ids = found_set_by_bob
    visit game_path(room.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)

    claim.submit!(ids)
    expect(page).to have_css("#board #{found}", count: 3)
    expect(page).to have_css("#scoreboard", text: "1")
    _, _, ring, = gap_and_ring("#board [data-board-card]#{found}")
    expect_rgb(ring, page_rgb("green-500"))

    slots = ids.map { |id| room.reload.board.index(id) }
    ClearClaimFlashJob.perform_now(claim)
    expect(page).to have_no_css("#board #{found}")
    expect(page).to have_css("#board [data-board-card]", count: 12)
    expect(room.reload.board).not_to include(*ids)

    # The cards dealt into the Set's slots wear the arrival outline, and no other card does.
    expect(page).to have_css("#board [data-board-card].animate-arrive", count: 3)
    arrived = all("#board [data-board-card]").each_with_index.filter_map { |card, i| i if card[:class].include?("animate-arrive") }
    expect(arrived).to match_array(slots)
  end

  it "borders the cards green on a player screen with SET! and No Set disabled, and on a page opened mid-showing" do
    resize(375, 667)
    room, claim, ids = found_set_by_bob
    visit game_controller_path(room.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    expect(page).to have_css("#set_button[disabled]")

    claim.submit!(ids)
    expect(page).to have_css("[data-board] #{found}", count: 3)
    expect(page).to have_button("SET!", disabled: true)
    expect(page).to have_button("No Set", disabled: true)
    expect(page).to have_no_css("#set_button svg")

    visit game_controller_path(room.code)
    expect(page).to have_css("[data-board] #{found}", count: 3)

    ClearClaimFlashJob.perform_now(claim)
    expect(page).to have_no_css("[data-board] #{found}")
    expect(page).to have_button("SET!")
    expect(page).to have_button("No Set")

    # The cards dealt into the Set's slots wear the arrival outline, and no other card does.
    expect(page).to have_css("[data-board] .animate-arrive", count: 3)
    arrived = all("[data-board] .animate-arrive").map { |card| card["data-card-id"].to_i }
    expect(arrived).to match_array(room.reload.last_dealt)
    expect(room.last_dealt).to eq([12, 13, 14])
  end
end
