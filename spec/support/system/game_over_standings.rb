# Shared by the spec files in spec/system/game_over_standings/.
RSpec.shared_context "game over standings" do
  include_context "resizable window"

  let(:game) { Game.create! }

  before do
    visit join_game_players_path(game.code)
    fill_in "player[name]", with: "Bartholomew Ashworth"
    all("label.cursor-pointer").first.click
    click_button "Join"
    expect(page).to have_current_path(game_controller_path(game.code))

    ["Alexandria Pemberton", "Samuel Wainwright", "Priya Ramanathan", "Jonas Oppenheimer",
      "Mei Lin Takahashi", "Tomás Villanueva", "Leopold Fairweather"].each { |name| create_player(game, name: name) }
    game.players.order(:id).zip([6, 7, 4, 3, 2, 3, 1, 0]).each { |p, s| p.update!(score: s) }
    game.update!(status: :ended, board: [], deck: [], discard: [])
  end
end

# One file per size, so each stays under the spec-file time limit.
RSpec.shared_examples "game over standings fit" do |width, height|
  it "keeps no page scroll with 8 players at #{width}x#{height}" do
    resize(width, height)
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-standings] li", count: 8)
    expect_no_page_scroll
    expect(page).to have_button("Play again")
    expect_link_under("#play_again_button", width)
  end

  it "keeps no page scroll and the link whole once voted at #{width}x#{height}" do
    game.update!(start_voters: [game.players.order(:id).first.id])
    resize(width, height)
    visit game_controller_path(game.code)
    expect(page).to have_content("Ready ✓")
    expect_no_page_scroll
    expect_link_under("#controller_status p.border-green-700", width)
  end

  # SPEC §8 Player screen, state 8: a 44px block directly under the button or the voted line, never clipped.
  def expect_link_under(above, width)
    expect(page).to have_link("Back to the main screen", href: "/")
    link = rect("#main_screen_link")
    expect(link["height"]).to be >= 44
    expect(link["top"]).to be_within(1).of(rect(above)["bottom"])
    expect(link["top"]).to be >= 0
    expect(link["bottom"]).to be <= page.evaluate_script("window.innerHeight")
    expect(link["width"]).to be > 200
    list = rect("[data-standings]")
    expect(link["top"] >= list["bottom"] || link["left"] >= list["right"] || link["right"] <= list["left"]).to be(true)
    size = page.evaluate_script("getComputedStyle(document.querySelector('#main_screen_link')).fontSize")
    expect(size).to eq({375 => "16px", 667 => "15px", 1024 => "18px"}.fetch(width))
  end
end
