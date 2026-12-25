require "rails_helper"

# SPEC, TV screen > How it updates and What it shows, Ended: a game's end and the next one's start reach the TV by polling.
RSpec.describe "TV screen end and replay", type: :system do
  include_context "tv polls"

  let(:game) { Game.create!(mode: :quick, hide_scores: true) }

  it "shows a Hide scores game's end and the vote that starts the next one, with no reload" do
    on(:phone) { join_as("Alex", code: game.code) }
    sam = create_player(game, name: "Sam", score: 2, last_seen_at: Time.current)
    game.reload.start!
    visit tv_room_path(game.code)
    mark_page
    expect(page).to have_text("Scores hidden")

    game.players.find_by!(name: "Alex").update!(score: 5)
    game.reload.update!(status: :ended, board: [], deck: [], discard: [])
    expect(page).to have_css(".tv-ended-headline", text: "Alex wins", wait: 3)
    expect(page).to have_css(".tv-podium-column", count: 2)
    expect(page.all("[data-score-value]").map(&:text)).to eq(%w[5 2])
    expect(page).to have_no_text("Scores hidden")
    expect(page).to have_text("Tap Play again on your screen")
    expect(page).to have_no_text("waiting for")

    on(:phone) do
      visit game_controller_path(game.code)
      click_button "Play again"
    end
    expect(page).to have_text("waiting for 1 more", wait: 3)

    game.reload.vote_play_again!(sam.reload)
    expect(page).to have_css(".tv-board", wait: 3)
    expect(page).to have_no_css(".tv-ended")
    expect(same_page?).to be(true)
  end
end
