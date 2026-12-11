require "rails_helper"

# SPEC §8 Big screen, Small windows (Ended) and Fit; DESIGN v22, Screens > Big screen, Small windows, the parts (Ended)
# and Fit, ended: 8 players of 20-character names, no page scroll, nothing over anything, "Game over", the headline, the
# podium, Play again and Back to the main screen inside the state area, a winner, a tie and a bot winner alike.
RSpec.describe "Big screen on small windows, ended", type: :system do
  include_context "small ended"

  it "fits a 20-character winner at every small window, in dark and light" do
    end_long_names
    visit_big_screen
    expect_ended_fits
    expect(find("#board h2").text).to include(winner_name)
  end

  it "fits a tie at every small window, in dark and light" do
    end_long_names(tie: true)
    visit_big_screen
    expect_ended_fits
    expect(find("#board h2").text).to eq("It's a tie")
    expect(all("[data-podium-bar]").map(&:text)).to eq(["#1", "#1", "#3"])
  end

  it "fits a bot winner at every small window, in dark and light" do
    end_long_names(bot: true)
    visit_big_screen
    expect_ended_fits
    expect(page).to have_css("#board h2 [data-bot-mark]")
    expect(page).to have_css("[data-podium-column] [data-bot-mark]", count: 1)
  end
end
