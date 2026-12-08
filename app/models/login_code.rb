# The 6-digit code sent by email (SPEC, Accounts, Codes and limits): only its digest is stored, it lasts 10
# minutes and takes 5 tries, and a newer code for the same email replaces it. `link_token_digest` stays empty
# until the login link is built.
class LoginCode < ApplicationRecord
  EXPIRES_IN = 10.minutes
  MAX_TRIES = 5

  # The codes of an email neither used nor replaced: at most one, the newest.
  scope :current_for, ->(email) { where(email_address: email, used_at: nil, replaced_at: nil) }

  # A new code for the email, replacing the one before; returns the code, which is kept nowhere.
  def self.issue(email, return_to:)
    code = format("%06d", SecureRandom.random_number(1_000_000))
    transaction do
      current_for(email).update_all(replaced_at: Time.current)
      create!(email_address: email, code_digest: LoginKey.code(email, code), return_to: return_to,
        expires_at: EXPIRES_IN.from_now)
    end
    code
  end

  # The email's code when the typed one is it, marked used so it works once; nil otherwise. A try is counted
  # against the email's current code either way, until it has none left.
  def self.redeem(email, code)
    transaction do
      row = current_for(email).order(:id).last
      next unless row&.takes_a_try?

      row.increment!(:tries)
      next unless ActiveSupport::SecurityUtils.secure_compare(row.code_digest, LoginKey.code(email, code))

      row.update!(used_at: Time.current)
      row
    end
  end

  def takes_a_try? = expires_at.future? && tries < MAX_TRIES
end
