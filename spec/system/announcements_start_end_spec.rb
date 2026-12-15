require "rails_helper"

# SPEC Shared: 8. Views & UX, Announcements (ticket 238): the live region reads the waiting room's size and
# voted line on the player screen, "The game has started" on both screens as play begins, and game over.
RSpec.describe "Start and end announcements", type: :system do
  before do
    driven_by :selenium, using: :headless_chrome
  end

  let(:region) { "main > [role=status]" }
  let!(:room) { host_joins("Alice") }
  let!(:bob) { create_player(room, name: "Bob", last_seen_at: Time.current) }

  def region_text = page.evaluate_script("document.querySelector('#{region}').textContent")

  def watch_region
    page.execute_script(<<~JS)
      window.__writes = 0
      new MutationObserver(() => window.__writes++)
        .observe(document.querySelector("#{region}"), {childList: true, characterData: true, subtree: true})
    JS
  end

  def writes = page.evaluate_script("window.__writes")

  def expect_region(text)
    expect(page).to have_css(region, exact_text: text, visible: :all)
  end

  def connected
    expect(page).to have_css("turbo-cable-stream-source[connected]", minimum: 1, visible: :all)
  end

  def open_big_screen
    on("big") do
      visit game_path(room.code)
      connected
    end
  end

  def player_joins(name)
    room.reload # the join's broadcast draws from this object, which the votes made elsewhere left stale
    create_player(room, name: name, last_seen_at: Time.current)
  end

  it "reads the waiting room, the start, the end and the restart, and opens on each state empty" do
    # Bob joined after the page opened, so his join is read.
    expect_region("2 players in the room")
    open_big_screen
    on("big") { expect(region_text).to eq("") }

    cat = player_joins("Cat")
    expect_region("3 players in the room")

    # Another player's vote before the player's own is not read.
    watch_region
    room.vote_start!(bob)
    expect(page).to have_css("[data-roster] [aria-label=ready]")
    expect(writes).to eq(0)
    expect(region_text).to eq("3 players in the room")

    click_button "I'm ready"
    expect_region("Ready, waiting for 1 more")

    dan = player_joins("Dan")
    expect_region("Ready, waiting for 2 more")

    room.vote_start!(cat)
    expect_region("Ready, waiting for 1 more")
    on("big") { expect(region_text).to eq("") }

    room.vote_start!(dan)
    expect_region("The game has started")
    on("big") { expect_region("The game has started") }

    # A page opened mid-play has its region empty.
    visit game_controller_path(room.code)
    connected
    expect(region_text).to eq("")
    open_big_screen
    on("big") { expect(region_text).to eq("") }

    # The end.
    room.players.find_by!(name: "Alice").update!(score: 9)
    room.update!(status: :ended)
    expect_region("Game over. You win with 9")
    on("big") { expect_region("Game over. Alice wins") }

    # A page opened on game over has its region empty.
    open_big_screen
    on("big") do
      expect(page).to have_css("#announcement[data-announce-status=ended]", visible: :all)
      expect(region_text).to eq("")
    end

    # Play again votes leave the sentence; the restart reads the start again.
    # Another player's vote before the player's own is not read; the player's own is, and each further one.
    watch_region
    room.vote_play_again!(bob)
    expect(page).to have_css("#controller_status[data-version]", visible: :all)
    sleep 0.5 # the vote's redraw is on its way; a write would show by then
    expect(writes).to eq(0)
    expect(region_text).to eq("Game over. You win with 9")

    click_button "Play again"
    expect(page).to have_css("p", text: "Ready ✓ · waiting for 2 more")
    expect_region("Ready, waiting for 2 more")

    room.vote_play_again!(cat)
    expect_region("Ready, waiting for 1 more")

    room.vote_play_again!(dan)
    expect_region("The game has started")
    on("big") { expect_region("The game has started") }
  end
end
