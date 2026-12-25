require "rails_helper"

# SPEC, TV screen > How it updates: a poll that finds nothing new, and one that finds no room.
RSpec.describe "TV screen with the room unchanged or gone", type: :system do
  include_context "tv polls"

  let(:game) { Game.create! }

  # At the page's real speed: the mark must be there before the first poll.
  it "keeps the same nodes while the room does not change" do
    create_player(game, name: "Ann & <Bo>")
    visit tv_room_path(game.code)
    page.execute_script("document.querySelector('.tv-room').kept = true")
    wait_for_polls(3)
    expect(page.evaluate_script("document.querySelector('.tv-room').kept")).to be(true)
  end

  it "goes to /tv with Room not found once the room is deleted" do
    visit tv_room_path(game.code)
    game.destroy!
    expect(page).to have_text("Room not found", wait: 3)
    expect(page).to have_current_path("/tv")
  end
end
