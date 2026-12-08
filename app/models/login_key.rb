# The keyed digests the login tables hold in place of codes and of the emails their counts are kept for
# (SPEC §4, Account tables), so `login_failures` and `login_requests` alone name nobody and no code.
module LoginKey
  # The count an email's codes sent and failed tries add to, whoever typed it.
  def self.email(email) = digest("email:#{email}")

  # A known browser's own count for its email: only its own requests add to it, strangers' never do.
  def self.browser(email, browser_id) = digest("browser:#{email}:#{browser_id}")

  # Every browser at one address, whatever email it types.
  def self.ip(address) = digest("ip:#{address}")

  def self.code(email, code) = digest("code:#{email}:#{code}")

  def self.digest(value) = OpenSSL::HMAC.hexdigest("SHA256", secret, value)

  def self.secret = @secret ||= Rails.application.key_generator.generate_key("login keys", 32)
end
