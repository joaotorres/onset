require "rails_helper"

# SPEC §10 Themes; DESIGN v12, Shared: Tokens, Caller shades and Open questions: the same markup
# takes both themes' shades, a hex that is not a preset gets the formula unclamped, and the
# claiming rows and the claimer's own bar stay yellow.
RSpec.describe "Caller shades across themes", type: :system do
  include_context "caller shades"

  it "switches the band's shades with the theme on the open page" do
    resize(1920, 1080)
    claim_on_big_screen
    dark!
    visit_big_screen
    expect(page).to have_css(band)
    hex = presets[0]
    expect_band_shades(hex, :dark, strong: dark_strongs[0], ring: hex)
    switch_theme!("light")
    expect_band_shades(hex, :light, strong: light_strongs[0], ring: light_rings[0])
    switch_theme!("dark")
    expect_band_shades(hex, :dark, strong: dark_strongs[0], ring: hex)
  end

  it "switches the panel's and the SET! ring's shades with the theme on the open page" do
    resize(375, 667)
    dark!
    watch_claim_as_alice
    expect(page).to have_css(panel)
    hex = presets[1]
    expect_panel_shades(hex, :dark, strong: dark_strongs[1], ring: hex)
    switch_theme!("light")
    expect_panel_shades(hex, :light, strong: light_strongs[1], ring: light_rings[1])
  end

  it "applies the formula to a hex that is not a preset, unclamped" do
    resize(1920, 1080)
    claim_on_big_screen.player.update_column(:color, "#3366AA")
    dark!
    visit_big_screen
    expect(page).to have_css(band)
    expect(style(band, "--caller").strip).to eq("#3366AA")
    %w[#3366AA #FAFAFA #101010].each do |hex|
      caller_everywhere!(hex)
      expect_near(edge_rgb(band), shade(hex, :ring, :dark))
      expect_near(rgb_of("#{band} p.font-display > span", "color"), shade(hex, :strong, :dark))
      switch_theme!("light")
      expect_near(edge_rgb(band), shade(hex, :ring, :light))
      expect_near(rgb_of("#{band} p.font-display > span", "color"), shade(hex, :strong, :light))
      switch_theme!("dark")
    end
  end

  it "keeps the claiming rows of both scoreboards yellow-400 in both themes" do
    resize(1920, 1080)
    claim_on_big_screen
    dark!
    visit_big_screen
    row = "#scoreboard li.bg-yellow-400"
    expect(page).to have_css(row)
    expect_rgb(rgb_of(row, "background-color"), page_rgb("yellow-400"))
    switch_theme!("light")
    expect_rgb(rgb_of(row, "background-color"), page_rgb("yellow-400"))

    resize(375, 667)
    switch_theme!("dark")
    watch_claim_as_alice
    entry = "[data-scoreboard] li.bg-yellow-400"
    expect(page).to have_css(entry)
    expect_rgb(rgb_of(entry, "background-color"), page_rgb("yellow-400"))
    switch_theme!("light")
    expect_rgb(rgb_of(entry, "background-color"), page_rgb("yellow-400"))
  end
end
