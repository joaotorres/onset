require "rails_helper"

# DESIGN v28, Player screen Waiting: the Win by 2 line is the third line under "You're in"; with
# 8 players no Waiting screen scrolls (the roster gives up the height).
RSpec.describe "Player screen waiting with three option lines", type: :system do
  include_context "waiting invite"

  let(:game) { Game.create!(mode: :quick, win_by_two: true, deck_levels: true, hide_scores: true) }

  before do
    join_as("Bartholomew Ashworth", code: game.code)
    add_players(7)
  end

  [[375, 667], [667, 375], [1024, 640]].each do |width, height|
    it "shows all three lines and keeps no page scroll at #{width}x#{height}" do
      resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-roster] li", count: 8)
      expect(page).to have_css("[data-option-line]", count: 3, visible: :all)
      expect(page).to have_content("First to 5, and a win needs a 2-point lead")
      expect(page).to have_css("[data-option-line] svg[data-win-by-two-mark][aria-hidden=true]", count: 1, visible: :all)
      expect_no_page_scroll
    end
  end
end
