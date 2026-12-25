require "rails_helper"

# SPEC Options while waiting: the sheet through the picks and the room's updates, its focus, and how it closes.
RSpec.describe "The host's Game options sheet", type: :system do
  include_context "game options"

  it "stays open with its focus through each pick, on the options the room then has" do
    game = host_joins
    open_options
    expect(focused_id).to eq("game_options_standard")
    expect(page).to have_css("#game_options_button[aria-expanded=true]", visible: :all)
    page.execute_script("window.closes = 0; document.querySelector('#game_options_sheet').addEventListener('close', () => window.closes++)")

    {"quick" => :quick, "win_by_two" => true, "hide_scores" => true, "deck_levels" => true}.each_key do |name|
      expect_off(name)
      mark_status
      find(option(name)).click
      expect_on(name)
      expect_redrawn
      expect(focused_id).to eq("game_options_#{name}")
      expect(page).to have_css("#game_options_button[aria-expanded=true]", visible: :all)
    end
    expect(game.reload).to have_attributes(mode: "quick", win_by_two: true, hide_scores: true, deck_levels: true)

    find(option("standard")).click
    expect_on("standard")
    expect_off("quick")
    expect(page).to have_no_css(option("win_by_two"))
    find(option("quick")).click
    expect_on("quick")
    expect_off("win_by_two")
    find("label", text: "Hide scores until the end").click
    expect_off("hide_scores")
    expect(game.reload).to have_attributes(mode: "quick", win_by_two: false, hide_scores: false, deck_levels: true)
    expect(page.evaluate_script("window.closes")).to eq(0)
  end

  it "keeps a pick whose room update arrives before its answer" do
    host_joins
    open_options
    page.execute_script(<<~JS)
      const real = window.fetch
      window.fetch = async (...args) => {
        const response = await real(...args)
        await new Promise((resolve) => setTimeout(resolve, 300))
        return response
      }
      window.answers = 0
      document.addEventListener("turbo:submit-end", () => window.answers++)
    JS
    %w[hide_scores deck_levels].each.with_index(1) do |name, count|
      find(option(name)).click
      expect_on(name)
      expect(page.evaluate_script("window.answers")).to eq(count - 1)
      Timeout.timeout(5) { sleep 0.05 until page.evaluate_script("window.answers") == count }
      expect_on(name)
    end
  end

  it "stays open with its focus while another player joins and votes" do
    game = host_joins
    open_options
    focus(option("hide_scores"))
    mark_status
    bob = create_player(game, name: "Bob", last_seen_at: Time.current)
    expect_redrawn
    expect(page).to have_css("[data-roster] li", count: 2, visible: :all)
    mark_status
    game.vote_start!(bob)
    expect_redrawn
    expect(page).to have_css("#{sheet}[open]")
    expect(focused_id).to eq("game_options_hide_scores")
  end

  it "gives the focus back to its button after Done and after Escape, and a tap outside leaves it open" do
    game = host_joins
    open_options
    page.driver.browser.action.move_to_location(5, 5).click.perform
    expect(page).to have_css("#{sheet}[open]")
    click_button "Done"
    expect(page).to have_no_css("#{sheet}[open]")
    expect(page).to have_css("#game_options_button[aria-expanded=false]:focus")

    open_options
    # A redraw replaces the button while the sheet is open.
    redraw!(game)
    page.driver.browser.switch_to.active_element.send_keys(:escape)
    expect(page).to have_no_css("#{sheet}[open]")
    expect(page).to have_css("#game_options_button:focus")
  end

  it "goes with its button once play starts" do
    game = host_joins
    2.times { |i| create_player(game, name: "P#{i}", last_seen_at: Time.current) }
    open_options
    game.start!
    expect(page).to have_css("[data-board]")
    expect(page).to have_no_css("#game_options_button", visible: :all)
    expect(page).to have_no_css(sheet, visible: :all)
    find("#set_button").click
    expect(page).to have_css("#submit_button")
  end

  it "follows a change made in the host's other tab" do
    game = host_joins
    open_options
    game.change_options!(mode: "quick", win_by_two: "1")
    expect_on("quick")
    expect_on("win_by_two")
  end
end
