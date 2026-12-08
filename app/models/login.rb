# Login by emailed code under its per-email limits (SPEC, Accounts, Codes and limits; jt-playbook AUTH.md).
# Every count is read and written in one transaction that holds the email's LoginFailure row, so two requests
# at the same moment cannot both pass a limit. `email` is already normalised (User.normalize_email). Every
# email typed is counted alike, with an account or without, so a wait never says which emails have one.
module Login
  CODES_PER_EMAIL = 3

  # :sent with the code to mail, :ok with the return address stored with the code, :invalid, or :wait.
  Result = Data.define(:status, :code, :return_to, :wait_seconds) do
    def initialize(status:, code: nil, return_to: nil, wait_seconds: 0) = super

    # Rounded up, so "Try again in 1 minute" never shows with time still to wait.
    def wait_minutes = (wait_seconds / 60.0).ceil
  end

  # A new code for the email, replacing the one before, unless the email is over its limit. A refused request
  # is not counted.
  def self.request_code(email:, return_to:)
    key = LoginKey.email(email)

    LoginFailure.transaction do
      LoginFailure.locked(key)
      wait = LoginRequest.wait_left(key, LoginRequest::CODE_SENT, CODES_PER_EMAIL)
      next Result.new(status: :wait, wait_seconds: wait) if wait.positive?

      LoginRequest.record(key, LoginRequest::CODE_SENT)
      Result.new(status: :sent, code: LoginCode.issue(email, return_to: return_to))
    end
  end

  # Checks a typed code. During a wait the try is not checked and not counted: the code keeps its tries and
  # the wait does not grow. A login clears the failures in a row.
  def self.try_code(email:, code:)
    LoginFailure.transaction do
      failures = LoginFailure.locked(LoginKey.email(email))
      wait = failures.wait_left
      next Result.new(status: :wait, wait_seconds: wait) if wait.positive?

      if (login_code = LoginCode.redeem(email, code.to_s))
        failures.cleared!
        Result.new(status: :ok, return_to: login_code.return_to)
      else
        failures.failed!
        Result.new(status: :invalid)
      end
    end
  end
end
