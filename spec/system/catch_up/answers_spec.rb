require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up: which answers a screen shows, and what it does with the rest.
RSpec.describe "Catching up answers", type: :system do
  include_context "catch up"

  let(:room) { Game.create! }

  before do
    join_as("Alice", code: room.code)
    expect_answers 1
    room.reload
  end

  it "asks once for both of the player's streams and redraws nothing on a load that missed nothing" do
    visit game_controller_path(room.code)
    mark "controller_status"
    expect_streams_up
    expect_answers 1

    expect(asks).to eq(1)
    expect(marked?("controller_status")).to be(true)
  end

  it "keeps the focus on a control it redraws" do
    page.execute_script("document.getElementById('how_to_play_link').focus()")
    while_dropped { create_player(room, name: "Bob") }

    expect(page).to have_css("[data-roster]", text: "Bob")
    expect(focused_id).to eq("how_to_play_link")
  end

  it "leaves a newer broadcast that landed while an older answer was out" do
    replan "hold"
    while_dropped {}
    expect_held
    create_player(room, name: "Bob")
    expect(page).to have_css("[data-roster]", text: "Bob")
    mark "controller_status"
    let_go
    expect_answers 2

    expect(marked?("controller_status")).to be(true)
    expect(page).to have_css("[data-roster]", text: "Bob")
  end

  it "leaves a broadcast of the same version that landed while the answer was out" do
    alice = room.players.first
    room.start!
    alice.update!(locked_until: 1.minute.from_now)
    alice.reload.broadcast_controller_status
    expect(page).to have_css("#set_button[aria-label='SET! locked']")

    replan "hold"
    while_dropped {}
    expect_held
    alice.update_column(:locked_until, 1.second.ago)
    alice.broadcast_controller_status
    expect(page).to have_css("#set_button:enabled")
    let_go
    expect_answers 2

    expect(page).to have_css("#set_button:enabled")
  end
end
