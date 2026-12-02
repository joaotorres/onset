require "rails_helper"

# SPEC §8 Settings menu, "The year": one request at a time, the last answer sent
# is for the last pick, and a failed request never leaves an older pick behind.
RSpec.describe "Display preference requests in flight and failing", type: :system do
  include_context "settings menu"
  include_context "display preference requests"

  before do
    emulate_color_scheme("light")
    visit root_path
    record_tracks
    open_settings
  end

  it "holds a pick made while one is out and sends it, with the later picks, when the first returns" do
    watch_prefs!("hold")
    choose "Light", allow_label_click: true
    choose "Dark", allow_label_click: true
    choose "Color-blind", allow_label_click: true

    expect(pref_bodies).to eq([{"theme" => "light", "card_colors" => "classic"}])
    release_prefs!
    wait_for_prefs_done(2)
    expect(pref_bodies).to eq([
      {"theme" => "light", "card_colors" => "classic"},
      {"theme" => "dark", "card_colors" => "colorblind"}
    ])
    expect(prefs_in_flight_max).to eq(1)
    expect(theme_cookie[:value]).to eq("dark")
    expect(card_colors_cookie[:value]).to eq("colorblind")
  end

  [["a 422", "422"], ["a 429", "429"], ["a network error", "network"]].each do |name, mode|
    it "still applies the pick at once and keeps both cookies equal to the page's picks after #{name}" do
      watch_prefs!(mode)
      choose "Dark", allow_label_click: true
      expect(page_background).to eq(color("gray-950"))
      wait_for_prefs_done(1)
      choose "Color-blind", allow_label_click: true
      wait_for_prefs_done(2)

      expect(theme_cookie[:value]).to eq("dark")
      expect(card_colors_cookie[:value]).to eq("colorblind")
      expect(html_data("theme")).to eq("dark")
      expect(html_data("cardColors")).to eq("colorblind")
      expect(page).to have_no_css("[role=alert]")
    end
  end

  it "sends one theme_changed per arrow step even when the request fails" do
    watch_prefs!("network")
    find('input[name="theme"]:checked', visible: :all).send_keys(:arrow_down)
    find('input[name="theme"]:checked', visible: :all).send_keys(:arrow_down)

    expect(tracks.map(&:first)).to eq(%w[theme_changed theme_changed])
    expect(tracks.size).to eq(2)
  end

  it "applies a pick with no connection and sends its event once" do
    watch_prefs!("network")
    choose "Light", allow_label_click: true
    wait_for_prefs_done(1)

    expect(theme_cookie[:value]).to eq("light")
    expect(tracks).to eq([["theme_changed", {"theme" => "light"}]])
  end
end
