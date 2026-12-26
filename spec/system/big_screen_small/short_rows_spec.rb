require "rails_helper"

# DESIGN v32, Shared: Rules added in v32: a landscape window 420px to 519px tall takes the shorter windows' scoreboard
# rows in every state, so 8 players end inside it.
RSpec.describe "Big screen scoreboard rows on short landscape windows", type: :system do
  include_context "small waiting"

  let(:short) { [[932, 430], [1280, 420], [1280, 480], [1280, 519]] }

  def expect_short_rows
    visit_big_screen
    expect(page).to have_css("[data-score-row]", count: 8)
    short.each do |width, height|
      at(width, height)
      rows = rects_of("[data-score-row]")
      window = "at #{width}x#{height}"
      expect(rows.map { |row| row["bottom"] - row["top"] }).to all(be_within(0.1).of(24)), window
      expect(rows.each_cons(2).map { |one, two| two["top"] - one["bottom"] }).to all(be_within(0.1).of(2)), window
      expect(rows.last["bottom"]).to be <= height - 20, window
      expect(style("[data-score-name]", "font-size")).to eq("13px")
      expect(style("[data-players] > h2", "font-size")).to eq("11px")
      expect(rect('button[aria-label="Settings"]')["height"]).to eq(56)
      expect(overflow).to eq([0, 0, 0]), window
    end

    at(1280, 520)
    rows = rects_of("[data-score-row]")
    expect(rows.map { |row| row["bottom"] - row["top"] }).to all(be_within(0.1).of(36))
    expect(rows.last["bottom"]).to be <= 500
  end

  it "are 24px tall, 2px apart and inside the window, waiting, playing and ended" do
    wait_long_names
    game.update!(hide_scores: false)
    expect_short_rows

    game.start!
    game.update!(board: (0...18).to_a, deck: (18..80).to_a)
    expect_short_rows
    expect(style("[data-score-value]", "font-size")).to eq("22px")
    at(1280, 480)
    expect(style("[data-score-value]", "font-size")).to eq("16px")

    game.update!(status: :ended)
    expect_short_rows
  end
end
