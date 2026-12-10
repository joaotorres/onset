require "rails_helper"

# SPEC, Accounts, Screens (Code step) and Codes and limits.
RSpec.describe "Login, code step", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  def field = doc.at_css("input[name=login_code]")

  def error = doc.at_css("#login_code_error")&.text&.strip

  describe "GET /login/code" do
    it "sends a browser with no email in progress to the email step" do
      get login_code_path
      expect(response).to redirect_to(login_path)
    end

    it "sends an email in progress for over 10 minutes to the email step" do
      request_code
      travel 10.minutes + 1.second
      get login_code_path
      expect(response).to redirect_to(login_path)
    end

    it "shows the email, the Login code field, Log in and Use a different email" do
      request_code
      travel 9.minutes
      get login_code_path
      expect(response).to have_http_status(:ok)
      expect(doc.at_css("h1").text).to eq("Check your email")
      expect(doc.at_css("main").text.squish).to include("We sent a code to ada@example.com. It works for 10 minutes. You can also tap the link in the email.")
      expect(doc.at_css("label[for=#{field["id"]}]").text.strip).to eq("Login code")
      expect(field.to_h).to include("inputmode" => "numeric", "autocomplete" => "one-time-code", "maxlength" => "6")
      expect(field["placeholder"]).to be_nil
      expect(doc.at_css("form[action='#{login_code_path}'][method=post] button[type=submit]").text.strip).to eq("Log in")
      expect(doc.at_css("a[href='#{login_path(back: 1)}']").text.strip).to eq("Use a different email")
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
    end

    it "never submits the field by itself" do
      request_code
      get login_code_path
      form = doc.at_css("form[action='#{login_code_path}']")
      expect(form.to_html).not_to match(/data-controller|data-action/)
    end

    it "sits in the form page shell" do
      request_code
      get login_code_path
      expect(doc.at_css("main nav a[href='#{root_path}']").text).to eq("Onset")
      expect(doc.at_css("main nav button[aria-label=Settings]")).to be_present
      expect(doc.at_css("footer.byline-footer a.byline")).to be_present
    end
  end

  describe "the right code" do
    it "creates the account for a new email, trimmed and lowercased, logs in and asks for its name" do
      request_code("  Ada@Example.COM ")
      expect { try_code(emailed_code) }.to change(User, :count).by(1)
      expect(User.sole.email_address).to eq("ada@example.com")
      expect(Session.sole.user).to eq(User.sole)
      expect(response).to redirect_to(edit_account_path(return_to: "/"))
      follow_redirect!
      expect(doc.at_css("h1").text).to eq("Your name and colors")
    end

    it "goes straight to the return address for an account that has a name" do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      log_in
      expect(response).to redirect_to("/")
      follow_redirect!
      expect(doc.css("#account_links a, #account_links button").map(&:text)).to eq(["Your stats", "Log out"])
    end

    it "logs in the account an email already has" do
      user = User.create!(email_address: "ada@example.com")
      expect { log_in("ADA@example.com") }.not_to change(User, :count)
      expect(Session.sole.user).to eq(user)
    end

    it "takes spaces around and inside the typed code" do
      request_code
      try_code(" #{emailed_code[0, 3]} #{emailed_code[3, 3]} ")
      expect(Session.count).to eq(1)
    end

    it "goes to the return address stored with the code, through the name page for an account with no name" do
      log_in(return_to: "/how-to-play?game=ABCDEF")
      expect(response).to redirect_to(edit_account_path(return_to: "/how-to-play?game=ABCDEF"))

      reset!
      User.find_by!(email_address: "ada@example.com").update!(last_player_name: "Ada")
      log_in(return_to: "/how-to-play?game=ABCDEF")
      expect(response).to redirect_to("/how-to-play?game=ABCDEF")
    end

    ["https://evil.example/", "//evil.example", "http://www.example.com/how-to-play"].each do |address|
      it "goes to / for the return address #{address}" do
        User.create!(email_address: "ada@example.com", last_player_name: "Ada")
        log_in(return_to: address)
        expect(response).to redirect_to("/")
      end
    end

    it "sends logged_in once, from the page it lands on, saying whether the account is new" do
      log_in
      follow_redirect!
      expect(tracked_events).to eq([["logged_in", {"method" => "code", "new_account" => true}]])
      get root_path
      expect(tracked_events).to eq([])

      post logout_path
      log_in
      follow_redirect!
      expect(tracked_events).to eq([["logged_in", {"method" => "code", "new_account" => false}]])
    end

    it "ends the email in progress" do
      log_in
      post logout_path
      get login_code_path
      expect(response).to redirect_to(login_path)
    end

    it "sends a browser already logged in on to /" do
      log_in
      get login_code_path
      expect(response).to redirect_to("/")
    end
  end

  describe "a code that fails" do
    def expect_failed(typed)
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to eq("That code didn't work. Check it, or get a new one.")
      expect(field["value"]).to eq(typed)
      expect(field["aria-invalid"]).to eq("true")
      expect(field["aria-describedby"]).to eq("login_code_error")
      expect(Session.count).to eq(0)
    end

    it "says so for a wrong code, keeping what was typed" do
      request_code
      typed = wrong_code
      try_code(typed)
      expect_failed(typed)
    end

    it "says the same for a replaced code" do
      request_code
      first = emailed_code
      request_code
      skip "the two codes happen to match" if first == emailed_code
      try_code(first)
      expect_failed(first)
    end

    it "says the same for a code out of tries" do
      request_code
      5.times { try_code(wrong_code) }
      try_code(emailed_code)
      expect_failed(emailed_code)
    end
  end

  describe "the wait after wrong codes" do
    before do
      freeze_time
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      request_code
      10.times { try_code(wrong_code) }
    end

    it "shows the wait, with the typed code kept, and neither checks nor counts the try" do
      request_code
      code = emailed_code
      try_code(code)
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to eq("Try again in 1 minute")
      expect(field["value"]).to eq(code)
      expect(Session.count).to eq(0)
      expect(LoginFailure.find_by!(key_digest: LoginKey.email("ada@example.com")).failed_count).to eq(10)
      expect(LoginCode.order(:id).last.tries).to eq(0)

      travel 1.minute
      try_code(code)
      expect(response).to redirect_to("/")
    end

    it "grows to 5 minutes after one more failure" do
      travel 1.minute
      try_code(wrong_code)
      try_code(wrong_code)
      expect(error).to eq("Try again in 5 minutes")
    end
  end

  describe "what the logs keep" do
    it "holds neither the email nor the code at production's log level" do
      log = StringIO.new
      logger = ActiveSupport::Logger.new(log, level: :info)
      Rails.logger.broadcast_to(logger)
      request_code("ada@example.com")
      code = emailed_code
      try_code(wrong_code)
      try_code(code)
      follow_redirect!
      post logout_path

      expect(log.string).to include("POST \"/login/code\"")
      expect(log.string).not_to include("ada@example.com")
      expect(log.string).not_to include(code)
    ensure
      Rails.logger.stop_broadcasting_to(logger)
    end
  end
end
