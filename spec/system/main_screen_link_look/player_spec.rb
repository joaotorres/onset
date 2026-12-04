require "rails_helper"

# DESIGN v15, Back to the main screen link, on the player screen: dark blue-300 and light blue-700; the hover look
# (blue-200 and 2px dark, blue-800 and 2px light, from 1px) only from 1024px wide and only where the device hovers.
RSpec.describe "Player screen Back to the main screen link look", type: :system do
  include_context "game over standings"
  include_context "main screen link look"

  def open_at(width, height, scheme, hover = "hover")
    resize(width, height)
    emulate(scheme, hover)
    visit game_controller_path(game.code)
    expect(page).to have_css("#main_screen_link")
  end

  after { emulate("light", "hover") }

  it "is blue-300 in the dark theme and blue-700 in the light theme" do
    open_at(375, 667, "dark")
    expect(link_look[0]).to eq(color("blue-300"))
    emulate("light", "hover")
    expect(link_look[0]).to eq(color("blue-700"))
  end

  it "steps to blue-200 and a 2px underline on hover at 1024x640 in the dark theme, blue-800 in the light theme" do
    open_at(1024, 640, "dark")
    expect(link_look).to eq([color("blue-300"), "1px"])
    point_at_link
    expect(link_look).to eq([color("blue-200"), "2px"])
    emulate("light", "hover")
    expect(link_look).to eq([color("blue-800"), "2px"])
    point_away
    expect(link_look).to eq([color("blue-700"), "1px"])
  end

  # Chrome headless does not apply an emulated hover feature, so the rules are read from the stylesheet instead.
  it "puts every hover rule of the link inside @media (hover: hover) and the lg min-width" do
    open_at(1024, 640, "dark")
    %w[lg\\:hover\\:text-blue-200 lg\\:hover\\:decoration-2 lg\\:hover\\:text-blue-800].each do |part|
      media = hover_rule_media(part)
      expect(media).not_to be_empty, part
      media.each do |queries|
        expect(queries).to include("(hover: hover)"), part
        expect(queries.grep(/min-width: 64rem|min-width: 1024px/)).not_to be_empty, part
      end
    end
  end

  it "has no hover look under 1024px wide, even where the device hovers" do
    [[375, 667], [667, 375]].each do |w, h|
      open_at(w, h, "dark")
      before = link_look
      point_at_link
      expect(link_look).to eq(before), "at #{w}x#{h}"
    end
  end
end
