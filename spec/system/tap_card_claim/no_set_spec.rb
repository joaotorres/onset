require "rails_helper"

RSpec.describe "Tapping a card during a No Set countdown", type: :system do
  include_context "tap card claim"

  before do
    game.call_no_set!(bob)
    expect(page).to have_content("No Set called by Bob")
  end

  it "cancels the call and opens the claim with the tapped card picked" do
    card(4).click

    expect(page).to have_content("Your SET!")
    expect(page).to have_no_content("No Set called by")
    expect(game.reload).not_to be_no_set_active
    expect(card(4)["aria-pressed"]).to eq("true")
    expect(count_text).to all(eq("1"))
    expect_server_picks([4])
  end
end
