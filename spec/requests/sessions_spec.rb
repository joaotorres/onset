require "rails_helper"

# SPEC, Accounts, Login (Sessions last 1 year from last use) and Where an account shows (Landing, Log out).
RSpec.describe "Sessions", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  def session_cookie_attrs = cookie_line("session_id").split(/;\s*/).drop(1).map(&:downcase)

  def session_cookie_expiry
    Time.httpdate(cookie_line("session_id").split(/;\s*/).find { |part| part.downcase.start_with?("expires=") }.split("=", 2).last)
  end

  def signed_session_id = ActionDispatch::Cookies::CookieJar.build(request, cookies.to_hash).signed[:session_id]

  def account_line = doc.at_css("#account_line")

  def guest_link = doc.at_css("#account_line a[href='#{login_path(return_to: root_path)}']")

  describe "the session cookie" do
    it "is signed, httponly and SameSite Lax, a year long" do
      log_in
      expect(session_cookie_attrs).to include("httponly", "samesite=lax", "path=/")
      expect(session_cookie_expiry).to be_within(1.minute).of(1.year.from_now)
      expect(cookies[:session_id]).not_to eq(Session.sole.id.to_s)
      expect(signed_session_id).to eq(Session.sole.id)
    end

    it "logs nobody in when it is not signed by Onset" do
      log_in
      cookies[:session_id] = Session.sole.id.to_s
      get root_path
      expect(guest_link).to be_present
    end

    it "records the browser's address and user agent with the session" do
      post login_path, params: {email: "ada@example.com"}
      post login_code_path, params: {login_code: emailed_code}, headers: {"User-Agent" => "Onset spec"}
      expect(Session.sole).to have_attributes(ip_address: "127.0.0.1", user_agent: "Onset spec")
    end
  end

  describe "a page a logged-in browser loads" do
    it "renews the cookie for a year and touches the sessions row" do
      log_in
      travel 30.days
      get how_to_play_path
      expect(session_cookie_expiry).to be_within(1.minute).of(1.year.from_now)
      expect(Session.sole.updated_at).to be_within(1.minute).of(Time.current)
    end

    it "keeps a session used within the year logged in" do
      log_in
      Session.sole.update_columns(updated_at: 1.year.ago + 1.hour)
      get root_path
      expect(account_line.text).to include("Logged in as ada@example.com")
    end

    it "no longer logs in a session unused for a year" do
      log_in
      Session.sole.update_columns(updated_at: 1.year.ago - 1.hour)
      get root_path
      expect(guest_link).to be_present
      expect(doc.text).not_to include("ada@example.com")
    end
  end

  describe "POST /logout" do
    it "ends the session and lands on /, where the account line is the guest link" do
      log_in
      post logout_path
      expect(response).to redirect_to("/")
      expect(Session.count).to eq(0)
      expect(User.count).to eq(1)
      follow_redirect!
      expect(guest_link.text.strip).to eq("Log in to keep your stats")
      expect(doc.text).not_to include("ada@example.com")
    end

    it "sends logged_out once, from the landing" do
      log_in
      follow_redirect!
      post logout_path
      follow_redirect!
      expect(tracked_events).to eq([["logged_out", {}]])
      get root_path
      expect(tracked_events).to eq([])
    end

    it "ends only this browser's session" do
      user = User.create!(email_address: "ada@example.com")
      other = user.sessions.create!
      log_in
      post logout_path
      expect(Session.sole).to eq(other)
    end

    it "lands on / with nothing to end, sending no event" do
      post logout_path
      expect(response).to redirect_to("/")
      follow_redirect!
      expect(tracked_events).to eq([])
    end
  end

  describe "the landing's account line" do
    it "is the guest link, under the actions card, for a guest" do
      get root_path
      expect(guest_link.text.strip).to eq("Log in to keep your stats")
      expect(account_line.css("form, button")).to be_empty
      expect(doc.at_css("section #account_line")).to be_present
    end

    it "shows the email on one line, cut with an ellipsis, the whole of it in the title, and Log out" do
      email = "#{"ada.augusta.king.lovelace" * 8}@correspondence.example.co.uk"
      log_in(email)
      get root_path
      line = account_line.at_css("p")
      expect(line.text.squish).to eq("Logged in as #{email}")
      expect(line["title"]).to eq(email)
      expect(line["class"].split).to include("truncate")
      button = account_line.at_css("form[action='#{logout_path}'][method=post] button[type=submit]")
      expect(button.text.strip).to eq("Log out")
      expect(guest_link).to be_nil
    end
  end

  describe "everywhere else" do
    let(:game) { Game.create! }

    it "shows nothing of the account" do
      log_in
      [how_to_play_path, game_path(game.code), join_game_players_path(game.code)].each do |path|
        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("ada@example.com"), path
        expect(doc.at_css("#account_line")).to be_nil, path
      end
    end
  end
end
