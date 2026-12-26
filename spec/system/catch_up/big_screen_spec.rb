require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up: the big screen after a dropped connection.
RSpec.describe "Catching up on the big screen", type: :system do
  include_context "catch up"

  let(:room) { Game.create! }
  let!(:alice) { create_player(room, name: "Alice", last_seen_at: Time.current) }

  before do
    visit game_path(room.code)
    expect_streams_up
    expect_answers 1
  end

  it "shows a join, the start, a claim, a found Set and game over" do
    while_dropped { create_player(room, name: "Bob", last_seen_at: Time.current) }
    expect(page).to have_css("#board", text: "Bob")
    expect(page).to have_css("#scoreboard", text: "Bob")

    # A set board: about one random deal in thirty holds no Set to claim below.
    while_dropped do
      room.reload.start!
      room.update!(board: (0...12).to_a, deck: (12..80).to_a)
    end
    expect(page).to have_css("[data-playing-board]")
    expect(page).to have_css("#room_tile [data-room-panel]")

    claim = nil
    while_dropped { claim = room.reload.try_claim!(alice) }
    expect(page).to have_css("[data-band-panel=claiming]", text: "Alice")

    while_dropped { claim.submit!(set_ids(room.reload)) }
    expect(page).to have_css("#announcement", text: "Alice found a Set")

    while_dropped { room.reload.update!(status: :ended, flash_claim_id: nil) }
    expect(page).to have_css("[data-ended-board]", text: "Alice")
  end

  it "asks once and redraws nothing when nothing was missed" do
    mark "board", "scoreboard", "announcement", "room_tile"
    while_dropped {}
    expect_answers 2

    expect(asks).to eq(2)
    %w[board scoreboard announcement room_tile].each { |id| expect(marked?(id)).to be(true), "##{id} was redrawn" }
  end

  # The lockout, No Set's block and the forfeit's notice end by the clock, with no write.
  it "redraws only the regions whose timed part ended" do
    room.reload.start!
    room.update!(no_set_refused_at: Time.current, no_set_caller_id: alice.id, no_set_refuser_id: alice.id)
    alice.update!(locked_until: 1.minute.from_now)
    room.reload.broadcast_game_state
    expect(page).to have_css("[data-band-panel=refused]")
    expect(page).to have_css("#scoreboard[data-timed]")
    mark "board", "scoreboard", "announcement", "room_tile"

    while_dropped do
      room.update_column(:no_set_refused_at, 1.minute.ago)
      alice.update_column(:locked_until, 1.second.ago)
    end
    expect(page).to have_no_css("[data-band-panel]")
    expect_answers 2

    expect(%w[board scoreboard announcement room_tile].select { |id| marked?(id) }).to eq(%w[board room_tile])
  end
end
