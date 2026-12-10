# An account (SPEC, Accounts): one per email, and nothing more than the email. The player's name stays on
# each Player. Emails are compared trimmed and ignoring case.
class User < ApplicationRecord
  has_many :sessions, dependent: :destroy
  has_many :game_results, dependent: :delete_all

  normalizes :email_address, with: ->(email) { normalize_email(email) }

  validates :email_address, presence: true, uniqueness: true

  def self.normalize_email(email) = email.to_s.strip.downcase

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
end
