require "rails_helper"

# SPEC §8 Player screen, Top row: in portrait on Waiting "Room CODE" and the
# settings button sit at the right end of the header, the score right after the
# name, the footer gone, at 375x667 with 8 players. Game over: portrait_over_spec.rb.
RSpec.describe "Player screen top row, portrait", type: :system do
  include_context "player screen top row"
  include_context "player screen with 8 players and 18 cards", 375, 667

  it "sits at the header's right end on the host's Waiting screen with bots, the score after a truncated name" do
    host_waiting!
    visit game_controller_path(game.code)
    expect(page).to have_content("You're in")
    expect(page).to have_css('[aria-label="Add a bot"]')
    expect_top_row("waiting", right: 8)
    # At 375px the header leaves a name about 70 to 100px, by the room code's letters.
    {"Ada" => false, "Bartholomew Ashworth" => true, "W" * 20 => true}.each do |name, truncated|
      me.update!(name: name)
      visit game_controller_path(game.code)
      expect(page).to have_css("header [data-header-name]", text: name)
      expect_score_after_name("waiting", truncated: truncated)
    end
    expect(overflow).to eq([0, 0, 0])
    expect_menu_below("waiting")
  end
end
