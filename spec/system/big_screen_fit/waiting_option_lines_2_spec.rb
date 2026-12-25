require "rails_helper"

# SPEC §8 Big screen, Waiting and Fit: any two option lines, 8 players with 20-character names, 3 of them bots.
RSpec.describe "Big screen waiting fit sweep, two option lines", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES }
  let(:bot_count) { 3 }

  # The two widest lines at every width, the other pairs where the column is narrowest.
  {
    {mode: :quick, win_by_two: true, deck_levels: true} => OPTION_LINE_WIDTHS,
    {mode: :quick, win_by_two: true, hide_scores: true} => [1280],
    {deck_levels: true, hide_scores: true} => [1280]
  }.each do |options, widths|
    context "with #{options.except(:mode).keys.join(" and ")}" do
      let(:game) { Game.create!(**options) }

      it "fits at every height, with either address" do
        expect(option_line_misfits(lines: 2, widths: widths)).to eq([])
      end
    end
  end
end
