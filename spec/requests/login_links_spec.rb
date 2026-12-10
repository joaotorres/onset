require "rails_helper"

# SPEC, Accounts, Login and Codes and limits (The login link), Screens (Login link page); jt-playbook AUTH.md,
# Login link beside the code.
RSpec.describe "Login link", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:expired_words) { "This login link has expired or was already used." }

  def link_path = emailed_link_path

  def box = doc.at_css("[role=alert]")&.text&.strip

  def log_in_button = doc.at_css("form[action='#{link_path}'][method=post] button[type=submit]")

  def expect_dead_page(status)
    expect(response).to have_http_status(status)
    expect(doc.at_css("h1").text).to eq("Log in to Onset")
    expect(box).to eq(expired_words)
    expect(doc.at_css("a[href='#{login_path}']").text.strip).to eq("Get a new code")
    expect(doc.at_css("main").text).not_to include("@")
    expect(doc.at_css("main button[type=submit]")).to be_nil
    expect(Session.count).to eq(0)
  end

  def dead_page_for(path)
    get path
    expect_dead_page(response.status)
    response.body
  end

  describe "GET /login/link/:token" do
    before { request_code(return_to: "/how-to-play") }

    it "shows the heading, the email and Log in, and signs nobody in" do
      get link_path
      expect(response).to have_http_status(:ok)
      expect(doc.at_css("h1").text).to eq("Log in to Onset")
      expect(doc.at_css("main").text.squish).to include("as ada@example.com")
      expect(log_in_button.text.strip).to eq("Log in")
      expect(box).to be_nil
      expect(Session.count).to eq(0)
      expect(User.count).to eq(0)
      expect(cookies[:session_id]).to be_nil
    end

    it "can be opened any number of times and leaves the code usable" do
      3.times { get link_path }
      expect(LoginCode.sole.used_at).to be_nil
      try_code(emailed_code)
      expect(Session.count).to eq(1)
    end

    it "sits in the form page shell, noindex, with no referrer and nothing cached" do
      get link_path
      expect(doc.at_css("main nav a[href='#{root_path}']").text).to eq("Onset")
      expect(doc.at_css("main nav button[aria-label=Settings]")).to be_present
      expect(doc.at_css("footer.byline-footer a.byline")).to be_present
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Referrer-Policy"]).to eq("no-referrer")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "sends a browser already logged in on to /" do
      try_code(emailed_code)
      get link_path
      expect(response).to redirect_to("/")
    end
  end

  describe "POST /login/link/:token" do
    it "logs this browser in, creating the account for a new email, and lands on the return address" do
      request_code("  Ada@Example.COM ", return_to: "/how-to-play?game=ABCDEF")
      expect { post link_path }.to change(User, :count).by(1)
      expect(User.sole.email_address).to eq("ada@example.com")
      expect(Session.sole.user).to eq(User.sole)
      expect(response).to redirect_to(edit_account_path(return_to: "/how-to-play?game=ABCDEF"))
      expect(LoginCode.sole.used_at).to be_present
    end

    it "logs in the account an email already has, on to the return address once it has a name" do
      user = User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      request_code
      expect { post link_path }.not_to change(User, :count)
      expect(Session.sole.user).to eq(user)
      expect(response).to redirect_to("/")
    end

    it "works from a browser other than the one that asked for the code" do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      request_code
      path = link_path
      other = open_session
      other.post path
      expect(other.response.location).to eq("http://www.example.com/")
      expect(Session.count).to eq(1)
    end

    it "sets the known-browser cookie as a code login does" do
      request_code
      post link_path
      jar = ActionDispatch::Cookies::CookieJar.build(request, cookies.to_hash)
      expect(jar.encrypted[:known_browser]).to include("email" => "ada@example.com")
      expect(jar.encrypted[:known_browser]["id"]).to match(/\A\h{32,}\z/)
    end

    it "goes to / for a return address that is not a path on Onset" do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      request_code(return_to: "//evil.example")
      post link_path
      expect(response).to redirect_to("/")
    end

    it "sends logged_in once with method link, saying whether the account is new" do
      request_code
      follow_redirect!
      post link_path
      follow_redirect!
      expect(tracked_events).to eq([["logged_in", {"method" => "link", "new_account" => true}]])
      get root_path
      expect(tracked_events).to eq([])

      post logout_path
      request_code
      follow_redirect!
      post link_path
      follow_redirect!
      expect(tracked_events).to eq([["logged_in", {"method" => "link", "new_account" => false}]])
    end

    it "ends the email in progress" do
      request_code
      post link_path
      post logout_path
      get login_code_path
      expect(response).to redirect_to(login_path)
    end
  end

  describe "a link that no longer works" do
    it "fails as used on a second press, and for the code typed afterwards" do
      request_code
      path = link_path
      post path
      expect(Session.count).to eq(1)
      post logout_path

      post path
      expect_dead_page(response.status)
      get path
      expect_dead_page(response.status)
      expect(Session.count).to eq(0)

      request_code
      try_code(emailed_code)
      expect(Session.count).to eq(1)
    end

    it "fails the code typed after the link was used" do
      request_code
      code = emailed_code
      open_session.post link_path
      expect(Session.count).to eq(1)
      try_code(code)
      expect(Session.count).to eq(1)
      expect(doc.at_css("#login_code_error").text).to eq("That code didn't work. Check it, or get a new one.")
    end

    it "fails the link after the code was used" do
      request_code
      path = link_path
      try_code(emailed_code)
      post logout_path
      post path
      expect_dead_page(response.status)
    end

    it "is replaced by a newer code request for the email" do
      request_code
      old = link_path
      request_code
      get old
      expect_dead_page(response.status)
      post old
      expect_dead_page(response.status)
      post link_path
      expect(Session.count).to eq(1)
    end

    it "expires with its code, after 10 minutes" do
      request_code
      path = link_path
      travel 9.minutes
      get path
      expect(response).to have_http_status(:ok)
      travel 1.minute + 1.second
      get path
      expect_dead_page(response.status)
      post path
      expect_dead_page(response.status)
    end

    it "reads the same for an unknown token as for an expired, used or replaced one" do
      request_code
      used = link_path
      post used
      post logout_path
      request_code
      replaced = link_path
      request_code
      request_code
      expired = link_path
      travel 11.minutes
      get root_path # sends the events waiting in the flash, which no dead page carries

      pages = [used, replaced, expired, "/login/link/#{"x" * 43}", "/login/link/short"].map { |path| dead_page_for(path) }
      expect(pages.map { |html| html.gsub(/authenticity_token" value="[^"]*"|csrf-token" content="[^"]*"|nonce="[^"]*"/, "") }.uniq.size).to eq(1)
    end

    it "gives an unknown token the same status on POST as GET" do
      post "/login/link/#{"x" * 43}"
      expect_dead_page(response.status)
      status = response.status
      get "/login/link/#{"x" * 43}"
      expect(response.status).to eq(status)
    end
  end

  describe "the token" do
    it "is in the database only as a digest" do
      request_code
      token = link_path.split("/").last
      expect(token.length).to be >= 40
      row = LoginCode.sole
      expect(row.link_token_digest).to be_present
      expect(row.link_token_digest).not_to include(token)
      expect(row.attributes.values.map(&:to_s)).not_to include(token)
    end

    it "is different for every code" do
      request_code
      first = link_path
      request_code
      expect(link_path).not_to eq(first)
    end
  end

  describe "the wrong-code waits" do
    def lock_email(email)
      freeze_time
      10.times { Login.try_code(email: email, code: "000000", ip: "203.0.113.1", browser: nil) }
    end

    it "still log in by the link, and the login clears the wait" do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      request_code
      path = link_path
      lock_email("ada@example.com")
      travel 1.second
      try_code(wrong_code)
      expect(doc.at_css("#login_code_error").text).to match(/\ATry again in \d+ minute/)

      post path
      expect(response).to redirect_to("/")
      expect(Session.count).to eq(1)
      expect(LoginFailure.find_by!(key_digest: LoginKey.email("ada@example.com")).count).to eq(0)
    end

    it "do not grow by a failed link" do
      lock_email("ada@example.com")
      before = LoginFailure.find_by!(key_digest: LoginKey.email("ada@example.com")).count
      post "/login/link/#{"x" * 43}"
      expect(LoginFailure.find_by!(key_digest: LoginKey.email("ada@example.com")).count).to eq(before)
    end

    it "clear the known browser's own failures too" do
      request_code
      post link_path
      post logout_path
      id = ActionDispatch::Cookies::CookieJar.build(request, cookies.to_hash).encrypted[:known_browser]["id"]
      own = LoginKey.browser("ada@example.com", id)
      3.times { Login.try_code(email: "ada@example.com", code: "000000", ip: "203.0.113.1", browser: id) }
      expect(LoginFailure.find_by!(key_digest: own).count).to eq(3)

      request_code
      post link_path
      expect(LoginFailure.find_by!(key_digest: own).count).to eq(0)
    end
  end

  describe "the per-IP try limit" do
    before { User.create!(email_address: "ada@example.com", last_player_name: "Ada") }

    it "refuses the POST over the limit with the wait, logging nobody in and keeping the link" do
      freeze_time
      30.times { |i| Login.try_code(email: "user#{i}@example.com", code: "000000", ip: "127.0.0.1", browser: nil) }
      travel 4.minutes
      request_code
      path = link_path
      post path
      expect(response).to have_http_status(:unprocessable_content)
      expect(box).to eq("Try again in 6 minutes")
      expect(doc.at_css("main").text.squish).to include("as ada@example.com")
      expect(Session.count).to eq(0)
      expect(LoginCode.sole.used_at).to be_nil

      travel 6.minutes + 1.second
      post path
      expect(response).to redirect_to("/")
    end

    it "counts a POST of an unknown token, so a script trying tokens is bounded" do
      freeze_time
      30.times { |i| post "/login/link/guess#{i}" }
      request_code
      post link_path
      expect(response).to have_http_status(:unprocessable_content)
      expect(box).to match(/\ATry again in \d+ minutes?\z/)
    end

    it "does not count a GET" do
      freeze_time
      request_code
      40.times { get link_path }
      post link_path
      expect(response).to redirect_to("/")
    end

    it "does not count another address" do
      request_code
      path = link_path
      freeze_time
      30.times { |i| Login.try_code(email: "user#{i}@example.com", code: "000000", ip: "203.0.113.5", browser: nil) }
      post path
      expect(response).to redirect_to("/")
    end
  end

  describe "telemetry" do
    it "declares the link's path in redact_paths" do
      expect(Rails.application.config.jt_telemetry.redact_paths).to include("/login/link/:token")
    end
  end
end
