require "rails_helper"

# SPEC Options while waiting, For the keyboard and a screen reader; §17, game_option_changed.
RSpec.describe "The Game options sheet by keyboard, and its events", type: :system do
  include_context "game options"

  def press(*keys) = page.driver.browser.switch_to.active_element.send_keys(*keys)

  # Waits for the pick's room update, and the frame after it: there Turbo puts the focus back where it was before
  # the update, so a Tab as fast as this driver's, within that one frame, would be undone.
  def pick_with(key)
    mark_status
    press(key)
    expect_redrawn
    page.evaluate_async_script("requestAnimationFrame(() => requestAnimationFrame(() => arguments[0]()))")
  end

  it "opens, changes every option and closes with the keyboard alone, one event a pick" do
    game = host_joins
    record_tracks
    focus("#game_options_button")
    press(:enter)
    expect(page).to have_css("#{sheet}[open]")
    expect(focused_id).to eq("game_options_standard")

    press(:tab)
    pick_with(:space)
    expect_on("quick")
    press(:tab)
    pick_with(:space)
    expect_on("win_by_two")
    press(:tab)
    pick_with(:enter)
    expect_on("hide_scores")
    press(:tab)
    pick_with(:space)
    expect_on("deck_levels")
    pick_with(:space)
    expect_off("deck_levels")
    focus(option("standard"))
    pick_with(:enter)
    expect_on("standard")
    expect(game.reload).to have_attributes(mode: "standard", win_by_two: false, hide_scores: true, deck_levels: false)

    # First to 5, Hide scores and Deck levels come first; the Win by 2 row is out of the order.
    4.times { press(:tab) }
    expect(focused_label).to eq("Done")
    press(:enter)
    expect(page).to have_no_css("#{sheet}[open]")
    expect(page).to have_css("#game_options_button:focus")

    expect(tracks).to eq([
      ["game_option_changed", {"option" => "mode", "to" => "quick"}],
      ["game_option_changed", {"option" => "win_by_two", "to" => "on"}],
      ["game_option_changed", {"option" => "hide_scores", "to" => "on"}],
      ["game_option_changed", {"option" => "deck_levels", "to" => "on"}],
      ["game_option_changed", {"option" => "deck_levels", "to" => "off"}],
      ["game_option_changed", {"option" => "mode", "to" => "standard"}]
    ])
  end

  it "names the group and says of each option whether it is on" do
    host_joins.change_options!(mode: "quick", hide_scores: "1")
    open_options
    expect_on("quick")
    names = page.evaluate_script(<<~JS)
      (() => {
        const group = document.querySelector("#game_options_sheet [role=group]")
        return [document.getElementById(group.getAttribute("aria-labelledby")).textContent.trim(),
          [...group.querySelectorAll("button")].map(b => [b.labels[0]?.textContent.trim() || b.textContent.trim(), b.ariaPressed || b.ariaChecked])]
      })()
    JS
    expect(names).to eq(["Game options", [["Standard", "false"], ["First to 5", "true"], ["Win by 2 points", "false"],
      ["Hide scores until the end", "true"], ["Show the deck as levels", "false"]]])
  end
end
