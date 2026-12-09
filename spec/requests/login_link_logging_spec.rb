require "rails_helper"

# SPEC Shared: 17. Telemetry, Privacy (the login link's token stays out of the logs); AUTH.md, Login link.
# The mail body, with the link, is logged at debug in test only (production logs at info), so each example
# captures the log after the code was requested and only around the request under test.
RSpec.describe "Login link token in the logs", type: :request do
  def capture
    log = StringIO.new
    sink = ActiveSupport::Logger.new(log)
    Rails.logger.broadcast_to(sink)
    yield
    log.string
  ensure
    Rails.logger.stop_broadcasting_to(sink)
  end

  def started_lines(output) = output.lines.grep(/Started /)

  describe "a live link" do
    before { request_code }

    it "logs a GET with the token filtered" do
      path = emailed_link_path
      output = capture { get path }
      expect(started_lines(output).last).to include(%(Started GET "/login/link/[FILTERED]"))
      expect(output).not_to include(path.delete_prefix("/login/link/"))
    end

    it "logs a POST with the token filtered" do
      path = emailed_link_path
      output = capture { post path }
      expect(started_lines(output).last).to include(%(Started POST "/login/link/[FILTERED]"))
      expect(output).not_to include(path.delete_prefix("/login/link/"))
    end

    it "keeps a query string filtered after the redacted path" do
      path = emailed_link_path
      output = capture { get "#{path}?token=abc&other=1" }
      line = started_lines(output).last
      expect(line).to include("/login/link/[FILTERED]?")
      expect(output).not_to include(path.delete_prefix("/login/link/"))
      expect(line).not_to include("token=abc")
    end
  end

  describe "a dead or unknown token" do
    it "redacts a GET and a POST" do
      output = capture do
        get "/login/link/not-a-real-token-1234"
        post "/login/link/not-a-real-token-1234"
      end
      expect(started_lines(output).size).to eq(2)
      expect(started_lines(output)).to all(include(%("/login/link/[FILTERED]")))
      expect(output).not_to include("not-a-real-token-1234")
    end
  end

  it "logs other paths unchanged" do
    output = capture do
      get "/login"
      post "/login/code", params: {email: "ada@example.com"}
    end
    expect(started_lines(output).first).to include(%(Started GET "/login"))
    expect(started_lines(output).last).to include(%(Started POST "/login/code"))
  end
end
