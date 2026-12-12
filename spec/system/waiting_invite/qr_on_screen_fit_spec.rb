require "rails_helper"

# SPEC §8 Player screen, state 1 Waiting, The QR on screen and the no-page-scroll line; DESIGN v23 (ticket 213):
# with the QR on screen the host's Waiting with 8 players, 3 bots and both option lines does not scroll, the tile
# keeps its light edge or plain dark look, and it comes back with a room update.
RSpec.describe "Player screen waiting QR on screen, fit and looks", type: :system do
  include_context "settings menu"
  include_context "resizable window"
  include_context "theme"

  let(:tile) { "[data-qr-on-screen]" }

  def host_room_of_eight
    game = host_joins
    game.update!(hide_scores: true, deck_levels: true)
    4.times { |i| game.players.create!(name: "Player #{i}", color: game.free_colors.first) }
    %w[easy medium hard].each { |level| game.add_bot!(level) }
    game
  end

  it "keeps no page scroll with 8 players, host, 3 bots and both option lines at 1024x720 and 1280x800" do
    resize(1280, 800)
    game = host_room_of_eight
    [[1024, 720], [1280, 800]].each do |width, height|
      resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-roster] li", count: 8)
      expect(page).to have_css("[data-option-line]", count: 2)
      expect(page).to have_css(tile, visible: true)
      expect_no_page_scroll
      expect(outside_viewport(tile, "#invite_link_button", "#big_screen_link", "#ready_button")).to eq([]), "#{width}x#{height}"
      # The QR stack fits the invite panel, so the taller invite takes no height from the roster beside it.
      expect(page.evaluate_script("(() => { const i = document.querySelector('section[aria-label=Invite]'); return i.scrollHeight - i.clientHeight; })()")).to eq(0)
      # DESIGN v23's fit: at 1280x800 all 8 host rows show with no scroll inside the roster (ticket 223). 1024x720
      # shows about 7, so it has no row check; eight_players_tall_spec.rb checks a guest's room at 1280x800.
      expect(roster_scrolls?).to be(false), "roster scrolls at 1280x800" if [width, height] == [1280, 800]
    end
  end

  it "draws the tile with the gray-200 edge in light, plain white in dark, and keeps it through a room update" do
    resize(1280, 800)
    game = host_joins
    expect(page).to have_css(tile, visible: true)
    expect(style(tile, "background-color")).to eq(color("white"))
    expect(style(tile, "box-shadow")).to include("inset")
    expect(style(tile, "box-shadow")).to include(color("gray-200"))

    emulate_color_scheme("dark")
    expect(style(tile, "background-color")).to eq(color("white"))
    expect(style(tile, "box-shadow")).to eq("none")

    game.players.create!(name: "Newcomer", color: game.free_colors.first)
    expect(page).to have_css("[data-roster] li", count: 2)
    expect(page).to have_css("#{tile}[role=img]", visible: true)
  end
end
