require "rails_helper"

# SPEC §5, POST /display_preferences, and §8 Settings menu, "The year": the
# server answers a pick with each accepted cookie a year long.
RSpec.describe "Display preferences", type: :request do
  def set_cookie_lines = Array(response.headers["Set-Cookie"]).flat_map { |h| h.split("\n") }

  def cookie_line(name) = set_cookie_lines.find { |l| l.start_with?("#{name}=") }

  def post_prefs(body) = post("/display_preferences", params: body.to_json, headers: {"Content-Type" => "application/json"})

  def expect_year_long(name, value)
    parts = cookie_line(name).split(/;\s*/)
    expect(parts.first).to eq("#{name}=#{value}")
    attrs = parts.drop(1).map(&:downcase)
    expect(attrs).to include("path=/", "samesite=lax")
    expect(attrs).not_to include("httponly")
    expires = parts.find { |p| p.downcase.start_with?("expires=") }
    expect(Time.httpdate(expires.split("=", 2).last)).to be_within(1.minute).of(1.year.from_now)
  end

  def expect_deleted(name)
    parts = cookie_line(name).split(/;\s*/)
    expect(parts.first).to eq("#{name}=")
    expect(parts.map(&:downcase)).to include("path=/")
    expires = parts.find { |p| p.downcase.start_with?("expires=") }
    expect(Time.httpdate(expires.split("=", 2).last)).to be <= Time.current
  end

  it "sets both cookies a year long and answers 204" do
    post_prefs(theme: "light", card_colors: "colorblind")

    expect(response).to have_http_status(:no_content)
    expect_year_long("theme", "light")
    expect_year_long("card_colors", "colorblind")
  end

  it "deletes the cookie for classic and sets dark" do
    post_prefs(theme: "dark", card_colors: "classic")

    expect_year_long("theme", "dark")
    expect_deleted("card_colors")
  end

  it "deletes theme for device and sends nothing for the missing key" do
    post_prefs(theme: "device")

    expect(response).to have_http_status(:no_content)
    expect_deleted("theme")
    expect(cookie_line("card_colors")).to be_nil
  end

  it "leaves a cookie alone for a missing or unaccepted value" do
    [{}, {theme: "purple", card_colors: ""}, {theme: 1, card_colors: ["colorblind"]}, {theme: nil}].each do |body|
      post_prefs(body)

      expect(response).to have_http_status(:no_content)
      expect(set_cookie_lines).to be_empty, body.inspect
    end
  end

  it "answers a browser with no room, player or session the same" do
    post_prefs(theme: "dark")

    expect(response).to have_http_status(:no_content)
    expect(response.body).to be_empty
  end

  it "is noindex" do
    post_prefs(theme: "dark")

    expect(response.headers["X-Robots-Tag"]).to eq("noindex")
  end

  it "refuses a missing CSRF token with 422 and no cookie" do
    ActionController::Base.allow_forgery_protection = true
    post_prefs(theme: "dark")

    expect(response).to have_http_status(:unprocessable_content)
    expect(set_cookie_lines).to be_empty
  ensure
    ActionController::Base.allow_forgery_protection = false
  end

  describe "rate limit" do
    include_context "rate limits"

    it "answers the 121st request in a minute with 429, no body, no cookie" do
      120.times { post_prefs(theme: "dark") }
      expect(response).to have_http_status(:no_content)

      post_prefs(theme: "dark")

      expect(response).to have_http_status(:too_many_requests)
      expect(response.body).to be_empty
      expect(set_cookie_lines).to be_empty
    end
  end
end
