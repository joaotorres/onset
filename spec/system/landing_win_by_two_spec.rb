require "rails_helper"

# DESIGN v28, Landing: the Win by 2 row shows only while First to 5 is selected, by CSS alone.
RSpec.describe "Landing Win by 2 row", type: :system do
  include_context "resizable window"

  it "is hidden with Standard, shown with First to 5, and creates a Win by 2 room" do
    visit root_path
    expect(page).to have_no_field("win_by_two", visible: :all, disabled: false, wait: 0) { |f| f.visible? }
    expect(page).to have_no_content("Win by 2 points")
    find("label", text: "First to 5").click
    expect(page).to have_content("Win by 2 points")
    find("label", text: "Win by 2 points").click
    click_button "Start a game"
    expect(page).to have_content("Joining room")
    expect(Game.last).to have_attributes(quick?: true, win_by_two: true)
  end

  it "sits directly under the toggle and does not scroll the desktop landing at 1280x860" do
    resize(1280, 860)
    visit root_path
    find("label", text: "First to 5").click
    gap = page.evaluate_script(<<~JS)
      (() => {
        const row = document.querySelector("[data-win-by-two-row]").getBoundingClientRect()
        const toggle = document.querySelector("input[name=mode]").closest("fieldset").getBoundingClientRect()
        return Math.round(row.top - toggle.bottom)
      })()
    JS
    expect(gap).to eq(0)
    expect_no_page_scroll
  end
end
