require "rails_helper"

# DESIGN v31, Components > Pending look: the Game options sheet's choices, the one exception among choices.
RSpec.describe "The Game options sheet's pending look", type: :system do
  include_context "game options"
  include_context "pending look"

  after { allow_motion! }

  # The look a control's fill takes, read while its request is held.
  def background(name) = style(option(name), "background-color")

  it "holds a segment's pressed fill under a 16px spinner, the other segment as it was, until the room has the pick" do
    host_joins
    open_options
    selected = background("standard")
    result = probe(option("quick"))
    expect_pending(result["at150"], result["rest"])
    expect(result["at150"]["background"]).to eq(color("gray-200"))
    expect(result["at150"]["spinnerSize"]).to eq(["16px", "16px"])
    expect(result["at50"]["pending"]).to be(false)
    expect(selected).to eq(color("gray-800"))
    expect_on("quick")
    expect_off("standard")
  end

  it "shows nothing of a pick's result while its request is out, and gives it back when it is refused or fails" do
    game = host_joins
    game.change_options!(mode: "quick", win_by_two: "1")
    expect(page).to have_css("[data-option-line]")
    open_options
    %i[too_many reject].each do |outcome|
      result = probe(option("standard"), delay: 300, outcome: outcome)
      expect(result["at150"]["pending"]).to be(true)
      expect_rest(result["after"])
      expect_on("quick")
      expect_on("win_by_two")
    end
    expect(probe(option("hide_scores"), delay: 300, outcome: :too_many)["at150"]["pending"]).to be(true)
    expect_off("hide_scores")
    expect(page).to have_css("#{sheet}[open]")
    expect(game.reload).to have_attributes(mode: "quick", win_by_two: true, hide_scores: false)
  end

  it "dresses the box alone, from checked and unchecked alike, its label staying, still under reduced motion" do
    # The theme from its cookie: emulating reduced motion takes the emulated color scheme away.
    visit root_path
    light!
    host_joins.change_options!(hide_scores: "1")
    expect(page).to have_css("[data-option-line]")
    open_options
    reduce_motion!
    looks = %w[hide_scores deck_levels].map { |name| probe(option(name), delay: 300, outcome: :too_many)["at150"] }
    looks.each do |look|
      expect(look).to include("pending" => true, "size" => [24, 24], "background" => color("gray-200"),
        "spinnerSize" => ["16px", "16px"], "animation" => "none", "color" => color("gray-900"))
      expect(look["image"]).to include("radial-gradient")
    end
    expect(style("label[for=game_options_hide_scores]", "-webkit-text-fill-color")).to eq(color("gray-900"))
  end

  # Each option's request is its own: Turbo drops a navigation's earlier form when another is sent.
  it "applies a pick still out when the sheet closes, another option is picked and the host votes" do
    game = host_joins
    create_player(game, name: "Bob", last_seen_at: Time.current)
    expect(page).to have_css("#ready_button")
    open_options
    page.execute_script(<<~JS)
      const real = window.fetch
      window.fetch = (...args) => {
        const signal = args[1]?.signal
        return new Promise((resolve, reject) => {
          signal?.addEventListener("abort", () => reject(new DOMException("aborted", "AbortError")))
          setTimeout(() => { if (!signal?.aborted) real(...args).then(resolve, reject) }, 500)
        })
      }
    JS
    find(option("hide_scores")).click
    find(option("deck_levels")).click
    click_button "Done"
    find("#ready_button").click
    expect(page).to have_css("[data-option-line]", count: 2)
    expect(page).to have_text("Ready ✓")
    expect(game.reload).to have_attributes(hide_scores: true, deck_levels: true)
  end
end
