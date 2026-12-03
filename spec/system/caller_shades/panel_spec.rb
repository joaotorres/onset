require "rails_helper"

# SPEC §8 Player screen, state 4 (Someone else claiming); DESIGN v12, Shared: Tokens, Caller
# shades, Components > players/controller/_status_panel and _button_ring: the status panel and
# the SET! ring in the caller's shades, each preset, both themes.
RSpec.describe "Someone else claiming in the caller's color", type: :system do
  include_context "caller shades"

  before { resize(375, 667) }

  it "takes the dark shades of each of the 8 presets, with their contrast, the dot staying the caller's hex" do
    dark!
    watch_claim_as_alice
    expect(page).to have_css(panel)
    expect_near(rgb_of("#{panel} span[style]", "background-color"), presets[1], by: 1)
    Player::PRESET_COLORS.zip(dark_strongs).each do |hex, strong|
      caller_everywhere!(hex)
      expect_panel_shades(hex, :dark, strong: strong, ring: hex)
    end
  end

  it "takes the light shades of each of the 8 presets, with their contrast, the dot staying the caller's hex" do
    watch_claim_as_alice
    expect(page).to have_css(panel)
    expect_near(rgb_of("#{panel} span[style]", "background-color"), presets[1], by: 1)
    Player::PRESET_COLORS.zip(light_strongs, light_rings).each do |hex, strong, ring|
      caller_everywhere!(hex)
      expect_panel_shades(hex, :light, strong: strong, ring: ring)
    end
  end

  it "keeps the disabled SET!'s seconds and label neutral" do
    dark!
    watch_claim_as_alice
    expect(page).to have_css(set_slot)
    expect_rgb(rgb_of("#set_button [data-countdown-target=display]", "color"), page_rgb("gray-200"))
    expect_rgb(rgb_of("#set_button span:last-child", "color"), page_rgb("gray-400"))
    switch_theme!("light")
    expect_rgb(rgb_of("#set_button [data-countdown-target=display]", "color"), page_rgb("gray-800"))
    expect_rgb(rgb_of("#set_button span:last-child", "color"), page_rgb("gray-600"))
  end
end
