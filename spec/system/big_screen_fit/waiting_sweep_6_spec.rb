require "rails_helper"

# SPEC §8 Big screen, Fit: 6 players with 20-character names fit at every height from 720px to 1080px.
RSpec.describe "Big screen waiting fit sweep, 6 long names", type: :system do
  include_context "waiting fit"

  let(:player_names) { LONG_NAMES.first(6) }

  it "fits at every height at 1280px wide" do
    resize(1280, 1080)
    visit_big_screen
    SWEEP_HEIGHTS.each { |h| expect_waiting_fits_at(1280, h) }
  end
end
