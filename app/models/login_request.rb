# One code sent, kept for the 10 minutes its limit looks back over (SPEC, Accounts, Codes and limits). Counted
# and recorded while the key's LoginFailure row is held, in the database and never the cache, so a count
# cannot fail open.
class LoginRequest < ApplicationRecord
  WINDOW = 10.minutes
  CODE_SENT = "code_sent".freeze
  CODE_TRY = "code_try".freeze

  scope :outside_window, -> { where(created_at: ...WINDOW.ago) }

  # Seconds until the key may add one more of this kind: 0 while it has fewer than the limit in the window.
  def self.wait_left(key_digest, kind, limit)
    times = where(key_digest: key_digest, kind: kind, created_at: WINDOW.ago..)
      .order(created_at: :desc).limit(limit).pluck(:created_at)
    (times.size < limit) ? 0 : [times.last + WINDOW - Time.current, 0].max
  end

  def self.record(key_digest, kind) = create!(key_digest: key_digest, kind: kind, created_at: Time.current)
end
