require "rails_helper"

# SPEC, Accounts, Screens (Email step, The return address) and Codes and limits.
RSpec.describe "Login, email step", type: :request do
  def field = doc.at_css("input[name=email]")

  def error = doc.at_css("#email_error")&.text&.strip

  describe "GET /login" do
    before { get login_path }

    it "shows the heading, the sub-line, the Email field and Send code" do
      expect(response).to have_http_status(:ok)
      expect(doc.at_css("h1").text).to eq("Log in to Onset")
      expect(doc.at_css("main").text).to include("Keep your stats across games. Playing never needs an account.")
      expect(doc.at_css("label[for=#{field["id"]}]").text.strip).to eq("Email")
      expect(field["type"]).to eq("email")
      expect(field["autocomplete"]).to eq("email")
      expect(field["placeholder"]).to be_nil
      expect(doc.at_css("form[action='#{login_path}'][method=post] button[type=submit]").text.strip).to eq("Send code")
      expect(error).to be_nil
    end

    it "turns the browser's own email check off" do
      expect(doc.at_css("form[action='#{login_path}']")["novalidate"]).not_to be_nil
    end

    it "sits in the form page shell: the wordmark to the landing, the settings menu, the byline footer" do
      wordmark = doc.at_css("main nav a")
      expect(wordmark.text).to eq("Onset")
      expect(wordmark["href"]).to eq(root_path)
      expect(doc.at_css("main nav button[aria-label=Settings]")).to be_present
      expect(doc.at_css("main #settings_menu")).to be_present
      expect(doc.at_css("footer.byline-footer a.byline")).to be_present
      expect(doc.css("main nav a").size).to eq(1)
    end

    it "stays out of search results" do
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
    end
  end

  describe "POST /login" do
    it "asks for an email when it is blank" do
      request_code("  ")
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to eq("Enter your email.")
      expect(field["aria-invalid"]).to eq("true")
      expect(field["aria-describedby"]).to eq("email_error")
      expect(login_emails).to be_empty
    end

    it "says a malformed email does not look like one, and keeps it" do
      request_code("ada.lovelace")
      expect(response).to have_http_status(:unprocessable_content)
      expect(error).to eq("That doesn't look like an email.")
      expect(field["value"]).to eq("ada.lovelace")
      expect(login_emails).to be_empty
      expect(LoginCode.count).to eq(0)
    end

    it "sends one plain-text email with the code in its subject and opens the code step" do
      request_code(" Ada@Example.COM ")
      expect(response).to redirect_to(login_code_path)
      expect(login_emails.size).to eq(1)
      mail = login_emails.last
      expect(mail.to).to eq(["ada@example.com"])
      expect(mail.subject).to match(/\A\d{6} is your Onset login code\z/)
      expect(mail.content_type).to start_with("text/plain")

      follow_redirect!
      expect(doc.at_css("h1").text).to eq("Check your email")
      expect(doc.at_css("main").text).to include("ada@example.com")
    end

    it "stores only the code's digest, and no account yet" do
      request_code
      row = LoginCode.sole
      expect(row.email_address).to eq("ada@example.com")
      expect(row.attributes.values.map(&:to_s)).not_to include(emailed_code)
      expect(User.count).to eq(0)
    end

    it "sends login_code_requested from the code step, with nothing in it" do
      request_code
      follow_redirect!
      expect(tracked_events).to eq([["login_code_requested", {}]])
    end

    ["an email with no account", "an email with an account"].each_with_index do |whose, index|
      it "refuses a fourth code in 10 minutes for #{whose}, with the wait and the email kept" do
        User.create!(email_address: "ada@example.com") if index == 1
        3.times do
          request_code
          follow_redirect!
        end
        expect(login_emails.size).to eq(3)

        request_code
        expect(response).to have_http_status(:unprocessable_content)
        expect(error).to eq("Try again in 10 minutes")
        expect(field["value"]).to eq("ada@example.com")
        expect(field["aria-invalid"]).to eq("true")
        expect(login_emails.size).to eq(3)
        expect(tracked_events).to eq([])
      end
    end
  end

  describe "the return address" do
    it "is handed on by the form" do
      get login_path(return_to: "/how-to-play")
      expect(doc.at_css("form input[name=return_to]")["value"]).to eq("/how-to-play")
    end

    it "is stored with the code" do
      request_code(return_to: "/how-to-play?game=ABCDEF")
      expect(LoginCode.sole.return_to).to eq("/how-to-play?game=ABCDEF")
    end

    ["https://evil.example/", "//evil.example", "http://www.example.com/how-to-play", "/\\evil.example", "how-to-play", ""].each do |address|
      it "is / for #{address.inspect}" do
        request_code(return_to: address)
        expect(LoginCode.sole.return_to).to eq("/")
      end
    end
  end

  describe "Use a different email" do
    it "comes back to the email step with the email filled in and the return address kept" do
      request_code(return_to: "/how-to-play")
      get login_path(back: 1)
      expect(field["value"]).to eq("ada@example.com")
      expect(doc.at_css("form input[name=return_to]")["value"]).to eq("/how-to-play")
    end

    it "fills nothing in with no email in progress" do
      get login_path(back: 1)
      expect(field["value"]).to be_blank
    end
  end

  describe "a logged-in browser" do
    before { log_in }

    it "goes straight to its return address" do
      get login_path(return_to: "/how-to-play")
      expect(response).to redirect_to("/how-to-play")
    end

    it "goes to / with no return address, or one that is not a path on Onset" do
      [nil, "https://evil.example/", "//evil.example"].each do |address|
        get login_path(return_to: address)
        expect(response).to redirect_to("/")
      end
    end

    it "is sent no new code" do
      expect { request_code("grace@example.com") }.not_to change(login_emails, :size)
      expect(response).to redirect_to("/")
    end
  end
end
