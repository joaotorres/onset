require "rails_helper"

# SPEC §8 Big screen, Fit: the ended screen with 8 players fits at every height from 720px to 1080px.
RSpec.describe "Big screen ended fit sweep", type: :system do
  include_context "ended fit"

  it "fits at every height at 1280px wide" do
    resize(1280, 1080)
    visit_big_screen
    SWEEP_HEIGHTS.each do |h|
      resize(1280, h)
      misfits = ended_misfits
      expect(misfits).to eq([]), "at 1280x#{h}: #{misfits.join(", ")}"
    end
  end
end
