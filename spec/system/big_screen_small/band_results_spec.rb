require "rails_helper"

# SPEC §8 Big screen, Announcement band and Small windows; Hide scores; DESIGN v22, Shared: Rules added in v22:
# the Correct, Wrong and Time's up panels at their compact sizes inside the band, and no "+1" or "−1" in a
# Hide scores room while the game runs.
RSpec.describe "Big screen on small windows, band results", type: :system do
  include_context "small band panels"

  before { play_long_names }

  {"Correct" => :correct!, "Wrong" => :wrong!, "Time's up" => :time_up!}.each do |panel, state|
    it "fits the #{panel} panel inside the band at every small window, dark and light" do
      send(state)
      visit_big_screen
      expect_panel_fits
    end
  end

  it "shows the point at the right of the result panels" do
    wrong!
    visit_big_screen
    at(667, 375)
    expect(page).to have_css("#announcement [data-band-points]", text: "−1")
  end

  {"Correct" => :correct!, "Wrong" => :wrong!}.each do |panel, state|
    it "shows no point on the #{panel} panel in a Hide scores room, on small windows and from 1280x720" do
      game.update!(hide_scores: true)
      send(state)
      visit_big_screen
      [[375, 667], [667, 375], [1280, 720]].each do |width, height|
        at(width, height)
        expect(page).to have_css("#announcement [data-band-headline]")
        expect(find("#announcement")).to have_no_text("+1").and have_no_text("−1")
        expect(page).to have_no_css("#announcement [data-band-points]")
      end
    end
  end
end
