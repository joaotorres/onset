# One logged-in player's result in one finished game (SPEC §4 Account tables, Accounts, Stats). It holds
# nothing about the other players, and it outlives the room.
class GameResult < ApplicationRecord
  belongs_to :user

  Summary = Data.define(:games, :sets_found, :win_rate, :fastest_claim_ms) do
    # "2.4 s" to one decimal, or "None yet" with finished games and no correct Set.
    def fastest_claim_seconds = fastest_claim_ms && format("%.1f", fastest_claim_ms / 1000.0)
  end

  # The four numbers of the stats page over a User's rows (SPEC, Accounts, Stats): win rate a whole percent.
  def self.summary(rows)
    games = rows.count
    Summary.new(
      games: games,
      sets_found: rows.sum(:sets_found),
      win_rate: games.zero? ? 0 : (100.0 * rows.where(won: true).count / games).round,
      fastest_claim_ms: rows.minimum(:fastest_claim_ms)
    )
  end

  # Written when the room ends, for every Player with a user_id, and at login for the claimed Player of a room
  # that has already ended. A room with no `started_at` (from before the column) writes nothing.
  def self.write_for(game, players = game.players.where.not(user_id: nil))
    return unless game.ended? && game.started_at

    # Skip a Player whose User is gone (a join or claim raced the deletion, SPEC Accounts): the room still ends.
    # Checked here, inside the caller's write transaction, which SQLite serializes against the deletion.
    players = players.to_a
    live = User.where(id: players.filter_map(&:user_id)).pluck(:id)
    players = players.select { |player| live.include?(player.user_id) }
    return if players.empty?

    everyone = game.standings # fresh from the database: the association may hold stale scores
    top = everyone.map(&:score).max
    sole_winner = game.winner
    finished_at = Time.current
    players.each do |player|
      times = correct_claim_ms(game, player)
      won = sole_winner&.id == player.id
      create!(
        user_id: player.user_id, mode: game.mode, hide_scores: game.hide_scores, deck_levels: game.deck_levels, win_by_two: game.win_by_two,
        player_count: everyone.size, bot_count: everyone.count(&:bot?),
        sets_found: times.size, won: won, tied: !won && sole_winner.nil? && player.score == top,
        fastest_claim_ms: times.min, finished_at: finished_at
      )
    end
  end

  # SET! to judged, in ms, of each correct claim of the game since it began (`started_at`).
  def self.correct_claim_ms(game, player)
    game.claims.correct.where(player_id: player.id).where(started_at: game.started_at..).pluck(:started_at, :resolved_at)
      .map { |started, resolved| ((resolved - started) * 1000).round }
  end
  private_class_method :correct_claim_ms
end
