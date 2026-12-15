require "rails_helper"

# SPEC, Accounts, Login (The known-browser cookie) and Codes and limits (Per email, Per IP address).
RSpec.describe "Known browsers and per-IP login limits", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:own_ip) { "127.0.0.1" }

  def known_browser = ActionDispatch::Cookies::CookieJar.build(request, cookies.to_hash).encrypted[:known_browser]

  def error = doc.at_css("#login_code_error, #email_error")&.text&.strip

  # Wrong tries from strangers: 13 of them, each once the wait before it has run out.
  def lock_email(email, ip: "203.0.113.1")
    freeze_time
    10.times { Login.try_code(email: email, code: "000000", ip: ip, browser: nil) }
    [1.minute, 5.minutes, 30.minutes].each do |wait|
      travel wait
      Login.try_code(email: email, code: "000000", ip: ip, browser: nil)
    end
  end

  describe "the known-browser cookie" do
    it "is set at login, encrypted, httponly and SameSite Lax, a year long, holding the email and a browser id" do
      log_in
      expect(cookie_attrs("known_browser")).to include("httponly", "samesite=lax", "path=/")
      expect(cookie_expiry("known_browser")).to be_within(1.minute).of(1.year.from_now)
      expect(cookies[:known_browser]).not_to include("ada@example.com")
      expect(known_browser).to include("email" => "ada@example.com")
      expect(known_browser["id"]).to match(/\A\h{32,}\z/)
    end

    it "is kept at logout" do
      log_in
      before = cookies[:known_browser]
      post logout_path
      expect(cookie_line("known_browser")).to be_nil
      expect(cookies[:known_browser]).to eq(before)
    end

    it "is set at every login, keeping the browser's id" do
      log_in
      id = known_browser["id"]
      post logout_path
      log_in("grace@example.com")
      expect(known_browser).to include("email" => "grace@example.com", "id" => id)
    end

    it "is renewed for a year on a page a logged-in browser loads, keeping its id" do
      log_in
      id = known_browser["id"]
      travel 30.days
      get how_to_play_path
      expect(cookie_expiry("known_browser")).to be_within(1.minute).of(1.year.from_now)
      expect(known_browser["id"]).to eq(id)
    end

    it "is renewed on a HEAD of the page too" do
      log_in
      travel 30.days
      head how_to_play_path
      expect(cookie_expiry("known_browser")).to be_within(1.minute).of(1.year.from_now)
    end

    it "is not written by the /clock fetch a page makes" do
      log_in
      travel 30.days
      get "/clock", headers: {"Accept" => "application/json"}
      expect(response).to have_http_status(:ok)
      expect(cookie_line("known_browser")).to be_nil
    end

    it "is not written by a POST" do
      log_in
      travel 30.days
      post "/display_preferences", params: {theme: "dark"}
      expect(response).to have_http_status(:no_content)
      expect(cookie_line("known_browser")).to be_nil
    end

    it "is set on the next page for a browser logged in before it existed" do
      log_in
      cookies.delete(:known_browser)
      get root_path
      expect(known_browser).to include("email" => "ada@example.com")
      expect(cookie_attrs("known_browser")).to include("httponly", "samesite=lax")
    end

    it "is not set for a guest's page" do
      get root_path
      expect(cookie_line("known_browser")).to be_nil
    end
  end

  describe "a known browser's own counts" do
    it "still gets a code and logs in while the shared count for its email waits" do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      log_in
      post logout_path
      lock_email("ada@example.com")
      stranger = open_session
      stranger.post login_path, params: {email: "ada@example.com"}, env: {"REMOTE_ADDR" => "203.0.113.9"}
      stranger.post login_code_path, params: {login_code: wrong_code}, env: {"REMOTE_ADDR" => "203.0.113.9"}
      expect(Nokogiri::HTML(stranger.response.body).at_css("#login_code_error")&.text).to eq("Try again in 60 minutes")

      request_code
      follow_redirect!
      try_code(emailed_code)
      expect(response).to redirect_to("/")
      expect(Session.count).to eq(1)
    end

    it "starts its own waits at the same numbers, without adding to the shared count" do
      log_in
      post logout_path
      request_code
      follow_redirect!
      10.times { try_code(wrong_code) }
      try_code(wrong_code)
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to eq("Try again in 1 minute")
      expect(LoginFailure.find_by!(key_digest: LoginKey.email("ada@example.com")).failed_count).to eq(0)
    end

    it "gives a known browser for another email no benefit" do
      log_in("grace@example.com")
      post logout_path
      lock_email("ada@example.com")
      3.times { Login.request_code(email: "ada@example.com", return_to: "/", ip: "203.0.113.2", browser: nil) }
      request_code("ada@example.com")
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to match(/\ATry again in \d+ minutes?\z/)
      expect(login_emails.size).to eq(1)
    end
  end

  describe "per IP address" do
    it "refuses an eleventh code sent from one address, across emails, on the email step with the email kept" do
      freeze_time
      10.times { |i| Login.request_code(email: "user#{i}@example.com", return_to: "/", ip: own_ip, browser: nil) }
      travel 3.minutes
      request_code("another@example.com")
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to eq("Try again in 7 minutes")
      expect(doc.at_css("input[name=email]")["value"]).to eq("another@example.com")
      expect(login_emails).to be_empty
    end

    it "does not count codes sent from another address" do
      10.times { |i| Login.request_code(email: "user#{i}@example.com", return_to: "/", ip: "203.0.113.7", browser: nil) }
      request_code("another@example.com")
      expect(response).to redirect_to(login_code_path)
    end

    it "refuses a thirty-first code try, on the code step, unchecked and not counted against the code" do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      freeze_time
      30.times { |i| Login.try_code(email: "user#{i}@example.com", code: "000000", ip: own_ip, browser: nil) }
      travel 5.minutes
      request_code
      try_code(emailed_code)
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to eq("Try again in 5 minutes")
      expect(doc.at_css("input[name=login_code]")["value"]).to eq(emailed_code)
      expect(LoginCode.sole.tries).to eq(0)
      expect(Session.count).to eq(0)

      travel 5.minutes + 1.second
      try_code(emailed_code)
      expect(response).to redirect_to("/")
    end

    it "reads the same for an email with an account and one without" do
      User.create!(email_address: "ada@example.com")
      10.times { |i| Login.request_code(email: "user#{i}@example.com", return_to: "/", ip: own_ip, browser: nil) }
      request_code("ada@example.com")
      with_account = error
      request_code("nobody@example.com")
      expect(error).to eq(with_account)
    end
  end
end
