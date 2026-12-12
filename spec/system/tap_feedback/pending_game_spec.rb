require "rails_helper"

# SPEC §8 Tap feedback (Pending, Not pending, Nothing shows its result early); DESIGN v25, Components > Pending look.
RSpec.describe "The pending look on the game screens", type: :system do
  include_context "pending look"

  before { resize(1280, 800) }

  def waiting_with_bot
    game = host_joins
    create_player(game, name: "Ben", last_seen_at: Time.current)
    expect(page).to have_css("[data-roster] li", text: "Ben")
    game
  end

  it "shows I'm ready pending after 100 ms, until the 204, with no label changed at the tap" do
    waiting_with_bot
    look = probe("#ready_button")
    expect(look["at50"]["pending"]).to be(false)
    expect(look["at50"]["text"]).to eq("I'm ready")
    expect(look["at50"]["spinner"]).to eq("none")
    expect_pending(look["at150"], look["rest"])
    expect(look["at150"]["background"]).to eq(color("green-800")) # the pressed fill held
    expect(look["after"]["pending"]).to be(false)
    expect(page).to have_content("Ready ✓")
  end

  it "shows Add Easy bot pending, the spinner the label's size and color, and no bot before the broadcast" do
    game = waiting_with_bot
    look = probe("#add_bot_easy")
    pending = look["at150"]
    expect_pending(pending, look["rest"])
    expect(pending["spinnerSize"]).to eq([pending["fontSize"], pending["fontSize"]])
    expect(pending["spinnerColor"]).to eq(pending["color"])
    expect(pending["animation"]).to eq("pending-spin")
    expect(pending["mask"]).to include("conic-gradient") # the three-quarter arc, none if the browser refused the mask
    expect(look["after"]["pending"]).to be(false)
    expect(game.players.where.not(bot_level: nil).count).to eq(1)
    expect(page).to have_css("[data-roster] li", text: "Easy bot")
  end

  it "gives a failed request's control back at rest and clickable" do
    waiting_with_bot
    look = probe("#ready_button", outcome: :reject)
    expect_pending(look["at150"], look["rest"])
    expect_rest(look["after"])
    expect(look["after"]["connected"]).to be(true)
    expect(find("#ready_button")["aria-disabled"]).to be_nil

    look = probe("#ready_button", outcome: :too_many)
    expect_pending(look["at150"], look["rest"])
    expect_rest(look["after"])
    expect(page).to have_no_content("Ready ✓")
    click_button "I'm ready"
    expect(page).to have_content("Ready ✓")
  end

  it "never shows the spinner for an answer within 100 ms" do
    waiting_with_bot
    look = probe("#add_bot_medium", delay: 20, outcome: :no_content)
    expect(look["at50"]["pending"]).to be(false)
    expect(look["at150"]["pending"]).to be(false)
    expect(look["restFrames"]).to eq(0)
    expect(look["after"]["pending"]).to be(false)
  end

  it "shows the level and remove controls pending with the spinner in the icon's place" do
    game = waiting_with_bot
    bot = game.add_bot!("easy")
    expect(page).to have_css("#remove_bot_#{bot.id}")

    look = probe("#bot-level-#{bot.id}")
    expect_pending(look["at150"], look["rest"])
    expect(page).to have_css("#bot-level-#{bot.id}[aria-label$=' to Hard']")

    look = probe("#remove_bot_#{bot.id}")
    expect_pending(look["at150"], look["rest"])
    expect(page).to have_no_css("#remove_bot_#{bot.id}")
  end

  it "keeps Submit, Copy link, Show QR, Done, the settings menu and the idle board's cards free of the spinner" do
    game = waiting_with_bot
    expect(page).to have_no_css("[data-turbo-submits-with]")
    look = probe("#invite_link_button", delay: 300)
    expect(look["at150"]["pending"]).to be(false)
    expect(look["at150"]["spinner"]).to eq("none")

    game.start!
    game.update!(board: (0...12).to_a, deck: (12..80).to_a)
    visit game_controller_path(game.code)
    expect(page).to have_no_css("[data-turbo-submits-with]")
    card = first("[data-card-id]")
    look = probe("##{card[:id]}")
    expect(look["at150"]["animation"]).to eq("card-ring-pulse") # the card ring's pending look, not the spinner
    expect(look["at150"]["mask"]).to eq("none")
    expect(look["at150"]["fill"]).not_to eq("rgba(0, 0, 0, 0)")
    expect(look["at150"]["children"]).to all(eq(["1", "visible"]))

    expect(page).to have_css("#submit_button")
    all("[data-card-id][aria-pressed=false]", minimum: 2).first(2).each(&:click)
    look = probe("#submit_button[data-state=enabled]")
    expect(look["at150"]["pending"]).to be(false)
    expect(look["at150"]["spinner"]).to eq("none")
  end
end
