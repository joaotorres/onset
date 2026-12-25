require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up: play and game over on the player screen after a dropped connection.
RSpec.describe "Catching up on play", type: :system do
  include_context "catch up"

  let(:room) { Game.create! }
  let!(:bob) { create_player(room, name: "Bob", last_seen_at: Time.current) }
  let(:alice) { room.players.find_by!(name: "Alice") }

  before do
    join_as("Alice", code: room.code)
    room.reload.start!
    expect(page).to have_css("#set_button")
  end

  it "shows another player's claim with its picks, the found Set, game over and the new game" do
    set = set_ids(room)
    claim = nil

    while_dropped do
      claim = room.reload.try_claim!(bob)
      claim.pick!(set.first(2))
    end
    expect(page).to have_css("[data-panel]", text: "Bob")
    expect(page).to have_css("[data-claim-border='pick']", count: 2)

    while_dropped { claim.submit!(set) }
    expect(page).to have_css("[data-found-panel]")

    while_dropped { room.reload.update!(status: :ended, flash_claim_id: nil) }
    expect(page).to have_css("[data-winner-line]", text: "Bob")

    while_dropped { room.reload.restart! }
    expect(page).to have_css("#set_button:enabled")
    expect(page).to have_css("[data-card-id]", count: 12)
  end

  it "shows its own claim judged after Submit, then SET! back once the lockout ended" do
    wrong = non_set_ids(room)
    click_button "SET!"
    expect(page).to have_css("[data-controller='card-selection']")
    wrong.each { |id| tap(id) }
    expect(page).to have_css("#submit_button:enabled")

    while_dropped do
      find("#submit_button").click
      expect(page).to have_css("[data-state=submitted]")
      Timeout.timeout(5) { sleep 0.05 until alice.reload.locked? }
    end
    expect(page).to have_css("#set_button[aria-label='SET! locked']")

    # The clock alone ends a lockout: no row is written, so the version stays.
    while_dropped { alice.update_column(:locked_until, 1.second.ago) }
    expect(page).to have_css("#set_button:enabled")
  end

  it "keeps the picks of its running claim" do
    picks = room.board.first(2)
    click_button "SET!"
    expect(page).to have_css("[data-controller='card-selection']")
    picks.each { |id| tap(id) }
    Timeout.timeout(5) { sleep 0.05 until room.reload.current_claim.card_ids == picks }
    mark "controller_status"

    while_dropped {}
    expect_answers 2

    # The picks were saved since the region was drawn, so it was drawn again.
    expect(marked?("controller_status")).to be(false)
    picks.each { |id| expect(page).to have_css("[data-card-id='#{id}'][aria-pressed='true']") }
    expect(page).to have_css("[data-card-selection-target='count']", text: "2")
  end
end
