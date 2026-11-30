# Runs the block in the named Capybara session, a second browser such as a
# phone beside the big screen.
module SystemSessions
  def on(session, &) = Capybara.using_session(session, &)
end

RSpec.configure { |config| config.include SystemSessions, type: :system }
