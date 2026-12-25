class Game < ApplicationRecord
  CODE_ALPHABET = (("A".."Z").to_a - %w[I O]) + %w[2 3 4 5 6 7 8 9]
  CODE_FORMAT = /\A[A-HJ-NP-Z2-9]{6}\z/
  CLAIM_TIMEOUT = 15
  SHORT_LOCKOUT = 3
  NO_SET_TIMEOUT = 15
  # How long the found Set shows: its green border, the frozen board, the Correct and Set found
  # panels, then the deal at its end (SPEC §6, Server-side timers).
  FOUND_SET_TIME = 3
  # How long a wrong claim's or a time's up's red border and band panel show.
  RESULT_TIME = 5

  enum :status, {waiting: 0, playing: 1, ended: 2}, default: :waiting
  enum :mode, {standard: 0, quick: 1}, default: :standard

  # SPEC, Options while waiting: what the host can change until play starts, the mode and three switches.
  OPTION_SWITCHES = %w[win_by_two hide_scores deck_levels].freeze
  OPTIONS = ["mode", *OPTION_SWITCHES].freeze

  QUICK_WIN_SCORE = 5
  # SPEC, Win by 2: the lead over every other player a Win by 2 room's winner needs.
  WIN_BY_MARGIN = 2

  # SPEC, Deck levels: equal thirds of the 69 cards left after the first deal. The only place the cut-offs live.
  DECK_BEGINNING_MIN = 47
  DECK_MIDDLE_MIN = 24

  # The board changed (a Set removed or cards dealt): this board's No Set refusal is free again (§2).
  CLEAR_REFUSAL = {no_set_refuser_id: nil, no_set_refused_at: nil}.freeze

  # Claims first: they reference players, so destroying players first trips the foreign key.
  has_many :claims, dependent: :destroy
  has_many :players, dependent: :destroy
  belongs_to :host_player, class_name: "Player", optional: true
  belongs_to :claiming_player, class_name: "Player", foreign_key: :claim_player_id, optional: true
  belongs_to :no_set_caller, class_name: "Player", foreign_key: :no_set_caller_id, optional: true
  belongs_to :no_set_refuser, class_name: "Player", optional: true
  belongs_to :flash_claim, class_name: "Claim", optional: true

  validates :code, presence: true, uniqueness: true, format: {with: CODE_FORMAT}

  before_validation :generate_code, on: :create
  # SPEC, Accounts, Stats: the update that ends the room writes each logged-in player's result with it.
  after_update :write_results, if: :just_ended?
  after_update_commit :broadcast_game_state
  # Bot timers (SPEC, AI opponent > How a bot plays): the room starts or restarts, the board changes
  # or a claim resolves. Each bot's number rises inside the change's transaction, so an earlier
  # BotMoveJob is stale from the commit on and a rollback undoes the raise; the new jobs are
  # enqueued once it commits, after the broadcasts.
  after_update :raise_bot_timers, if: :bot_timers_due_change?
  after_update_commit :enqueue_bot_moves
  after_rollback { @bot_moves_due = nil }

  # Acts only from waiting, under the lock (§6 Key invariants); nil when ignored.
  def start!
    with_lock do
      return nil unless waiting?

      shuffled = (0..80).to_a.shuffle
      update!(status: :playing, started_at: Time.current, board: shuffled.first(12), deck: shuffled.drop(12), discard: [], start_voters: [], last_dealt: [], **CLEAR_REFUSAL)
    end
  end

  # Acts only from ended, under the lock (§6 Key invariants); nil when ignored.
  def restart!
    with_lock do
      return nil unless ended?

      shuffled = (0..80).to_a.shuffle
      players.each { |p| p.update!(score: 0, locked_until: nil, forfeited_at: nil) }
      update!(
        status: :playing,
        started_at: Time.current,
        board: shuffled.first(12),
        deck: shuffled.drop(12),
        discard: [],
        claim_player_id: nil,
        claim_started_at: nil,
        no_set_caller_id: nil,
        no_set_started_at: nil,
        no_set_voters: [],
        start_voters: [],
        last_dealt: [],
        **CLEAR_REFUSAL
      )
    end
  end

  # Saves a joining person and says whether it did, as their own save would. In a room created on the TV screen
  # nobody has joined yet, the join and its becoming the host are one write, under the lock: of two at once, the one
  # that saves first (SPEC, TV screen > Who hosts it). The column only ever goes from true to false, so a stale
  # false is never wrong and a stale true is read again under the lock.
  def save_join(player)
    return player.save unless first_joiner_hosts

    with_lock do
      next false unless player.save

      update!(host_player_id: player.id, first_joiner_hosts: false) if first_joiner_hosts
      true
    end
  end

  # The host adds a bot (SPEC, AI opponent > Adding a bot): only while waiting, checked under the
  # lock as starting is, at one of the three levels and with a preset color free. Nil when ignored,
  # a lost race for the color or the name at its index included: a join takes no game lock but the first of a TV
  # room (save_join).
  # `skip_colors`: the landing's bot passes its creator's preferred colors, so the bot takes the first
  # free preset not among them, the first free one when every free one is skipped (SPEC, AI opponent >
  # Adding a bot from the landing).
  def add_bot!(level, skip_colors: [])
    return nil unless level.is_a?(String) && Player.bot_levels.key?(level)

    with_lock do
      return nil unless waiting?

      free = free_colors
      color = (free - skip_colors).first || free.first
      return nil unless color

      names = players.reload.map(&:name)
      players.create!(name: Player.bot_name(level, names), color: color, bot_level: level)
    end
  rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
    nil
  end

  # The host removes a bot (SPEC, AI opponent > Removing a bot): only while waiting, checked under the
  # lock as starting is, and only a bot of this room. Nil when ignored. The game's updated_at is written
  # in the same transaction: deleting the newest player would lower the stream version below what screens
  # show (SPEC §7), and that write also sends the broadcasts a join sends.
  def remove_bot!(id)
    with_lock do
      return nil unless waiting?

      bot = players.bots.find_by(id: id)
      return nil unless bot

      bot.destroy!
      players.reset
      touch
      bot
    end
  end

  # The host changes a bot's level (SPEC, AI opponent > Changing a bot's level): only while waiting,
  # checked under the lock as removing is, only a bot of this room and only to another of the three
  # levels. The bot takes the lowest free name of its new level and keeps its color, readiness and
  # join order. Its own row is written, so the lobby broadcasts carry a version newer than anything
  # shown. Nil when ignored, a lost race for the name included.
  def change_bot_level!(id, level)
    return nil unless level.is_a?(String) && Player.bot_levels.key?(level)

    bot = with_lock do
      return nil unless waiting?

      bot = players.bots.find_by(id: id)
      return nil unless bot && bot.bot_level != level

      others = players.where.not(id: bot.id).pluck(:name)
      bot.update!(bot_level: level, name: Player.bot_name(level, others))
      bot
    end
    players.reset
    broadcast_lobby_state
    bot
  rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
    nil
  end

  # SPEC, Options while waiting: takes the options as the request sends them, `mode` by name and each switch as
  # "1" or "0". Any other value leaves its option as it is, Win by 2 is only ever on with First to 5, and nothing
  # is written or broadcast unless an option changes. Acts only from waiting, under the lock (§6 Key invariants).
  def change_options!(changes)
    changes = changes.to_h.stringify_keys
    with_lock do
      return nil unless waiting?

      self.mode = changes["mode"] if Game.modes.key?(changes["mode"])
      OPTION_SWITCHES.each { |option| self[option] = changes[option] == "1" if %w[1 0].include?(changes[option]) }
      self.win_by_two = false unless quick?
      save! if changed?
    end
  end

  # The options the room has, as change_options! names them.
  def options = {mode: mode, win_by_two: win_by_two, hide_scores: hide_scores, deck_levels: deck_levels}

  # Every preset color taken: no join and no bot fits (SPEC §4, The 8-player cap).
  def full?
    free_colors.empty?
  end

  # The presets no player of the room holds, in preset order. A fresh query each call, never the
  # players association's cache, which holds the unsaved join PlayersController#create builds.
  def free_colors
    Player::PRESET_COLORS - Player.where(game_id: id).pluck(:color)
  end

  # A bot counts as voted from the moment it joins.
  def ready?(player)
    player.bot? || start_voters.include?(player.id)
  end

  def ready_count
    players.to_a.count { |p| ready?(p) }
  end

  # The people still to vote: "waiting for n more" never counts a bot.
  def ready_waiting_count
    players.to_a.count { |p| !ready?(p) }
  end

  # 2 or more players, bots included, at least one a person: nobody else could call No Set.
  def startable?
    people, bots = players.to_a.partition { |p| !p.bot? }
    people.any? && people.size + bots.size >= 2
  end

  def vote_start!(player)
    with_lock do
      return nil unless waiting?
      return self if start_voters.include?(player.id)

      update!(start_voters: start_voters + [player.id])
      start! if startable? && ready_waiting_count.zero?
      self
    end
  end

  # Once ended, "Play again" is a ready vote over start_voters: every active player, the voter included.
  def vote_play_again!(player)
    with_lock do
      return nil unless ended?
      return self if start_voters.include?(player.id)

      new_voters = start_voters + [player.id]
      update!(start_voters: new_voters)
      restart! if (players.select(&:active?).map(&:id) - new_voters).empty?
      self
    end
  end

  def play_again_waiting_count
    (players.select(&:active?).map(&:id) - start_voters).size
  end

  def broadcast_lobby_state
    broadcast_replace_to "game:#{code}",
      target: "board",
      partial: "games/board",
      locals: {game: self}
    # The waiting room tile holds the add-bot control, which the last free color's join disables.
    broadcast_replace_to "game:#{code}",
      target: "room_tile",
      partial: "games/room_tile",
      locals: {game: self}
    broadcast_replace_to "game:#{code}",
      target: "scoreboard",
      partial: "games/scoreboard",
      locals: {game: self}
    players.each { |p| p.broadcast_controller_status(game: self) }
  end

  def standings
    players.order(score: :desc, id: :asc).to_a
  end

  # SPEC, Hide scores: points show when the option is off or the room has ended. Every view that
  # shows points, or an order or flag derived from them, asks this.
  def scores_visible? = !hide_scores || ended?

  # SPEC, Deck levels: `beginning`, `middle` or `end` from the cards left in the deck.
  def deck_level
    return :beginning if deck.size >= DECK_BEGINNING_MIN
    return :middle if deck.size >= DECK_MIDDLE_MIN

    :end
  end

  # The one test every view that shows the number of cards left asks (Deck levels, Never in the page).
  def deck_count_visible? = !deck_levels

  # What a scoreboard lists: by score once scores show, in join order while they are hidden.
  def scoreboard_players
    scores_visible? ? standings : players.order(:id).to_a
  end

  # SPEC, Win by 2: the one place the First to 5 rule lives. A quick room, the player at 5 points or
  # more and, with Win by 2, at least WIN_BY_MARGIN more than every other row of `players` (bots and
  # forfeited players included). Reads fresh scores from the database.
  def quick_win?(player)
    return false unless quick? && player.score >= QUICK_WIN_SCORE
    return true unless win_by_two

    players.where.not(id: player.id).none? { |other| player.score - other.score < WIN_BY_MARGIN }
  end

  # Nil on a tie for first place.
  def winner
    first, second = standings
    first if first && (second.nil? || first.score > second.score)
  end

  # Competition ranking: tied players share a rank.
  def rank_of(player)
    players.where("score > ?", player.score).count + 1
  end

  def board_cards
    board.map { |id| Card.new(id) }
  end

  def claim_active?
    claim_player_id.present?
  end

  def no_set_active?
    no_set_started_at.present?
  end

  # The claim running now, nil when none (§6 Key invariants): the room is playing and its newest
  # claim is pending and held by claim_player_id. A claim left pending by an earlier game is never it.
  def current_claim
    return nil unless playing? && claim_active?

    newest = claims.order(:id).last
    newest if newest&.pending? && newest.player_id == claim_player_id
  end

  # A found Set shows (SPEC §6, Key invariants): the flash claim is correct and its three cards are
  # still on the board, which is frozen until ClearClaimFlashJob deals. A claim resolved before the
  # deal moved to the end of the showing has its cards gone, so it never freezes the board.
  def found_set_showing?
    return false unless playing? && flash_claim&.correct?

    ids = flash_claim.card_ids
    ids.present? && (ids - board).empty?
  end

  # The claim border (SPEC §11): [state, card ids] drawn on the board's cards, the same on every
  # screen. :pick on the running claim's picks, :found on a found Set's three cards while it shows,
  # :miss on the picks of a wrong or expired claim while it is the flash claim, nothing otherwise.
  def claim_border
    claim = current_claim
    return [:pick, claim.card_ids || []] if claim
    return [:found, flash_claim.card_ids] if found_set_showing?

    missed = flash_claim if playing?
    return [:miss, missed.card_ids || []] if missed&.wrong? || missed&.expired?

    [:pick, []]
  end

  # A refusal blocks No Set for everyone for NO_SET_TIMEOUT (§2).
  def no_set_blocked?
    no_set_refused_at.present? && no_set_refused_at > NO_SET_TIMEOUT.seconds.ago
  end

  def can_refuse_no_set?(player)
    no_set_active? && no_set_refused_at.nil? && player.active? && player.in_play? &&
      player.id != no_set_caller_id && !no_set_voters.include?(player.id)
  end

  # The people who count in a vote: active and still in play (SPEC, Forfeit).
  def active_players_in_play = players.select { |p| p.active? && p.in_play? }

  # Whose forfeit the screens announce (SPEC, Forfeit, The notice): while the room plays, the player with the
  # latest forfeited_at less than RESULT_TIME ago. Read from the clock, so two forfeits and a redraw agree.
  def forfeit_notice
    return nil unless playing?

    since = RESULT_TIME.seconds.ago
    players.select { |p| p.forfeited_at && p.forfeited_at > since }.max_by(&:forfeited_at)
  end

  # A person stops playing for the rest of the game, under the lock; nil when ignored (SPEC, Forfeit).
  # Their own running claim is dropped unjudged, their No Set vote is removed, and the room ends in
  # the same update when fewer than two players or no person remain in play. The game's updated_at
  # is written either way, so the broadcast carries a newer version.
  def forfeit!(player)
    with_lock do
      return nil unless playing?

      forfeiter = players.reset.find { |p| p.id == player.id }
      return nil if forfeiter.nil? || forfeiter.bot? || forfeiter.forfeited?

      forfeiter.update!(forfeited_at: Time.current)
      remaining = players.reset.select(&:in_play?)
      attrs = {updated_at: Time.current}
      if claim_player_id == forfeiter.id
        attrs[:claim_player_id] = nil
        attrs[:claim_started_at] = nil
      end
      attrs[:no_set_voters] = no_set_voters - [forfeiter.id] if no_set_active?

      if remaining.size < 2 || remaining.none? { |p| !p.bot? }
        update!(attrs.merge(status: :ended, ended_at: Time.current, claim_player_id: nil, claim_started_at: nil,
          no_set_caller_id: nil, no_set_started_at: nil, no_set_voters: [], flash_claim_id: nil, **CLEAR_REFUSAL))
      else
        update!(attrs)
        resolve_no_set! if no_set_active? && all_active_players_voted?
        ClearForfeitNoticeJob.set(wait: RESULT_TIME.seconds).perform_later(self)
      end
      self
    end
  end

  # arrived_at: when the call reached the app, for the near-tie log (§6 Lost races are logged).
  def try_claim!(player, arrived_at: Time.current)
    with_lock do
      return nil unless playing?
      return nil if found_set_showing?
      return nil if player.locked?
      return nil if forfeited_in_db?(player)
      return log_near_tie(player, arrived_at) if claim_active?

      cancel_no_set! if no_set_active?

      claim = claims.create!(player: player, started_at: Time.current, result: :pending)
      # A wrong or expired claim's red border goes in the update that opens this one (SPEC §11).
      missed = flash_claim&.wrong? || flash_claim&.expired?
      update!(claim_player_id: player.id, claim_started_at: Time.current, **(missed ? {flash_claim_id: nil} : {}))
      ExpireClaimJob.set(wait: CLAIM_TIMEOUT.seconds).perform_later(claim)
      claim
    end
  end

  def release_claim!
    update!(claim_player_id: nil, claim_started_at: nil)
  end

  def call_no_set!(player)
    with_lock do
      return nil unless playing?
      return nil if found_set_showing?
      return nil if claim_active?
      return nil if no_set_active?
      return nil if no_set_blocked?
      return nil if forfeited_in_db?(player)

      update!(no_set_caller_id: player.id, no_set_started_at: Time.current, no_set_voters: [player.id])
      ExpireNoSetJob.set(wait: NO_SET_TIMEOUT.seconds).perform_later(self)
      self
    end
  end

  # "There's a Set": cancels the running call and blocks No Set for NO_SET_TIMEOUT. Once per board.
  def refuse_no_set!(player)
    with_lock do
      return nil unless can_refuse_no_set?(player)
      return nil if forfeited_in_db?(player)

      update!(no_set_caller_id: nil, no_set_started_at: nil, no_set_voters: [],
        no_set_refuser_id: player.id, no_set_refused_at: Time.current)
      UnblockNoSetJob.set(wait: NO_SET_TIMEOUT.seconds).perform_later(self)
      self
    end
  end

  def join_no_set!(player)
    with_lock do
      return nil unless no_set_active?
      return nil if forfeited_in_db?(player)
      return self if no_set_voters.include?(player.id)

      new_voters = no_set_voters + [player.id]
      update!(no_set_voters: new_voters)
      resolve_no_set! if all_active_players_voted?
      self
    end
  end

  def cancel_no_set!
    update!(no_set_caller_id: nil, no_set_started_at: nil, no_set_voters: [])
  end

  def resolve_no_set!
    can_add = [3, 18 - board.size, deck.size].min
    drawn = deck.first(can_add)
    new_board = board + drawn
    new_deck = deck.drop(can_add)

    update!(
      board: new_board,
      deck: new_deck,
      no_set_caller_id: nil,
      no_set_started_at: nil,
      no_set_voters: [],
      last_dealt: drawn,
      last_dealt_at: Time.current,
      status: new_deck.empty? ? :ended : :playing,
      **CLEAR_REFUSAL
    )
    ClearLastDealtJob.set(wait: 3.seconds).perform_later(self, drawn) if drawn.any?
  end

  # The end of a found Set's showing (SPEC §6), called by ClearClaimFlashJob inside the lock: the
  # three cards leave, up to 12 are dealt (none on a 15 or 18-card board), the refusal is free and
  # the room ends when the deal empties the deck or the finder reached the quick-win score.
  def deal_found_set!(claim)
    ids = claim.card_ids
    remaining = board - ids
    drawn = deck.first([12 - remaining.size, 0].max)
    new_deck = deck.drop(drawn.size)
    ended = new_deck.empty? || quick_win?(claim.player.reload)

    # Each drawn card takes a removed card's slot, in board order; a removed slot with no
    # drawn card closes up and the cards after it shift, keeping their order (SPEC §2 Round flow).
    replacements = drawn.dup
    new_board = board.filter_map { |id| ids.include?(id) ? replacements.shift : id }

    update!(
      board: new_board,
      deck: new_deck,
      discard: discard + ids,
      last_dealt: drawn,
      last_dealt_at: Time.current,
      flash_claim_id: nil,
      status: ended ? :ended : :playing,
      **CLEAR_REFUSAL
    )
    ClearLastDealtJob.set(wait: 3.seconds).perform_later(self, drawn) if drawn.any?
  end

  def just_dealt?(card_id)
    last_dealt.include?(card_id)
  end

  def broadcast_game_state
    broadcast_replace_to "game:#{code}",
      target: "board",
      partial: "games/board",
      locals: {game: self}
    broadcast_replace_to "game:#{code}",
      target: "scoreboard",
      partial: "games/scoreboard",
      locals: {game: self}
    broadcast_replace_to "game:#{code}",
      target: "announcement",
      partial: "games/announcement",
      locals: {game: self, flash_claim: flash_claim}
    broadcast_replace_to "game:#{code}",
      target: "start_button",
      partial: "games/start_button",
      locals: {game: self}
    broadcast_replace_to "game:#{code}",
      target: "room_tile",
      partial: "games/room_tile",
      locals: {game: self}
    players.each { |player| player.broadcast_controller_status(game: self) }
  end

  # A pick shows to every screen but the claimer's (SPEC §11, Everyone else sees the picks,
  # live): the big screen's board and the other people's status, nothing else. The status is
  # drawn as a room update draws it, so a Set found panel still showing is kept.
  def broadcast_picks
    broadcast_replace_to "game:#{code}",
      target: "board",
      partial: "games/board",
      locals: {game: self}
    players.where.not(id: claim_player_id).each { |player| player.broadcast_controller_status(game: self) }
  end

  private

  def just_ended?
    saved_change_to_status? && ended? && status_before_last_save == "playing"
  end

  def write_results
    GameResult.write_for(self)
  end

  # A correct claim's resolution draws nothing: the deal that ends its showing does (a changed board).
  def bot_timers_due_change?
    saved_change_to_status? || saved_change_to_board? ||
      (saved_change_to_claim_player_id? && claim_player_id.nil? && !found_set_showing?)
  end

  # Written without callbacks (SPEC §4 `bot_timer`): a draw shows nothing. Keeps each bot's new
  # number, read back in the same transaction, for the jobs enqueued after commit. A later
  # change in the transaction replaces them, so one job per bot carries the latest.
  def raise_bot_timers
    return @bot_moves_due = nil unless playing?

    drawing = bot_set_found? ? players.where(id: finder_before_last_save.id) : players
    @bot_moves_due = drawing.raise_bot_timers
  end

  # A bot's own Set (SPEC, AI opponent > How a bot plays, Its timer): the deal that ended a bot's
  # found Set. Only that bot draws again; a start, a restart or anything a person does draws for all.
  def bot_set_found?
    saved_change_to_board? && !saved_change_to_status? && finder_before_last_save&.bot?
  end

  # The player whose correct claim's showing this update ended, nil for any other update.
  def finder_before_last_save
    return nil unless saved_change_to_flash_claim_id? && flash_claim_id.nil? && flash_claim_id_before_last_save
    claim = Claim.find_by(id: flash_claim_id_before_last_save)
    claim.player if claim&.correct?
  end

  def enqueue_bot_moves
    due, @bot_moves_due = @bot_moves_due, nil
    return unless due && playing?

    due.each { |bot, number| bot.enqueue_bot_move(number) }
  end

  # A call that lost on the running claim alone. Returns nil, like every refused call.
  def log_near_tie(player, arrived_at)
    late_ms = ((arrived_at - claim_started_at) * 1000).round
    Rails.logger.info("near_tie game=#{code} winner=#{claim_player_id} loser=#{player.id} late_ms=#{late_ms}")
    nil
  end

  def all_active_players_voted?
    active_ids = active_players_in_play.map(&:id)
    active_ids.any? && (active_ids - no_set_voters).empty?
  end

  # Read inside the lock, so a stale in-memory player cannot slip past a forfeit.
  def forfeited_in_db?(player)
    Player.where(id: player.id).where.not(forfeited_at: nil).exists?
  end

  def generate_code
    return if code.present?

    loop do
      candidate = Array.new(6) { CODE_ALPHABET.sample }.join
      unless Game.exists?(code: candidate)
        self.code = candidate
        break
      end
    end
  end
end
