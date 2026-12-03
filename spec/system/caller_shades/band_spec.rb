require "rails_helper"

# SPEC §8 Big screen, Announcement band; DESIGN v12, Shared: Tokens, Caller shades and the
# tinted panels' "Band, Claiming": the Claiming band in the caller's shades, each preset, both themes.
RSpec.describe "Claiming band in the caller's color", type: :system do
  include_context "caller shades"

  before do
    resize(1920, 1080)
    claim_on_big_screen
  end

  it "takes the dark shades of each of the 8 presets, with their contrast" do
    dark!
    visit_big_screen
    expect(page).to have_css(band)
    Player::PRESET_COLORS.zip(dark_strongs).each do |hex, strong|
      caller_everywhere!(hex)
      expect_band_shades(hex, :dark, strong: strong, ring: hex)
    end
  end

  it "takes the light shades of each of the 8 presets, with their contrast" do
    visit_big_screen
    expect(page).to have_css(band)
    Player::PRESET_COLORS.zip(light_strongs, light_rings).each do |hex, strong, ring|
      caller_everywhere!(hex)
      expect_band_shades(hex, :light, strong: strong, ring: ring)
    end
  end

  it "gives a bot caller's mark the name's shade" do
    dark!
    bot = create_player(game, name: "Bot", bot_level: "hard", last_seen_at: Time.current)
    game.release_claim!
    game.try_claim!(bot)
    visit_big_screen
    expect(page).to have_css("#{band} [data-bot-mark]")
    expect_near(rgb_of("#{band} [data-bot-mark]", "color"), shade(bot.color, :strong, :dark))
  end
end
