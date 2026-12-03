require "rails_helper"

# DESIGN v12, Components > Pick ring, the arrival outline: a ringed card that wears the
# outline clears it while it shows (SPEC §11). Its own file: it waits out the 3 seconds.
RSpec.describe "Pick ring and the arrival outline on the big screen", type: :system do
  include_context "pick ring"

  it "starts at the outline's extent plus k and steps to k at the end of the 3 seconds, the class still on" do
    resize(1920, 1080)
    # last_dealt set directly: no clear job, so the class stays on the card after the animation.
    claim_on_big_screen
    game.update!(last_dealt: [0, 9])
    visit_big_screen
    expect(page).to have_css(big_ring, count: 2)

    card = "#board [data-board-card]:nth-child(1)"
    expect(page).to have_css("#{card}.animate-arrive[data-pick-ring]")
    expect(gap_and_ring(card)[1]).to eq(8 + 3)
    expect(style("#board [data-board-card]:nth-child(10)", "outline-width")).to eq("4px")

    expect(page).to have_css("#{card}.animate-arrive")
    sleep 3.3
    expect(page).to have_css("#{card}.animate-arrive")
    expect(gap_and_ring(card)[1]).to eq(3)
  end

  it "has its ring at k on a card that kept the class past the 3 seconds when it is picked" do
    resize(1920, 1080)
    claim_on_big_screen(picks: [5])
    game.update!(last_dealt: [0])
    visit_big_screen
    card = "#board [data-board-card]:nth-child(1)"
    expect(page).to have_css("#{card}.animate-arrive")
    sleep 3.3

    page.execute_script(<<~JS)
      const el = document.querySelector(#{card.to_json})
      el.setAttribute("data-pick-ring", "")
      el.style.setProperty("--caller", "#E74C3C")
    JS
    expect(gap_and_ring(card)[1]).to eq(3)
  end
end
