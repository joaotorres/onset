# Login by emailed code under its per-email limits (SPEC, Accounts, Codes and limits; jt-playbook AUTH.md).
# Every count is read and written in one transaction that holds the email's LoginFailure row, so two requests
# at the same moment cannot both pass a limit. `email` is already normalised (User.normalize_email). Every
# email typed is counted alike, with an account or without, so a wait never says which emails have one.
module Login
  CODES_PER_EMAIL = 3

  # :sent with the code to mail, :ok with the return address stored with the code, :invalid, or :wait.
  Result = Data.define(:status, :code, :link_token, :return_to, :email, :wait_seconds) do
    def initialize(status:, code: nil, link_token: nil, return_to: nil, email: nil, wait_seconds: 0) = super

    # Rounded up, so "Try again in 1 minute" never shows with time still to wait.
    def wait_minutes = (wait_seconds / 60.0).ceil
  end

  CODES_PER_IP = 10
  TRIES_PER_IP = 30

  # A new code for the email, replacing the one before, unless the email, or the known browser's own count
  # for it, or the IP address is over its limit. `browser` is the id of a known browser for this very email,
  # else nil: it counts under a key of its own, and the email's shared count never holds it up. A refused
  # request is not counted.
  def self.request_code(email:, return_to:, ip:, browser:)
    own = own_key(email, browser)
    ip_key = LoginKey.ip(ip)

    LoginFailure.transaction do
      lock_all(own, ip_key)
      wait = [
        LoginRequest.wait_left(own, LoginRequest::CODE_SENT, CODES_PER_EMAIL),
        LoginRequest.wait_left(ip_key, LoginRequest::CODE_SENT, CODES_PER_IP)
      ].max
      next Result.new(status: :wait, wait_seconds: wait) if wait.positive?

      LoginRequest.record(own, LoginRequest::CODE_SENT)
      LoginRequest.record(ip_key, LoginRequest::CODE_SENT)
      issued = LoginCode.issue(email, return_to: return_to)
      Result.new(status: :sent, code: issued.code, link_token: issued.link_token)
    end
  end

  # Presses of a login link's Log in. Only the address's try limit applies: the link is exempt from the
  # wrong-code waits, since it cannot be guessed, and every press counts as a try for the address, a token no
  # code carries included, so a script trying tokens is bounded. The block gets the code's email and returns the id
  # of this browser when it is a known browser for it, else nil. :ok carries the email and return address, and
  # clears the failures in a row as a login by code does; :invalid is any link that no longer works.
  def self.try_link(token:, ip:)
    ip_key = LoginKey.ip(ip)
    row = LoginCode.for_link(token)
    keys = [ip_key]
    if row
      browser = yield(row.email_address)
      keys += [own_key(row.email_address, browser), LoginKey.email(row.email_address)]
    end

    LoginFailure.transaction do
      rows = lock_all(*keys)
      wait = LoginRequest.wait_left(ip_key, LoginRequest::CODE_TRY, TRIES_PER_IP)
      next Result.new(status: :wait, wait_seconds: wait) if wait.positive?

      LoginRequest.record(ip_key, LoginRequest::CODE_TRY)
      login_code = LoginCode.redeem_link(token)
      next Result.new(status: :invalid) unless login_code

      keys.drop(1).each { |key| rows.fetch(key).cleared! }
      Result.new(status: :ok, email: login_code.email_address, return_to: login_code.return_to)
    end
  end

  # Checks a typed code. During a wait, the email's, the known browser's or the address's, the try is not
  # checked and not counted: the code keeps its tries and the wait does not grow. A login clears the failures
  # in a row, the known browser's own and the email's shared ones alike: only the owner of the inbox gets there.
  def self.try_code(email:, code:, ip:, browser:)
    own = own_key(email, browser)
    shared = LoginKey.email(email)
    ip_key = LoginKey.ip(ip)

    LoginFailure.transaction do
      rows = lock_all(own, shared, ip_key)
      failures = rows.fetch(own)
      wait = [failures.wait_left, LoginRequest.wait_left(ip_key, LoginRequest::CODE_TRY, TRIES_PER_IP)].max
      next Result.new(status: :wait, wait_seconds: wait) if wait.positive?

      LoginRequest.record(ip_key, LoginRequest::CODE_TRY)
      if (login_code = LoginCode.redeem(email, code.to_s))
        failures.cleared!
        rows.fetch(shared).cleared!
        Result.new(status: :ok, return_to: login_code.return_to)
      else
        failures.failed!
        Result.new(status: :invalid)
      end
    end
  end

  def self.own_key(email, browser) = browser ? LoginKey.browser(email, browser) : LoginKey.email(email)

  # Locks the keys' rows in one fixed order, so two requests never wait on each other's second row.
  def self.lock_all(*keys)
    keys.uniq.sort.to_h { |key| [key, LoginFailure.locked(key)] }
  end
  private_class_method :own_key, :lock_all
end
