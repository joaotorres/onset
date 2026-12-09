require "rails_helper"

# SPEC Shared: 13. Deployment; Shared: 17. Telemetry, Privacy.
RSpec.describe "config/deploy.yml" do
  let(:config) { YAML.safe_load(ERB.new(Rails.root.join("config/deploy.yml").read).result) }

  it "turns off Thruster's request log, which prints the login link token" do
    expect(config.dig("env", "clear", "LOG_REQUESTS")).to eq(false)
  end
end
