require "rails_helper"

# jt_telemetry's head script defines window.jtTrack and, in production, loads
# PostHog.
RSpec.describe "Telemetry tag" do
  it "is in the head of a page" do
    get root_path
    scripts = Nokogiri::HTML(response.body).css("head script").map(&:text).join
    expect(scripts).to include("window.jtTrack = function")
  end

  # SPEC §17 Setup: the TV screen's own layout never calls it.
  it "is on neither TV page" do
    [tv_path, tv_room_path(Game.create!.code)].each do |path|
      get path
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("jtTrack")
    end
  end
end
