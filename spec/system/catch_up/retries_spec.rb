require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up: a request that fails, and the page Back restores.
RSpec.describe "Catching up again", type: :system do
  include_context "catch up"

  let(:room) { Game.create! }

  before do
    join_as("Alice", code: room.code)
    expect_answers 1
    room.reload
  end

  it "asks again a second after no connection, an error and no answer in 5 seconds, until one succeeds" do
    replan "fail", 500, "hold"
    page.execute_script("window.speed = 10; window.waits = []")
    while_dropped { create_player(room, name: "Bob") }

    expect(page).to have_css("[data-roster]", text: "Bob")
    expect_asks 5
    expect(page.evaluate_script("window.waits.filter(ms => ms === 5000 || ms === 1000)"))
      .to eq([5000, 1000, 5000, 1000, 5000, 1000, 5000])
    sleep 0.3
    expect(asks).to eq(5)
  end

  it "stops asking when the connection drops" do
    replan(*["fail"] * 50)
    page.execute_script("window.speed = 10")
    while_dropped {}
    expect(page).to have_css("html[data-asks='4']")
    drop_connection
    stopped = asks
    sleep 0.4

    expect(asks).to eq(stopped)
  end

  it "shows the room as it is now on Back from How to play, never raw streams" do
    click_link "How to play"
    expect(page).to have_content("Find three cards that make a Set.")
    create_player(room, name: "Bob", last_seen_at: Time.current)
    room.reload.start!
    page.go_back

    expect(page).to have_css("#set_button", wait: 5)
    expect(page).to have_css("h1", text: room.code, visible: :all)
    expect(page).to have_no_css("turbo-stream", visible: :all)
  end

  # The browser's own copy of the page, once Turbo's is gone.
  it "loads the page, never the streams, on Back from another site's page" do
    while_dropped {}
    expect_answers 2
    visit clock_path
    page.go_back

    expect(page).to have_content("You're in")
    expect(page).to have_css("html[lang]")
    expect_streams_up
  end
end
