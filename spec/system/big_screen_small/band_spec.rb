require "rails_helper"

# DESIGN v22, Shared: Rules added in v22: the band's height by window, the same in every playing state, its empty box
# taking no room while waiting and once ended on a small window, and the idle text's compact size.
RSpec.describe "Big screen on small windows, band", type: :system do
  include_context "small big screen"

  def band_height = rect("#announcement")["height"]

  it "is 144px from 500px tall, 112px from 420px, 80px under 420px" do
    play_long_names
    visit_big_screen
    {[375, 667] => 144, [390, 844] => 144, [800, 450] => 112, [450, 450] => 112, [667, 375] => 80, [844, 390] => 80, [1280, 720] => 144}.each do |(width, height), band|
      at(width, height)
      expect(band_height).to eq(band), "at #{width}x#{height}"
    end
  end

  it "keeps one height through idle, claiming and No Set on one window" do
    players = add_players(3)
    game.start!
    at(667, 375)
    visit_big_screen
    expect(page).to have_content("Spot a Set?")
    heights = [band_height]

    game.try_claim!(players.first)
    visit_big_screen
    expect(page).to have_content("is calling SET!")
    heights << band_height

    game.update!(claim_player_id: nil, claim_started_at: nil)
    game.call_no_set!(players.last)
    visit_big_screen
    expect(page).to have_content("called No Set")
    heights << band_height
    expect(heights).to eq([80, 80, 80])
  end

  it "sets the idle text 16px on P1 and 15px on L1" do
    play_long_names
    visit_big_screen
    at(375, 667)
    expect(font_px("#announcement p")).to eq("16px")
    at(667, 375)
    expect(font_px("#announcement p")).to eq("15px")
  end

  it "takes no height while waiting on a small window, and keeps its box from 1280x720" do
    add_players(3)
    at(375, 667)
    visit_big_screen
    expect(page).to have_css("#start_button")
    expect(band_height).to eq(0)
    at(667, 375)
    expect(band_height).to eq(0)
    at(1280, 720)
    expect(band_height).to eq(144)
  end

  it "takes no height once ended on a small window" do
    add_players(3)
    game.update!(status: :ended)
    at(375, 667)
    visit_big_screen
    expect(page).to have_button("Play again")
    expect(band_height).to eq(0)
  end
end
