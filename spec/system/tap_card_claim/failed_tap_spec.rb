require "rails_helper"

RSpec.describe "A card tap whose claim request fails", type: :system do
  include_context "tap card claim"

  def network(offline:)
    page.driver.browser.network_conditions = {offline: offline, latency: 0, throughput: 0}
  end

  after { network(offline: false) }

  it "gives the board back, so the next tap sends the claim again" do
    network(offline: true)
    card(4).click
    # The failed submission ends: Turbo takes the button out of its busy state.
    expect(page).to have_no_css("form[aria-busy]", wait: 5)
    expect(game.claims.where(player: alice).count).to eq(0)

    network(offline: false)
    card(7).click

    expect(page).to have_content("Your SET!")
    expect(card(7)["aria-pressed"]).to eq("true")
    expect(card(4)["aria-pressed"]).to eq("false")
    expect_server_picks([7])
  end
end
