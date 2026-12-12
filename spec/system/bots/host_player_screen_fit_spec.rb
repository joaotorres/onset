require "rails_helper"

# SPEC.md §8 Player screen (1. Waiting), the no-page-scroll paragraph; DESIGN v23, Components > Add-bot control.
# Split from host_player_screen_spec.rb, over 8 s.
RSpec.describe "The add-bot row on the host's player screen, with the invite and no page scroll", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  def row = "#controller_status [role=group][aria-label='Add a bot']"

  # DESIGN v23 (ticket 218): buttons sized to their content, [height, gap, label size, radius] per layout;
  # landscape's 4px gap and tighter padding let the three fit its roster column at 640x360.
  [[375, 667, 8, [32, 6, "13px", "8px"]], [667, 375, 7, [32, 4, "13px", "8px"]], [667, 375, 8, [32, 4, "13px", "8px"]],
    [640, 360, 8, [32, 4, "13px", "8px"]],
    [1024, 640, 7, [36, 8, "15px", "10px"]], [1024, 640, 8, [36, 8, "15px", "10px"]]].each do |width, height, players, (button_height, gap, size, radius)|
    it "fits #{players} players at #{width}x#{height}" do
      game = host_joins
      (players - 1).times { game.add_bot!("medium") }
      (width < 667) ? emulate_viewport(width, height) : resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-roster] li", count: players)
      expect(page).to have_css(row)
      expect(page).to have_css("section[aria-label=Invite]")
      expect(page).to have_button("I'm ready")
      expect_no_page_scroll

      easy, medium, hard = %w[easy medium hard].map { |level| rect("#add_bot_#{level}") }
      expect([easy, medium, hard].map { |b| b["height"] }).to all(eq(button_height))
      expect(rect(row)["height"]).to eq(button_height) unless players == 8
      expect(hard["right"]).to be <= rect(row)["right"]
      expect(easy["left"]).to be > rect("#{row} > div:first-child")["right"]
      expect(easy["width"]).to be < medium["width"]
      expect(hard["width"]).to be < medium["width"]
      expect(medium["left"] - easy["right"]).to eq(gap)
      expect(hard["left"] - medium["right"]).to eq(gap)
      button = find("#add_bot_easy")
      expect(style_of(button, "font-size")).to eq(size)
      expect(style_of(button, "font-weight")).to eq("600")
      expect(style_of(button, "border-top-left-radius")).to eq(radius)
    end
  end
end
