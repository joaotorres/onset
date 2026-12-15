# An account (SPEC, Accounts): one per email, and nothing more than the email. The player's name stays on
# each Player. Emails are compared trimmed and ignoring case.
class User < ApplicationRecord
  has_many :sessions, dependent: :destroy
  has_many :game_results, dependent: :delete_all

  normalizes :email_address, with: ->(email) { normalize_email(email) }

  validates :email_address, presence: true, uniqueness: true
  # Saved from the name and colors page only (SPEC, Accounts, Name and colors): a join writes the name it
  # used back without this check, as it has already passed a Player's own.
  validates :last_player_name, presence: true, length: {maximum: 20}, on: :name_and_colors
  validate :preferred_colors_are_up_to_three_different_presets

  COLORS_MESSAGE = "Pick up to 3 different colors.".freeze

  # The first of the preferred colors in `free`, in the User's order, else nil.
  def first_preferred_among(free) = preferred_colors.find { |hex| free.include?(hex) }

  def self.normalize_email(email) = email.to_s.strip.downcase

  # The landing's form as this User last started a room (SPEC, Accounts, Last game options), read leniently:
  # a mode other than "quick" is Standard, anything but `true` is off and a bot level other than the three is
  # No bot ("none"), so an empty or odd value reads as the defaults.
  DEFAULT_GAME_OPTIONS = {mode: "standard", hide_scores: false, deck_levels: false, win_by_two: false, bot_level: "none"}.freeze

  def game_options
    stored = last_game_options.is_a?(Hash) ? last_game_options : {}
    {mode: (stored["mode"] == "quick") ? "quick" : "standard", hide_scores: stored["hide_scores"] == true, deck_levels: stored["deck_levels"] == true, win_by_two: stored["win_by_two"] == true,
     bot_level: Player.bot_levels.key?(stored["bot_level"]) ? stored["bot_level"] : "none"}
  end

  # Written by each create from a logged-in browser, all four every time, so an option turned off is kept off
  # and No bot is kept as "none". bot_level is the landing's bot choice: the level of the bot the room was
  # started with, or "none".
  def remember_game_options!(game, bot_level:)
    update_column(:last_game_options, {"mode" => game.mode, "hide_scores" => game.hide_scores, "deck_levels" => game.deck_levels, "win_by_two" => game.win_by_two, "bot_level" => bot_level})
  end

  # The name and colors page's save (SPEC, Accounts, Name and colors): both or neither. Colors that are not
  # 0 to 3 different player colors fail on :preferred_colors, so the name is not saved either.
  def save_name_and_colors(name:, colors:)
    self.last_player_name = name.to_s.strip
    self.preferred_colors = colors
    save(context: :name_and_colors)
  end

  # Deletes the account and its stats (SPEC, Accounts, Deleting an account), all or nothing: the row, its
  # sessions, its results and the login codes for its email. Its Players stay in their rooms as guests, set
  # with `update_all` so no callback redraws a screen: nothing in a room shows an account. The login limit
  # rows stay: they hold digests, and deleting them would reset the limits for the email.
  def delete_account!
    transaction do
      Player.where(user_id: id).update_all(user_id: nil)
      LoginCode.where(email_address: email_address).delete_all
      GameResult.where(user_id: id).delete_all
      sessions.delete_all
      destroy!
    end
  end

  private

  def preferred_colors_are_up_to_three_different_presets
    colors = preferred_colors
    valid = colors.is_a?(Array) && colors.size <= 3 && colors.uniq.size == colors.size &&
      colors.all? { |hex| Player::PRESET_COLORS.include?(hex) }
    errors.add(:preferred_colors, COLORS_MESSAGE) unless valid
  end
end
