require "rails_helper"

# SPEC §10 Visual system, Animations keep their clock (ticket 191).
RSpec.describe AnimationClockHelper, type: :helper do
  include ActiveSupport::Testing::TimeHelpers

  around { |example| freeze_time { example.run } }

  it "starts the animation the seconds since the stamp ago, to three decimals" do
    expect(helper.animation_clock_style(1.5.seconds.ago)).to eq("animation-delay: -1.500s")
  end

  [0.25, 0.4, 1, 2.9996, 3.7, 14.123456].each do |seconds|
    it "renders #{seconds} seconds as a negative delay" do
      expect(helper.animation_clock_style(seconds.seconds.ago)).to eq(format("animation-delay: -%.3fs", seconds))
    end
  end

  it "clamps a stamp in the future at 0" do
    expect(helper.animation_clock_style(2.seconds.from_now)).to eq("animation-delay: 0.000s")
  end

  it "is nil for a nil stamp" do
    expect(helper.animation_clock_style(nil)).to be_nil
  end
end
