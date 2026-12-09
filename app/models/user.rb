# An account (SPEC, Accounts): one per email, and nothing more than the email. The player's name stays on
# each Player. Emails are compared trimmed and ignoring case.
class User < ApplicationRecord
  has_many :sessions, dependent: :destroy
  has_many :game_results, dependent: :delete_all

  normalizes :email_address, with: ->(email) { normalize_email(email) }

  validates :email_address, presence: true, uniqueness: true

  def self.normalize_email(email) = email.to_s.strip.downcase
end
