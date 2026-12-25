require "rails_helper"

# SPEC §8 Big screen, Waiting and Fit: one option line, 8 players with 20-character names, 3 of them bots.
RSpec.describe "Big screen waiting fit sweep, one option line", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }
  # The widest of the three lines.
  let(:game) { Game.create!(deck_levels: true) }

  it "fits at every height and width, with either address" do
    expect(option_line_misfits(lines: 1)).to eq([])
  end
end
