require "rails_helper"

# DESIGN v32, Back to the main screen link, on the big screen while the room waits and plays: the ended link's colors
# and underline in both themes, the hover look only where the device hovers.
RSpec.describe "Big screen way out look", type: :system do
  include_context "playing fit"
  include_context "main screen link look"

  let(:link_selector) { "#leave_room_link" }

  [[1280, 800], [375, 667]].each do |width, height|
    it "is blue-400, blue-700 in light, one step on and 3px underlined on hover at #{width}x#{height}" do
      start_with_cards(12)
      emulate_viewport(width, height)
      emulate_color_scheme("dark")
      visit_big_screen
      expect(link_look).to eq([color("blue-400"), "2px"])
      expect(style(link_selector, "font-weight")).to eq("600")
      expect(style(link_selector, "background-color")).to eq("rgba(0, 0, 0, 0)")
      point_at_link
      expect(link_look).to eq([color("blue-300"), "3px"])
      emulate_color_scheme("light")
      expect(link_look).to eq([color("blue-800"), "3px"])
      point_away
      expect(link_look).to eq([color("blue-700"), "2px"])
    end
  end

  # Chrome headless does not apply an emulated hover feature, so the rules are read from the stylesheet instead.
  it "puts every hover rule of the link inside @media (hover: hover)" do
    start_with_cards(12)
    visit_big_screen
    %w[hover:text-blue-300 hover:decoration-3 light:hover:text-blue-800].each do |part|
      media = hover_rule_media(part)
      expect(media).not_to be_empty, part
      media.each { |queries| expect(queries).to include("(hover: hover)"), part }
    end
  end
end
