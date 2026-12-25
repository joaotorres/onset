require "rails_helper"

# SPEC §8 Big screen, Waiting and Fit: all three option lines, 8 players with 20-character names, 3 of them bots.
RSpec.describe "Big screen waiting fit sweep, three option lines", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }
  let(:game) { Game.create!(mode: :quick, win_by_two: true, deck_levels: true, hide_scores: true) }

  it "fits at every height and width, with either address" do
    expect(option_line_misfits(lines: 3)).to eq([])
  end
end
