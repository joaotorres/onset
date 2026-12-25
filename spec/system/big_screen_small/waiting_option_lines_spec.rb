require "rails_helper"

# SPEC §8 Big screen, Fit and Small windows: all three option lines and the address players really open, with 8 players
# of 20-character names and 3 bots: no page scroll, the hero, the pills and the start row inside the board.
RSpec.describe "Big screen on small windows, waiting with three option lines", type: :system do
  include_context "small waiting"

  before do
    wait_long_names
    game.update!(mode: :quick, win_by_two: true)
  end

  it "fits at every small window with no hero text under 12px" do
    visit_big_screen
    expect(page).to have_css("[data-hero-option]", count: 3)
    show_real_address
    misfits = (SMALL_PORTRAIT + SMALL_LANDSCAPE).filter_map do |width, height|
      at(width, height)
      # The address may break at its slash and "2-point" at its hyphen on the narrowest windows: waiting_spec.rb holds
      # the words whole for the shorter lines.
      found = small_misfits + waiting_small_misfits.reject { |misfit| misfit.end_with?("broken across lines") }
      smallest = page.evaluate_script('Math.min(...[...document.querySelectorAll("[data-hero-text] > p")].map(p => parseFloat(getComputedStyle(p).fontSize)))')
      found << "hero text #{smallest}px" if smallest < 12
      "#{width}x#{height}: #{found.join("; ")}" if found.any?
    end
    expect(misfits).to eq([])
  end
end
