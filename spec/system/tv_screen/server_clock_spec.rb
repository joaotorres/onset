require "rails_helper"

# SPEC §6, Server-side timers: the TV corrects its clock from /clock, as the app's own screens do.
RSpec.describe "TV screen server clock", type: :system do
  include ActiveSupport::Testing::TimeHelpers

  include_context "tv polls"

  let(:game) { Game.create! }

  # How far the TV's own time is from the browser's, in seconds.
  def clock_offset = page.evaluate_script("window.tvNow() - Date.now()") / 1000.0

  it "corrects the TV's" do
    travel 1.hour
    visit tv_room_path(game.code)
    wait_for_polls(1)
    expect(clock_offset).to be_within(5).of(3600)
  end

  it "leaves the TV's alone when /clock fails, which is no lost connection" do
    allow_any_instance_of(ClocksController).to receive(:show) { |controller| controller.head(:internal_server_error) }
    travel 1.hour
    visit tv_room_path(game.code)
    wait_for_polls(1)
    expect(clock_offset).to eq(0)
    expect(page).to have_no_text("Reconnecting…")
  end
end
