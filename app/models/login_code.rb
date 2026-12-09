# The 6-digit code sent by email (SPEC, Accounts, Codes and limits): only its digest is stored, it lasts 10
# minutes and takes 5 tries, and a newer code for the same email replaces it. It carries a login link too: a
# long random token whose digest only is stored, single-use, expiring with the code and replaced with it. The
# link is exempt from the code's tries, since a 256-bit token cannot be guessed.
class LoginCode < ApplicationRecord
  EXPIRES_IN = 10.minutes
  MAX_TRIES = 5

  # The code and link token to mail: kept nowhere but in the email.
  Issued = Data.define(:code, :link_token)

  # The codes of an email neither used nor replaced: at most one, the newest.
  scope :current_for, ->(email) { where(email_address: email, used_at: nil, replaced_at: nil) }

  # A new code for the email, replacing the one before and its link.
  def self.issue(email, return_to:)
    code = format("%06d", SecureRandom.random_number(1_000_000))
    token = SecureRandom.urlsafe_base64(32)
    transaction do
      current_for(email).update_all(replaced_at: Time.current)
      create!(email_address: email, code_digest: LoginKey.code(email, code), link_token_digest: LoginKey.link(token),
        return_to: return_to, expires_at: EXPIRES_IN.from_now)
    end
    Issued.new(code: code, link_token: token)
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

  # The code a login link belongs to while the link works: not used, not replaced, not expired. Nil for any
  # other token, whatever the reason, so no caller can tell the cases apart.
  def self.for_link(token)
    return if token.blank?

    current_for_link(token).first
  end

  # The code when the link logs in, marked used so it works once; nil otherwise. The update names the row's
  # state, so two presses at the same moment cannot both win.
  def self.redeem_link(token)
    row = for_link(token)
    return unless row

    row if current_for_link(token).update_all(used_at: Time.current) == 1
  end

  def self.current_for_link(token)
    where(link_token_digest: LoginKey.link(token.to_s), used_at: nil, replaced_at: nil).where(expires_at: Time.current..)
  end
  private_class_method :current_for_link

  def takes_a_try? = expires_at.future? && tries < MAX_TRIES
end
