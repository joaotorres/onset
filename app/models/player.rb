class Player < ApplicationRecord
  COLOR_FORMAT = /\A#[0-9A-Fa-f]{6}\z/
  PRESET_COLORS = %w[#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A].freeze

  belongs_to :game

  # Nil for a person. A bot is a player Onset plays itself (SPEC, AI opponent).
  enum :bot_level, {easy: 0, medium: 1, hard: 2}, prefix: :bot

  # Seconds a bot waits before calling SET!, drawn uniformly in its level's range (SPEC, AI opponent > How a bot plays).
  BOT_DELAYS = {"easy" => 30.0..50.0, "medium" => 15.0..30.0, "hard" => 6.0..15.0}.freeze

  # The bots' random source: their delays and the Set they pick. Specs swap it for a fixed one.
  cattr_accessor :bot_random, default: Random

  validates :name, presence: true, length: {maximum: 20}
  validates :color, presence: true, format: {with: COLOR_FORMAT}, uniqueness: {scope: :game_id, message: "has already been taken in this game"}
  # On create only: a room live before this rule may hold a non-preset row.
  validates :color, inclusion: {in: PRESET_COLORS}, on: :create
  validates :session_token, presence: true, uniqueness: true
  validate :name_unique_within_game

  before_validation :generate_session_token, on: :create
  # SPEC, Accounts, Deleting an account: a join racing the deletion joins as a guest. Runs inside the save's transaction.
  before_save :drop_deleted_user_id, if: :will_save_change_to_user_id?
  after_create_commit :broadcast_player_joined
  after_update_commit :broadcast_controller_status

  # The lowest free name of a level, "Easy bot", "Easy bot 2", ..., matched
  # case-insensitively against the names taken in the room, people's included.
  def self.bot_name(level, taken_names)
    taken = taken_names.map(&:downcase)
    base = "#{level.to_s.capitalize} bot"
    (1..).each do |n|
      name = (n == 1) ? base : "#{base} #{n}"
      return name unless taken.include?(name.downcase)
    end
  end

  scope :bots, -> { where.not(bot_level: nil) }

  # The raise half of a bot's draw, the one place bot_timer is written (SPEC §4 `bot_timer`): raises
  # the bots in this relation by one, in one update with no callbacks, and returns [bot, number]
  # pairs, each with its new number, for `enqueue_bot_move`. A person's count stays 0.
  def self.raise_bot_timers
    bots.update_all("bot_timer = bot_timer + 1")
    bots.map { |bot| [bot, bot.bot_timer] }
  end

  # SPEC, Accounts, Claim profile (At login): the guest Player a browser's `player_token` names, a person with
  # no user_id, becomes the User's, silently, unless the User already has a Player in that room. Only that one
  # Player. Skips callbacks: nothing on any screen changes.
  def self.claim_for(user, session_token)
    return if session_token.blank?

    guest = where(session_token: session_token, user_id: nil, bot_level: nil).take
    return unless guest && !where(game_id: guest.game_id, user_id: user.id).exists?

    # One transaction: the User's existence is checked and the claim written before a deletion can commit.
    transaction do
      next unless User.exists?(user.id)

      guest.update_column(:user_id, user.id)
      GameResult.write_for(guest.game, [guest])
    end
  rescue ActiveRecord::RecordNotUnique
    nil # the User joined that room from another browser a moment ago
  end

  def bot? = bot_level.present?

  # A bot is never active, so every vote that counts active players counts people only (SPEC §2 Edge cases).
  def active? = !bot? && last_seen_at.present? && last_seen_at > 30.seconds.ago

  # A person who forfeited stopped playing for the rest of the game (SPEC, Forfeit); a bot never does.
  def forfeited? = forfeited_at.present?

  def in_play? = bot? || !forfeited?

  # Bookkeeping only: skips callbacks because a heartbeat broadcast would
  # show nothing new (SPEC §7).
  def seen! = update_column(:last_seen_at, Time.current)

  # The job half of a bot's draw: `Player.raise_bot_timers` raised bot_timer to this number, so the earlier job no longer matches (SPEC §4 `bot_timer`).
  def enqueue_bot_move(number)
    BotMoveJob.set(wait: bot_random.rand(BOT_DELAYS.fetch(bot_level)).seconds).perform_later(self, number)
  end

  # Only picks the player screen that shows the bot controls; not ApplicationController#host?(game), the cookie check.
  def shows_bot_controls? = game.host_player_id == id

  def locked? = locked_until.present? && locked_until > Time.current

  # "wrong" or "expired": why the current lockout happened.
  def lockout_reason
    lockout_claim&.result
  end

  # The current lockout's length, from the claim that caused it.
  def lockout_seconds
    lockout_claim&.lockout_seconds || Game::CLAIM_TIMEOUT
  end

  # The wrong or expired claim behind the current lockout: its reason, length and whether
  # it cost a point all come from this one claim.
  #
  # Memoized per instance, for the current locked_until only (a new lockout looks again), nil included.
  def lockout_claim
    return @lockout_claim if defined?(@lockout_claim) && @lockout_claim_until == locked_until

    @lockout_claim_until = locked_until
    @lockout_claim = game.claims.where(player: self, result: [:wrong, :expired]).order(:resolved_at).last
  end

  def reload(*)
    remove_instance_variable(:@lockout_claim) if defined?(@lockout_claim)
    super
  end

  # A bot has no player screen (§7, Streams), so its stream gets nothing.
  def broadcast_controller_status(game: nil)
    return if bot?

    broadcast_replace_to "player:#{id}",
      target: "controller_status",
      partial: "players/controller_status",
      locals: {player: self, game: game}
  end

  private

  def drop_deleted_user_id
    self.user_id = nil if user_id && !User.exists?(user_id)
  end

  def broadcast_player_joined
    game.broadcast_lobby_state
  end

  def generate_session_token
    self.session_token ||= SecureRandom.hex(16)
  end

  def name_unique_within_game
    return unless game_id && name

    scope = game.players.where("LOWER(name) = LOWER(?)", name)
    scope = scope.where.not(id: id) if persisted?

    errors.add(:name, "has already been taken in this game") if scope.exists?
  end
end
