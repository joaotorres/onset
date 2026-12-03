require "rails_helper"

# SPEC §8 Player screen, state 4; DESIGN v12, Components > players/controller/_status_panel: the
# caller's color changes no rectangle on a phone.
RSpec.describe "Someone else claiming keeps the phone's rectangles", type: :system do
  include_context "player screen theme"
  include_context "player screen with 3 players and 12 cards", 375, 667

  it_behaves_like "keeps the player screen's rectangles", [375, 667], [667, 375]
end
