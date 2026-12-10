require "rails_helper"

# DESIGN v14, Player screen Waiting: two option lines under "You're in" in portrait, the body gap
# stepping from 14px to 12px, and no page scroll in any layout with 8 players.
RSpec.describe "Player screen waiting with both options", type: :system do
  include_context "waiting invite"

  let(:game) { Game.create!(deck_levels: true, hide_scores: true) }

  before do
    join_as("Bartholomew Ashworth", code: game.code)
    add_players(7)
  end

  [[375, 667], [667, 375], [1024, 640]].each do |width, height|
    it "shows both lines and keeps no page scroll at #{width}x#{height}" do
      resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-roster] li", count: 8)
      expect(page).to have_css("[data-option-line]", count: 2, visible: :all)
      expect(page).to have_content("The deck shows as beginning, middle or end")
      expect_no_page_scroll
    end
  end
end
