require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up, A room or player no longer there: the screen stays as it is.
RSpec.describe "Catching up with a room or player gone", type: :system do
  include_context "catch up"

  let(:room) { Game.create! }

  before do
    join_as("Alice", code: room.code)
    expect_answers 1
    room.reload
    page.execute_script("window.speed = 20")
  end

  it "stops at a 404, and asks again at the next connection" do
    replan 404
    while_dropped { create_player(room, name: "Bob") }
    expect_asks 2
    sleep 0.3
    expect(asks).to eq(2)
    expect(page).to have_content("You're in")
    expect(page).to have_no_css("[data-roster]", text: "Bob")

    while_dropped {}
    expect(page).to have_css("[data-roster]", text: "Bob")
  end

  it "leaves the screen as it is once the browser joined the room again as another player" do
    window = open_new_window
    # A second tab gives the browser the new player's cookie.
    page.driver.browser.manage.delete_cookie("player_token")
    within_window(window) { join_as("Bob", code: room.code) }
    window.close
    expect(page).to have_css("[data-roster]", text: "Bob")

    while_dropped { create_player(room, name: "Cat") }
    expect_answers 2
    sleep 0.3

    expect(asks).to eq(2)
    expect(page).to have_css("[data-roster]", text: "Alice\nyou")
    expect(page).to have_no_css("[data-roster]", text: "Cat")
  end
end
