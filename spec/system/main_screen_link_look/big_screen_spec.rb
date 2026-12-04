require "rails_helper"

# DESIGN v15, Back to the main screen link, on the big screen's Ended state: dark blue-400 and light blue-700;
# the hover look (blue-300 and 3px dark, blue-800 and 3px light, from 2px) only where the device hovers.
RSpec.describe "Big screen Back to the main screen link look", type: :system do
  include_context "ended fit"
  include_context "main screen link look"

  def open_big_screen(scheme, hover = "hover")
    resize(1280, 800)
    emulate(scheme, hover)
    visit_big_screen
    expect(page).to have_css("#main_screen_link")
  end

  after { emulate("light", "hover") }

  it "is blue-400 in the dark theme and blue-700 in the light theme" do
    open_big_screen("dark")
    expect(link_look[0]).to eq(color("blue-400"))
    emulate("light", "hover")
    expect(link_look[0]).to eq(color("blue-700"))
  end

  it "steps to blue-300 and a 3px underline on hover in the dark theme, blue-800 in the light theme" do
    open_big_screen("dark")
    expect(link_look).to eq([color("blue-400"), "2px"])
    point_at_link
    expect(link_look).to eq([color("blue-300"), "3px"])
    emulate("light", "hover")
    expect(link_look).to eq([color("blue-800"), "3px"])
    point_away
    expect(link_look).to eq([color("blue-700"), "2px"])
  end

  # Chrome headless does not apply an emulated hover feature, so the rules are read from the stylesheet instead.
  it "puts every hover rule of the link inside @media (hover: hover)" do
    open_big_screen("dark")
    %w[hover\\:text-blue-300 hover\\:decoration-3 hover\\:text-blue-800].each do |part|
      media = hover_rule_media(part)
      expect(media).not_to be_empty, part
      media.each { |queries| expect(queries).to include("(hover: hover)"), part }
    end
  end
end
