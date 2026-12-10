# A started game with a pending claim, for the system specs that need one.
module ClaimState
  # Starts a room through the UI (committed, so the browser sees it), joins
  # Alice, starts the game, opens a pending claim for her and visits her
  # player screen. Returns the claim: .game and .player reach the rest. A
  # caller waits for what it needs after the call.
  def setup_claim_state
    game = host_joins(swatch: 0)
    game_code = game.code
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
