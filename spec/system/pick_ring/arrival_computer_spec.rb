require "rails_helper"

# DESIGN v12, Components > Pick ring, the arrival outline, on a computer: 3px outline, k of 2px.
RSpec.describe "Pick ring and the arrival outline on a computer", type: :system do
  include_context "pick ring"

  it "starts at 3 plus 2 and steps to 2 at the end of the 3 seconds, the class still on" do
    resize(1024, 640)
    watch_claim_as_alice(picks: [0, 5]).game.update!(last_dealt: [0, 9])
    visit current_path
    expect(page).to have_css(player_ring, count: 2)

    card = "[data-board] [data-card-id='0']"
    expect(page).to have_css("#{card}.animate-arrive[data-claim-border]")
    expect(gap_and_ring(card)[1]).to eq(3 + 2)

    end_arrival(card)
    expect(page).to have_css("#{card}.animate-arrive")
    expect(gap_and_ring(card)[1]).to eq(2)
  end
end
