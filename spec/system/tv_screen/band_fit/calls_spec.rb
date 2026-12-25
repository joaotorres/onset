require "rails_helper"

# SPEC, TV screen > Size: the band's two calls at the four windows.
RSpec.describe "TV screen band fit, calls", type: :system do
  include_context "tv band fit"

  it "fits a bot's claim" do
    caller.update_columns(bot_level: "hard")
    expect_band_fits(".tv-band-claiming [data-bot-mark]") { game.try_claim!(caller) }
  end

  it "fits a No Set call with its count" do
    expect_band_fits(".tv-band-no_set") { game.call_no_set!(caller) }
    expect(page).to have_css(".tv-band-votes", text: "1/8")
  end
end
