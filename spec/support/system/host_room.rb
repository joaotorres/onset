# The two ways a host opens a room in a system spec, each with one home here.
module HostRoom
  # The host joins from their own browser: starts a game, joins as `name`
  # (clicking the swatch at index `swatch` when given) and waits for the
  # waiting player screen. Returns the Game the URL names.
  def host_joins(name = "Alice", swatch: nil)
    visit root_path
    click_button "Start a game"
    fill_in "player[name]", with: name
    all("label.cursor-pointer")[swatch].click if swatch
    click_button "Join"
    expect(page).to have_content("You're in")
    expect(page).to have_css("turbo-cable-stream-source[connected]", count: 2, visible: :all)
    Game.find_by!(code: current_path.split("/")[2])
  end

  # The host opens the room as the big screen. Returns the Game the page shows.
  def host_big_screen
    visit root_path
    click_button "Start a game"
    click_link "Use this screen as the big screen instead"
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    Game.find_by!(code: find("[data-room-code]").text)
  end
end

RSpec.configure { |config| config.include HostRoom, type: :system }
