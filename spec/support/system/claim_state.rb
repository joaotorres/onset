# A started game with a pending claim, for the system specs that need one.
module ClaimState
  # Starts a room through the UI (committed, so the browser sees it), joins
  # Alice, starts the game, opens a pending claim for her and visits her
  # player screen. Returns the claim: .game and .player reach the rest. A
  # caller waits for what it needs after the call.
  def setup_claim_state
    visit root_path
    click_button "Start a game"
    expect(page).to have_current_path(%r{\A/games/\w+/players/join\z})
    game_code = current_path.split("/")[2]

    fill_in "player[name]", with: "Alice"
    all("label.cursor-pointer").first.click
    click_button "Join"
    expect(page).to have_current_path(game_controller_path(game_code))

    game = Game.find_by!(code: game_code)
    game.start!

    player = game.players.find_by!(name: "Alice")
    claim = game.claims.create!(player: player, result: :pending, started_at: Time.current)
    game.update!(claim_player_id: player.id, claim_started_at: Time.current)

    visit game_controller_path(game_code)
    claim
  end

  # A real click on the card with this id.
  def tap(id) = find("[data-card-id='#{id}']").click
end

RSpec.configure { |config| config.include ClaimState, type: :system }
