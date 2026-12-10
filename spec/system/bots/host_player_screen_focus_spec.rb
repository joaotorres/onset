require "rails_helper"

# SPEC.md, AI opponent > Adding a bot (three presses of Enter, the focused button keeping the focus), on the
# host's own waiting player screen; the big screen's is in keyboard_focus/big_screen_spec.rb.
RSpec.describe "Keyboard focus on the host's add-bot row", type: :system do
  include_context "keyboard focus"
  include_context "settings menu"

  it "keeps the focus on Add Easy bot through three presses of Enter" do
    game = host_joins
    focus("[role=group][aria-label='Add a bot'] button[aria-label='Add Easy bot']")

    ["Easy bot", "Easy bot 2", "Easy bot 3"].each do |name|
      page.driver.browser.switch_to.active_element.send_keys(:enter)
      expect(page).to have_css("[data-roster] li", text: name)
      expect(focused_label).to eq("Add Easy bot")
    end
    expect(game.players.where(name: ["Easy bot", "Easy bot 2", "Easy bot 3"]).count).to eq(3)
  end
end
