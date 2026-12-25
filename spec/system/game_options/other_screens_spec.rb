require "rails_helper"

# SPEC Options while waiting, What the others see: the option lines come and go on every waiting screen, with no reload.
RSpec.describe "A game option changed by the host, on the other screens", type: :system do
  include_context "game options"

  it "shows on another player's Waiting, the big screen and the TV screen" do
    game = host_joins
    on(:bob) do
      driven_by :selenium, using: :headless_chrome
      join_as("Bob", swatch: 1, code: game.code)
      expect(page).to have_no_css("#game_options_button")
      mark_window
    end
    on(:big) do
      visit game_path(game.code)
      expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
      mark_window
    end
    on(:tv) do
      visit tv_room_path(game.code)
      expect(page).to have_text(game.code)
      mark_window
    end

    open_options
    find(option("quick")).click
    expect_on("quick")
    %i[bob big tv].each { |screen| on(screen) { expect(page).to have_no_text("win needs a 2-point lead") } }

    find(option("win_by_two")).click
    expect_on("win_by_two")
    find(option("hide_scores")).click
    expect_on("hide_scores")
    %i[bob big tv].each do |screen|
      on(screen) do
        expect(page).to have_text("First to 5, and a win needs a 2-point lead", wait: 6)
        expect(page).to have_text(/scores are hidden until the game ends/i)
        expect_same_window
      end
    end

    find(option("standard")).click
    %i[bob big tv].each do |screen|
      on(screen) do
        expect(page).to have_no_text("win needs a 2-point lead", wait: 6)
        expect_same_window
      end
    end
  end
end
