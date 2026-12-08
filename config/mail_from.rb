# The From address of every email, set whole through MAIL_FROM and never derived from the app's host
# (jt-playbook MAIL.md, From address). Production does not boot without it. The image build, which boots only
# to compile assets (SECRET_KEY_BASE_DUMMY), has no ENV and sends no mail, so it gets the local fallback, as
# development and test do. Required by config/application.rb, before the app's own code can load.
module MailFrom
  LOCAL = "Onset <no-reply@localhost>".freeze

  def self.resolve(env, production:)
    from = env["MAIL_FROM"].to_s.strip
    return from unless from.empty?
    raise KeyError, "MAIL_FROM is not set" if production && env["SECRET_KEY_BASE_DUMMY"].to_s.empty?

    LOCAL
  end
end
