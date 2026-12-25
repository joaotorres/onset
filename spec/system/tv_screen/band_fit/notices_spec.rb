require "rails_helper"

# SPEC, TV screen > Size: the band's refusal and forfeit notice at the four windows.
RSpec.describe "TV screen band fit, notices", type: :system do
  include_context "tv band fit"

  it "fits a refusal" do
    expect_band_fits(".tv-band-refused") do
      game.call_no_set!(players.last)
      game.refuse_no_set!(caller)
    end
  end

  it "fits a forfeit" do
    # Late enough that its own 5 seconds outlast the measuring.
    expect_band_fits(".tv-band-forfeited") do
      game.forfeit!(caller)
      caller.reload.update_columns(forfeited_at: 1.minute.from_now)
    end
  end
end
