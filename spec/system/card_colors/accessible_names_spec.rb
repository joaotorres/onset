require "rails_helper"

# SPEC §10 Component, Text alternative (ticket 229): a card button is named by
# its card, the color word following the card colors setting with no reload.
RSpec.describe "Card names on the player screen", type: :system do
  include_context "player screen"
  include_context "card colors"
  include_context "player screen with 3 players and 12 cards", 375, 667

  before { game.update!(board: [0, 9, 18, 1, 10, 19, 2, 11, 20, 3, 12, 21]) }

  def name_of(id) = find("#board_card_#{id}").native.accessible_name

  it "names the idle board's buttons by their cards, in the palette picked" do
    visit game_controller_path(game.code)
    expect(name_of(0)).to eq("one red solid oval")
    expect(name_of(9)).to eq("one green solid oval")
    expect(name_of(19)).to eq("one purple striped oval")

    open_settings
    choose "Color-blind", allow_label_click: true
    expect(page).to have_css("html[data-card-colors='colorblind']")
    expect(name_of(0)).to eq("one blue solid oval")
    expect(name_of(9)).to eq("one orange solid oval")
    expect(name_of(19)).to eq("one magenta striped oval")
  end

  it "names the claiming board's buttons and hides the tray, which still fills" do
    game.try_claim!(me)
    visit game_controller_path(game.code)
    expect(name_of(3)).to eq("one red solid squiggle")
    expect(find("[data-tray]", visible: :all)["aria-hidden"]).to eq("true")
    [0, 9, 18].each { |id| find("#board_card_#{id}").click }
    expect(page).to have_css("[data-tray] [data-slot-card-id] svg", count: 3)
  end
end
