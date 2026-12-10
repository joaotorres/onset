require "rails_helper"

# SPEC, AI opponent > Adding a bot from the landing; DESIGN v20, Components > A bot choice.
RSpec.describe "A bot from the landing", type: :system do
  it "starts a room with an Easy bot in it" do
    visit root_path
    within("fieldset", text: "A bot") do
      expect(page).to have_checked_field("No bot", visible: :all)
      choose "Easy", allow_label_click: true
    end
    click_button "Start a game"

    expect(page).to have_css("input#color_0[disabled][aria-label='Color 1, taken by Easy bot']", visible: :all)
    join_as("Alice")
    expect(page).to have_css("[data-bot-mark]")
    expect(page).to have_content("Easy bot")
  end
end
