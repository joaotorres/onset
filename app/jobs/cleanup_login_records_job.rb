# SPEC §12: hourly, deletes the login records nothing reads any more. Expired codes, code requests the
# 10-minute limit no longer reaches, failure counts that read as zero, and sessions unused for a year.
class CleanupLoginRecordsJob < ApplicationJob
  def perform
    LoginCode.where(expires_at: ...Time.current).delete_all
    LoginRequest.outside_window.delete_all
    LoginFailure.forgotten.delete_all
    Session.unused.delete_all
  end
end
