require "rails_helper"

# SPEC §8 Settings menu, "The year": a pick sends one background request after
# the page already shows it, so the server renews the cookie's year wherever the
# pick was made.
RSpec.describe "A pick's request to the server", type: :system do
  include_context "settings menu"
  include_context "display preference requests"

  def expect_year_ahead(cookie)
    expect(cookie[:expires].to_time).to be_within(1.day).of(1.year.from_now)
  end

  context "on a player screen" do
    include_context "player screen"
    include_context "player screen with 3 players and 12 cards", 375, 667

    it "sends exactly one request carrying both picks after the page shows Dark" do
      emulate_color_scheme("light")
      visit game_controller_path(game.code)
      watch_prefs!("hold")
      open_settings
      choose "Dark", allow_label_click: true

      expect(page_background).to eq(color("gray-950"))
      expect(pref_bodies).to eq([{"theme" => "dark", "card_colors" => "classic"}])
      release_prefs!
      wait_for_prefs_done(1)
      expect(pref_bodies.size).to eq(1)
      expect(theme_cookie[:value]).to eq("dark")
      expect_year_ahead(theme_cookie)
    end
  end

  context "on the big screen" do
    include_context "big screen theme"

    it "sends exactly one request after Color-blind is picked" do
      add_players(2)
      game.start!
      visit_big_screen
      watch_prefs!
      open_settings
      choose "Color-blind", allow_label_click: true

      wait_for_prefs_done(1)
      expect(pref_bodies).to eq([{"theme" => "device", "card_colors" => "colorblind"}])
      expect(card_colors_cookie[:value]).to eq("colorblind")
      expect_year_ahead(card_colors_cookie)
    end
  end
end
