class Claim < ApplicationRecord
  enum :result, {pending: 0, correct: 1, wrong: 2, expired: 3}, default: :pending

  belongs_to :game
  belongs_to :player

  validates :started_at, presence: true
  validate :card_ids_valid, if: -> { card_ids.present? }

  # SPEC §11: a pick that changes the stored picks shows to the room. Read from the database at
  # commit, not the in-memory game: the resolving update writes card_ids too, but by commit the
  # claim is no longer current, and the room update's broadcasts carry the result.
  after_update_commit :broadcast_picks, if: :saved_change_to_card_ids?

  # The time ran out (§2, §11): judge the picks the claim holds. The caller
  # (ExpireClaimJob) holds the game lock and has checked the claim is current.
  def expire!
    picks = card_ids || []

    if picks.size < 3
      resolve_expired!
    elsif Card.valid_set?(*picks.map { |id| Card.new(id) })
      resolve_correct!(picks)
    else
      resolve_wrong!(picks)
    end
  end

  # The room's running claim (§6 Key invariants). Read after the game lock's reload.
  def current?
    game.current_claim == self
  end

  # Replaces the picks of the room's current claim; an invalid selection is ignored.
  def pick!(ids)
    game.with_lock do
      return unless reload.current?
      return unless valid_selection?(ids)

      update!(card_ids: ids)
    end
  end

  # Submit (§11): judges the selection the request carries, not the stored
  # picks, at once. Ignored unless the claim is the room's current one and the
  # selection is exactly 3 distinct board cards.
  def submit!(ids)
    game.with_lock do
      return unless reload.current?
      return unless ids.is_a?(Array) && ids.size == 3 && valid_selection?(ids)

      if Card.valid_set?(*ids.map { |id| Card.new(id) })
        resolve_correct!(ids)
      else
        resolve_wrong!(ids)
      end
    end
  end

  # A player who lost a point by this claim waits out the short lockout; one at 0, the claim time.
  def lockout_seconds = penalized? ? Game::SHORT_LOCKOUT : Game::CLAIM_TIMEOUT

  private

  def broadcast_picks
    room = Game.find(game_id)
    room.broadcast_picks if room.current_claim&.id == id
  end

  def valid_selection?(ids)
    return false unless ids.is_a?(Array) && ids.size <= 3
    return false unless ids == ids.uniq
    return false unless ids.all? { |id| id.is_a?(Integer) && (0..80).cover?(id) }

    (ids - game.board).empty?
  end

  def resolve_correct!(submitted_ids)
    new_board = game.board - submitted_ids
    needed = [12 - new_board.size, 0].max
    drawn = game.deck.first(needed)
    new_board_final = new_board + drawn

    # The game ends in the update that deals the deck's last cards, whatever the board holds (§2 Game end).
    game_ended = game.deck.drop(needed).empty?

    update!(result: :correct, card_ids: submitted_ids, resolved_at: Time.current)
    player.increment!(:score)
    quick_ended = game.quick? && player.score >= Game::QUICK_WIN_SCORE
    game.update!(
      board: new_board_final,
      deck: game.deck.drop(needed),
      discard: game.discard + submitted_ids,
      claim_player_id: nil,
      claim_started_at: nil,
      flash_claim_id: id,
      last_dealt: drawn,
      status: (game_ended || quick_ended) ? :ended : :playing,
      **Game::CLEAR_REFUSAL
    )
    ClearClaimFlashJob.set(wait: Game::RESULT_TIME.seconds).perform_later(self)
    ClearLastDealtJob.set(wait: 3.seconds).perform_later(game, drawn) if drawn.any?
  end

  def resolve_expired!
    update!(result: :expired, resolved_at: Time.current, penalized: player.score.positive?)
    lock_out!
  end

  def resolve_wrong!(submitted_ids)
    update!(result: :wrong, card_ids: submitted_ids, resolved_at: Time.current, penalized: player.score.positive?)
    lock_out!
  end

  def lock_out!
    length = lockout_seconds
    player.update!(score: [player.score - 1, 0].max, locked_until: length.seconds.from_now)
    game.update!(claim_player_id: nil, claim_started_at: nil, flash_claim_id: id)
    ClearClaimFlashJob.set(wait: Game::RESULT_TIME.seconds).perform_later(self)
    UnlockBroadcastJob.set(wait: length.seconds).perform_later(player)
  end

  # At most 3 picks while pending or expired, exactly 3 once judged (§4).
  def card_ids_valid
    sizes = (correct? || wrong?) ? [3] : (0..3)
    unless card_ids.is_a?(Array) && sizes.include?(card_ids.size) &&
        card_ids == card_ids.uniq &&
        card_ids.all? { |id| id.is_a?(Integer) && (0..80).cover?(id) }
      errors.add(:card_ids, "must be distinct integers in 0..80: at most 3 while pending or expired, exactly 3 once judged")
    end
  end
end
