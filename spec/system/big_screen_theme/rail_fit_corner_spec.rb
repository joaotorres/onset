require "rails_helper"

# SPEC §8 Big screen, The settings button and Scoreboard; DESIGN v25, Shared: Rules added in v25: the button at the
# top right on every wide window, the room tile beside it at 344px (playing, ended), the add-bot tile under it at
# 416px (waiting), 8 rows inside the window's bottom padding with no page scroll.
RSpec.describe "Big screen rail beside the top-right settings button", type: :system do
  include_context "rail fit"

  before { resize(1280, 800) }

  def sweep
    [[1280, 720], [1366, 768], [1280, 800], [1440, 900], [1280, 1024], [1920, 1080]].each do |width, height|
      emulate_viewport(width, height)
      expect_rail_clear
    rescue RSpec::Expectations::ExpectationNotMetError => e
      raise e.class, "at #{width}x#{height}: #{e.message}"
    end
  end

  it "puts the add-bot tile under the button while waiting, with 3 bots" do
    add_players(5)
    3.times { |i| create_player(game, name: "Medium bot #{i + 1}", bot_level: :medium, last_seen_at: Time.current) }
    visit_big_screen
    expect(page).to have_css("section[aria-label='Add a bot']")
    sweep
  end

  it "puts the room tile beside the button in play" do
    add_players(8)
    visit_big_screen
    start_with_claim_and_lock
    sweep
  end

  it "puts the room tile beside the button once ended, its host line on one line in light at 1280x720" do
    add_players(8)
    visit_big_screen
    light!
    game.update!(status: :ended)
    visit_big_screen
    expect(page).to have_button("Play again")
    sweep

    emulate_viewport(1280, 720)
    expect(style("[data-room-host]", "font-size")).to eq("18px")
    expect(style("[data-room-host]", "white-space")).to eq("nowrap")
    expect(style("[data-room-host]", "text-overflow")).to eq("ellipsis")
    expect(rect("[data-room-host]")["height"]).to be <= 28.5
  end
end
