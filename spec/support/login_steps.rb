# Logging in by emailed code in request and system specs (SPEC, Accounts). Mail
# is delivered to ActionMailer::Base.deliveries in test, in the same process as
# the system specs' server, so both read the code from the email's subject.
module LoginSteps
  def login_emails = ActionMailer::Base.deliveries

  # The code of the last login email, read from its subject as a player would.
  def emailed_code = login_emails.last.subject[/\A\d{6}/]

  # The login link line of the last login email: the whole URL, and its path as a request takes it.
  def emailed_link = login_emails.last.body.to_s[%r{^Or log in on this device: (\S+)$}, 1]

  def emailed_link_path = URI(emailed_link).path

  # A 6-digit code that is not the one given.
  def wrong_code(code = emailed_code) = (code == "000000") ? "000001" : "000000"
end

# The email step, the code step and both in one, in the request example's own session.
module LoginRequests
  def request_code(email = "ada@example.com", return_to: nil)
    post login_path, params: {email: email, return_to: return_to}.compact
  end

  def try_code(code) = post(login_code_path, params: {login_code: code})

  # Opens the code step as a browser does, which also sends the events waiting in the flash.
  def log_in(email = "ada@example.com", return_to: nil)
    request_code(email, return_to: return_to)
    follow_redirect!
    try_code(emailed_code)
  end

  # The events the last page's track controller sends (SPEC §17, Server actions ride the flash).
  def tracked_events = JSON.parse(doc.at_css("[data-controller=track]")&.[]("data-track-events-value") || "[]")
end

# Logging in through the pages, in a system spec.
module LoginSystemSteps
  def log_in_as(email)
    visit login_path
    fill_in "Email", with: email
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    fill_in "Login code", with: emailed_code
    click_button "Log in"
    # A new account is asked for its name first (SPEC, Accounts, Name and colors): give one and go on.
    # Logged in shows Log out in the account links at the top of the landing and of the name page alike.
    expect(page).to have_css("#account_links button", text: "Log out")
    if page.has_css?("h1", text: "Your name and colors", wait: 0)
      fill_in "Your name", with: "Ada"
      click_button "Save"
      expect(page).to have_no_css("h1", text: "Your name and colors")
    end
    expect(page).to have_css("#account_links button", text: "Log out")
  end
end

RSpec.configure do |config|
  config.include LoginSystemSteps, type: :system
  config.include LoginSteps, type: :request
  config.include LoginSteps, type: :system
  config.include LoginRequests, type: :request
  config.before { ActionMailer::Base.deliveries.clear }
end
