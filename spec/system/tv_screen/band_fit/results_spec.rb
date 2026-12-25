require "rails_helper"

# SPEC, TV screen > Size: the band's result panels at the four windows.
RSpec.describe "TV screen band fit, results", type: :system do
  include_context "tv band fit"

  it "fits a found Set with its point, a bot's too" do
    caller.update_columns(bot_level: "hard")
    expect_band_fits(".tv-band-found [data-bot-mark]") { flash!(:correct) }
    expect(page).to have_css(".tv-band-points", text: "+1")
  end

  it "fits a wrong claim with its point" do
    expect_band_fits(".tv-band-wrong") { flash!(:wrong) }
    expect(page).to have_css(".tv-band-points", text: "−1")
  end

  it "fits the longest time's up" do
    expect_band_fits(".tv-band-expired") { flash!(:expired, picks: 2, penalized: false) }
  end
end
