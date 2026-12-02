require "rails_helper"

# SPEC §10 Big screen grid: cards take the largest size at which cards / 3 columns fit the play area's width and 3 rows its height.
RSpec.describe "Big screen playing fit", type: :system do
  include_context "playing fit"

  [12, 15, 18].each do |count|
    it "fits #{count} cards at every checked size" do
      start_with_cards(count)
      visit_big_screen
      PLAYING_SIZES.each do |width, height|
        resize(width, height)
        expect(card_misfits).to eq([]), "#{count} cards at #{width}x#{height}"
      end
    end
  end

  it "keeps 18 cards 240px tall at 1920x1080" do
    start_with_cards(18)
    resize(1920, 1080)
    visit_big_screen
    heights = rects_of("#board [data-board-card]").map { |c| c["bottom"] - c["top"] }
    expect(heights.size).to eq(18)
    heights.each { |h| expect(h).to be_within(0.5).of(240) }
  end

  it "follows a live resize without a reload" do
    start_with_cards(18)
    resize(1920, 1080)
    visit_big_screen
    resize(1280, 1024)
    expect(card_misfits).to eq([])
  end

  it "keeps the grid centred in the play area" do
    start_with_cards(12)
    resize(1920, 1080)
    visit_big_screen
    cards = rects_of("#board [data-board-card]")
    board = rect("#board")
    left = cards.map { |c| c["left"] }.min - board["left"]
    right = board["right"] - cards.map { |c| c["right"] }.max
    expect(left).to be_within(1).of(right)
  end
end
