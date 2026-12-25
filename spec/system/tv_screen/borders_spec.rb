require "rails_helper"

# SPEC §11, on the TV screen: a claim's picks in yellow, then the result in green or red, followed by polling
# (DESIGN v30, Components > Claim border).
RSpec.describe "TV screen borders", type: :system do
  include_context "tv polls"

  let(:tv_speed) { 4 }
  let(:game) { Game.create! }
  # 0, 1 and 2 are a Set, 0, 1 and 3 are not.
  let(:board) { (0..11).to_a }

  before do
    on(:phone) { join_as("Alex", code: game.code) }
    create_player(game, name: "Sam", last_seen_at: Time.current)
    game.start!
    game.update!(board: board, deck: (12..80).to_a)
    visit tv_room_path(game.code)
    expect(page).to have_css(".tv-board > g", count: 12)
  end

  # {card id => border color} of the cards that have one.
  def borders
    page.evaluate_script(<<~JS)
      Object.fromEntries([...document.querySelectorAll("[data-claim-border]")].map(b =>
        [b.closest("[data-card-id]").dataset.cardId, getComputedStyle(b).stroke]))
    JS
  end

  def expect_borders(state, ids, color)
    expect(page).to have_css("[data-claim-border=#{state}]", count: ids.size, wait: 5)
    expect(borders).to eq(ids.to_h { |id| [id.to_s, color] })
  end

  def claim_on_phone(ids)
    on(:phone) do
      visit game_controller_path(game.code)
      expect(page).to have_css("turbo-cable-stream-source[connected]", count: 2, visible: :all)
      click_button "SET!"
      expect(page).to have_css("[data-controller='card-selection']")
      ids.each { |id| tap(id) }
    end
    expect_borders("pick", ids, "rgb(250, 204, 21)")
    on(:phone) { click_button "Submit" }
  end

  it "turns a phone's picks yellow, then green for a Set" do
    claim_on_phone([0, 1, 2])
    expect_borders("found", [0, 1, 2], "rgb(34, 197, 94)")
  end

  it "turns a phone's picks yellow, then red for a wrong claim" do
    claim_on_phone([0, 1, 3])
    expect_borders("miss", [0, 1, 3], "rgb(239, 68, 68)")
  end
end
