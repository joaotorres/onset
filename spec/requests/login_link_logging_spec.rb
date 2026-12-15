require "rails_helper"

# SPEC Shared: 17. Telemetry, Privacy (the login link's token stays out of the logs); AUTH.md, Login link.
# The mail body, with the link, is logged at debug in test only (production logs at info), so each example
# captures the log after the code was requested and only around the request under test.
RSpec.describe "Login link token in the logs", type: :request do
  def started_lines(output) = output.lines.grep(/Started /)

  def token_of(path) = path.delete_prefix("/login/link/")

  # A path with repeated slashes, sent as a browser sends it: in a request spec a path starting `//` would
  # parse as a host, so the path goes in the Rack env.
  def mangled(verb, path)
    public_send(verb, "/login", env: {"PATH_INFO" => path, "REQUEST_URI" => path})
  end

  describe "a live link" do
    before { request_code }

    it "logs a GET with the token filtered" do
      path = emailed_link_path
      output = capture_log { get path }
      expect(started_lines(output).last).to include(%(Started GET "/login/link/[FILTERED]"))
      expect(output).not_to include(token_of(path))
    end

    it "logs a POST with the token filtered" do
      path = emailed_link_path
      output = capture_log { post path }
      expect(started_lines(output).last).to include(%(Started POST "/login/link/[FILTERED]"))
      expect(output).not_to include(token_of(path))
    end

    it "keeps a query string, filtered, after the redacted path" do
      path = emailed_link_path
      output = capture_log { get "#{path}?token=abc&other=1" }
      line = started_lines(output).last
      expect(line).to include("/login/link/[FILTERED]?")
      expect(line).to include("other=1")
      expect(line).not_to include("token=abc")
      expect(output).not_to include(token_of(path))
    end

    {
      "before login" => ->(token) { "//login/link/#{token}" },
      "before the token" => ->(token) { "/login/link//#{token}" },
      "between login and link" => ->(token) { "/login//link/#{token}" }
    }.each do |where, mangle|
      %i[get post].each do |verb|
        it "filters the token of a #{verb.to_s.upcase} whose path repeats the slash #{where}" do
          token = token_of(emailed_link_path)
          output = capture_log { mangled(verb, mangle.call(token)) }
          expect(response).not_to have_http_status(:not_found)
          expect(started_lines(output).size).to eq(1)
          expect(started_lines(output).last).to include(%(Started #{verb.to_s.upcase} "/login/link/[FILTERED]"))
          expect(output).not_to include(token)
        end
      end
    end
  end

  describe "a dead or unknown token" do
    it "redacts a GET and a POST" do
      output = capture_log do
        get "/login/link/not-a-real-token-1234"
        post "/login/link/not-a-real-token-1234"
      end
      expect(started_lines(output).size).to eq(2)
      expect(started_lines(output)).to all(include(%("/login/link/[FILTERED]")))
      expect(output).not_to include("not-a-real-token-1234")
    end
  end

  it "logs other paths unchanged" do
    game = Game.create!
    output = capture_log do
      get "/login"
      post "/login/code", params: {email: "ada@example.com"}
      get "/games/#{game.code}"
    end
    expect(started_lines(output)[0]).to include(%(Started GET "/login"))
    expect(started_lines(output)[1]).to include(%(Started POST "/login/code"))
    expect(started_lines(output)[2]).to include(%(Started GET "/games/#{game.code}"))
  end
end
