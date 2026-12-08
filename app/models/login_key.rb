# The keyed digests the login tables hold in place of codes and of the emails their counts are kept for
# (SPEC §4, Account tables), so `login_failures` and `login_requests` alone name nobody and no code.
module LoginKey
  # The count an email's codes sent and failed tries add to, whoever typed it.
  def self.email(email) = digest("email:#{email}")

  def self.code(email, code) = digest("code:#{email}:#{code}")

  def self.digest(value) = OpenSSL::HMAC.hexdigest("SHA256", secret, value)

  def self.secret = @secret ||= Rails.application.key_generator.generate_key("login keys", 32)
end
