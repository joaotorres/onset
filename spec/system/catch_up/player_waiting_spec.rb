require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up: the waiting room on the player screen after a dropped connection.
RSpec.describe "Catching up on the waiting room", type: :system do
  include_context "catch up"
  include_context "game options"

  it "shows SET! to a creator whose connection dropped as the last vote started the game" do
    room = host_joins("Alice")
    bob = create_player(room, name: "Bob", last_seen_at: Time.current)
    click_button "I'm ready"
    expect(page).to have_content("waiting for 1 more")

    while_dropped do
      room.reload.vote_start!(bob)
      expect(room).to be_playing
      expect(page).to have_content("waiting for 1 more")
    end

    expect(page).to have_css("#set_button:enabled")
    expect(page).to have_button("No Set")
    expect(page).to have_css("[data-card-id]", count: 12)
  end

  it "shows a join and a vote, and keeps the open Game options sheet with the room's options until play starts" do
    room = host_joins("Alice")
    bob = create_player(room, name: "Bob", last_seen_at: Time.current)
    expect(page).to have_css("[data-roster]", text: "Bob")
    open_options
    expect_off "hide_scores"

    while_dropped do
      room.reload.vote_start!(bob)
      room.change_options!(hide_scores: "1")
      create_player(room, name: "Cat", last_seen_at: Time.current)
    end
    expect(page).to have_css("[data-roster]", text: "Cat")
    expect(page).to have_css("[data-roster] [aria-label=ready]")
    expect(page).to have_css("#{sheet}[open]")
    expect_on "hide_scores"

    while_dropped { room.reload.start! }
    expect(page).to have_css("#set_button")
    expect(page).to have_no_css(sheet, visible: :all)
  end

  # The announcer and the game events see the catch-up as the broadcast it stands in for.
  it "reads the start once and sends game_started once" do
    on_new_pages("window.tracked = []; window.posthog = { capture: (name) => window.tracked.push(name) }")
    room = host_joins("Alice")
    create_player(room, name: "Bob", last_seen_at: Time.current)
    expect(page).to have_css("[data-roster]", text: "Bob")
    page.execute_script(<<~JS)
      window.read = []
      new MutationObserver(() => window.read.push(document.querySelector("main > [role=status]").textContent))
        .observe(document.querySelector("main > [role=status]"), { childList: true, characterData: true, subtree: true })
    JS

    while_dropped { room.reload.start! }
    expect(page).to have_css("#set_button")
    while_dropped {}
    expect_answers 3

    expect(page.evaluate_script("window.read")).to eq(["The game has started"])
    expect(page.evaluate_script("window.tracked.filter(name => name === 'game_started').length")).to eq(1)
  end
end
