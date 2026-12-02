require "rails_helper"

# SPEC.md, §8 Player screen (no page scroll); DESIGN v10, Components > Remove control: 8 players with 3 bots
# and the add-bot control on the host's own screen, each remove control at least 24x24 px.
RSpec.describe "The host's player screen with remove controls", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  [[375, 667], [667, 375], [1024, 640]].each do |w, h|
    it "leaves no page scroll at #{w}x#{h}, 8 players with 3 bots" do
      resize(w, h)
      visit root_path
      click_button "Start a game"
      fill_in "player[name]", with: "Alice"
      click_button "Join"
      expect(page).to have_content("You're in")
      game = Game.last
      3.times { game.add_bot!("medium") }
      4.times { |i| game.players.create!(name: "Player #{i}", color: game.free_colors.first) }
      expect(page).to have_css("[data-roster] li", count: 8)
      expect(page).to have_css("[id^=remove_bot_]", count: 3)
      scroll_height, inner_height, scroll_width, inner_width = page_scroll
      expect(scroll_height).to eq(inner_height)
      expect(scroll_width).to eq(inner_width)
      sizes = page.evaluate_script("[...document.querySelectorAll('[id^=remove_bot_]')].map((el) => Math.min(el.offsetWidth, el.offsetHeight))")
      expect(sizes).to all(be >= 24)
    end
  end
end
