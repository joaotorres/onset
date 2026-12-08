# The failed code tries in a row for one key, across codes (jt-playbook AUTH.md, Guess limit across codes): no
# wait for the first 10, then 1, 5 and 30 minutes after the 10th, 11th and 12th and 1 hour after each one
# after. It reads as zero once the last failure is 24 hours old. Read inside a transaction that holds its row,
# which also serialises everything else counted for the key (LoginRequest).
class LoginFailure < ApplicationRecord
  FREE_FAILURES = 10
  WAITS = {10 => 1.minute, 11 => 5.minutes, 12 => 30.minutes}.freeze
  LONGEST_WAIT = 1.hour
  FORGOTTEN_AFTER = 24.hours

  # Rows the cleanup deletes: 24 hours past their last failure, or never failed and a day old.
  scope :forgotten, -> {
    where(last_failed_at: ...FORGOTTEN_AFTER.ago).or(where(last_failed_at: nil, updated_at: ...FORGOTTEN_AFTER.ago))
  }

  # The key's row, locked until the transaction ends. Call inside a transaction.
  def self.locked(key_digest)
    insert({key_digest: key_digest}, unique_by: :key_digest)
    lock.find_by!(key_digest: key_digest)
  end

  def count = (last_failed_at && last_failed_at > FORGOTTEN_AFTER.ago) ? failed_count : 0

  # Seconds until the next try is checked.
  def wait_left
    return 0 if count < FREE_FAILURES

    [last_failed_at + WAITS.fetch(count, LONGEST_WAIT) - Time.current, 0].max
  end

  def failed! = update!(failed_count: count + 1, last_failed_at: Time.current)

  def cleared! = update!(failed_count: 0, last_failed_at: nil)
end
