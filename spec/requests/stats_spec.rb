require "rails_helper"

# SPEC, Accounts, Stats (What the page shows, Who sees it) and Where an account shows (Landing); DESIGN v16, Stats.
RSpec.describe "Stats", type: :request do
  let!(:ada) { User.create!(email_address: "ada@example.com", last_player_name: "Ada") }

  def result(user, **attrs)
    GameResult.create!({user: user, mode: "standard", player_count: 2, finished_at: Time.current}.merge(attrs))
  end

  def numbers = doc.css("dl > div").to_h { |tile| [tile.at_css("dt").text.strip, tile.at_css("dd").text.squish] }

  describe "logged out" do
    it "goes to the login page and returns to the stats after login" do
      get stats_path
      expect(response).to redirect_to(login_path(return_to: "/stats"))

      follow_redirect!
      expect(doc.at_css("input[name=return_to]")["value"]).to eq("/stats")
      post login_path, params: {email: "ada@example.com", return_to: "/stats"}
      follow_redirect!
      try_code(emailed_code)
      expect(response).to redirect_to("/stats")
    end
  end

  describe "logged in" do
    before { log_in }

    it "opens with a Back link to the landing in the 944px content box, not the form page box" do
      get stats_path
      back = doc.at_css("main nav a")
      expect(back.text).to eq("← Back")
      expect(back["href"]).to eq("/")
      expect(back["data-action"]).to be_nil
      expect(doc.at_css("main .max-w-\\[944px\\]")).to be_present
      expect(doc.at_css("main .max-w-md")).to be_nil
    end

    it "shows the heading, the whole email and Log out, noindex" do
      get stats_path
      expect(response).to have_http_status(:ok)
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(doc.at_css("h1").text).to eq("Your stats")
      expect(doc.at_css("main").text).to include("ada@example.com")
      expect(doc.at_css("form[action='#{logout_path}'] button").text).to eq("Log out")
    end

    it "shows the four numbers over every row" do
      result(ada, sets_found: 4, won: true, fastest_claim_ms: 3000)
      result(ada, sets_found: 3, tied: true, fastest_claim_ms: 2400)
      result(ada, sets_found: 2)
      get stats_path
      expect(numbers).to eq("Games played" => "3", "Sets found" => "9", "Win rate" => "33%", "Fastest claim" => "2.4 s")
    end

    it "rounds the win rate to a whole percent" do
      result(ada, won: true)
      result(ada)
      result(ada)
      get stats_path
      expect(numbers["Win rate"]).to eq("33%")
    end

    it "says None yet for the fastest claim with games but no correct Set" do
      result(ada)
      get stats_path
      expect(numbers).to include("Games played" => "1", "Sets found" => "0", "Win rate" => "0%", "Fastest claim" => "None yet")
    end

    it "shows the empty panel in place of the numbers with no rows" do
      get stats_path
      expect(doc.at_css("dl")).to be_nil
      expect(doc.at_css("main").text.squish).to include("No finished games yet. Your stats start with your next game.")
      expect(doc.at_css("form[action='#{logout_path}'] button")).to be_present
    end

    it "shows only the logged-in User's own rows" do
      bob = User.create!(email_address: "bob@example.com")
      result(bob, sets_found: 7, won: true, fastest_claim_ms: 1000)
      result(ada, sets_found: 1, fastest_claim_ms: 5000)
      get stats_path
      expect(numbers).to eq("Games played" => "1", "Sets found" => "1", "Win rate" => "0%", "Fastest claim" => "5.0 s")
    end

    it "adds Your stats beside Log out in the landing's account line" do
      get root_path
      link = doc.at_css("#account_line a")
      expect(link.text).to eq("Your stats")
      expect(link["href"]).to eq("/stats")
    end
  end

  it "shows a guest's landing no Your stats link" do
    get root_path
    expect(doc.css("#account_line a").map(&:text)).to eq(["Log in to keep your stats"])
  end
end
