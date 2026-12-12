# Shared by spec/system/player_screen_theme/: the settings button and the
# light theme on the player screen (SPEC §8 Settings menu, §10 Themes).
RSpec.shared_context "player screen theme" do
  include_context "player screen"
  include_context "settings menu"

  # The open menu's distance from the viewport's right and top edges, in the named state.
  def expect_menu_offsets(state, right:, top:)
    open_settings
    menu = rect("#settings_menu")
    expect(page.evaluate_script("window.innerWidth") - menu["right"]).to be_within(1).of(right), state
    expect(menu["top"]).to be_within(1).of(top), state
  end

  # The card size is the one the screen had before the settings button: taking
  # the button out of the page changes nothing.
  def expect_card_size_unchanged(state)
    with_button = card_size
    page.execute_script("document.querySelector('[data-controller=settings]').remove()")
    expect(card_size).to eq(with_button), state
  end

  # One state after another in one example: back to idle first.
  def play_state!(name)
    game.reload.update!(claim_player_id: nil, claim_started_at: nil, no_set_caller_id: nil, no_set_started_at: nil,
      no_set_refuser_id: nil, no_set_refused_at: nil, no_set_voters: [], flash_claim_id: nil, last_dealt: [])
    me.update!(locked_until: nil)
    play_state(name)
  end

  # States played through on each layout.
  def play_states = ["idle", "claiming (mine)", "someone else claiming", "No Set blocked", "found-set banner"]

  # Waiting and game over with the same 8 players.
  def waiting! = game.update!(status: :waiting, board: [], deck: [])

  def game_over!
    game.players.order(:id).zip([6, 7, 4, 3, 2, 3, 1, 0]).each { |p, s| p.update!(score: s) }
    game.update!(status: :ended, board: [], deck: [], discard: [])
  end
end

# Shared by the disabled_pills_*_spec.rb files in spec/system/player_screen_theme/.
RSpec.shared_context "disabled pills" do
  include_context "player screen theme"
  include_context "player screen with 8 players and 18 cards", 375, 667

  let(:panel) { "[data-status-slot] [role=status]" }
  let(:pill) { "[data-pill-slot] button[disabled]" }
end
