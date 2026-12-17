require "rails_helper"

# SPEC Forfeit; DESIGN v27: the control, its confirm sheet, the Forfeited state and game_forfeited.
RSpec.describe "Forfeit", type: :system do
  include_context "telemetry"

  def start_room(*others)
    room = host_joins(swatch: 0)
    others.each_with_index { |name, i| create_player(room, name: name, color: Player::PRESET_COLORS[i + 1], last_seen_at: Time.current) }
    room.start!
    visit game_controller_path(room.code)
    expect(page).to have_css("#forfeit_button")
    expect(page).to have_css("turbo-cable-stream-source[connected]", count: 2, visible: :all)
    room
  end

  def focused_id = page.evaluate_script("document.activeElement.id")

  before { record_events }

  it "opens the confirm with Keep playing focused, and Escape or Keep playing close it, focus back on the control" do
    start_room("Bob", "Carol")
    expect(page).to have_no_css("#forfeit_sheet[open]", visible: :all)
    find("#forfeit_button").click
    expect(page).to have_css("#forfeit_sheet[open]", text: "Forfeit this game?")
    expect(page).to have_content("You stop playing. Your score stays at 0.")
    expect(focused_id).to eq("forfeit_keep_button")

    page.send_keys(:escape)
    expect(page).to have_no_css("#forfeit_sheet[open]", visible: :all)
    expect(focused_id).to eq("forfeit_button")

    find("#forfeit_button").click
    click_button "Keep playing"
    expect(page).to have_no_css("#forfeit_sheet[open]", visible: :all)
    expect(focused_id).to eq("forfeit_button")
    expect(tracked_names).not_to include("game_forfeited")
  end

  it "forfeits from the confirm, tracks game_forfeited and shows the Forfeited state in place of SET!" do
    room = start_room("Bob", "Carol")
    find("#forfeit_button").click
    click_button "forfeit_confirm_button"

    expect(page).to have_css("[data-forfeited]", text: "You forfeited")
    expect(page).to have_content("Your score stays at 0")
    expect(page).to have_no_button("SET!")
    expect(page).to have_no_css("#forfeit_button")
    expect(page).to have_css("[data-announce='You forfeited']")
    expect(page).to have_no_css("[data-announce='']")
    expect(room.reload).to be_playing
    expect(tracked.find { |name, _| name == "game_forfeited" }.last).to eq(
      "mode" => "standard", "hide_scores" => false, "deck_levels" => false, "player_count" => 3, "ends_game" => false
    )
  end

  it "ends the game for the other player of a two-player room, and tells the forfeiter's screen the same" do
    room = start_room("Bob")
    find("#forfeit_button").click
    click_button "forfeit_confirm_button"

    expect(page).to have_css("#play_again_button")
    expect(room.reload).to be_ended
    expect(tracked.find { |name, _| name == "game_forfeited" }.last).to include("ends_game" => true, "player_count" => 2)
  end

  it "keeps the number out of the Forfeited state in a Hide scores room" do
    room = host_joins(swatch: 0)
    room.update!(hide_scores: true)
    create_player(room, name: "Bob", color: Player::PRESET_COLORS[1], last_seen_at: Time.current)
    create_player(room, name: "Carol", color: Player::PRESET_COLORS[2], last_seen_at: Time.current)
    room.start!
    visit game_controller_path(room.code)
    find("#forfeit_button").click
    expect(page).to have_content("Your score stays as it is.")
    click_button "forfeit_confirm_button"
    expect(page).to have_css("[data-forfeited] p:last-child", exact_text: "Your score stays as it is")
  end
end
