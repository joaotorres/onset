require "rails_helper"

# SPEC §12, CleanupLoginRecordsJob.
RSpec.describe CleanupLoginRecordsJob do
  let(:user) { User.create!(email_address: "ada@example.com") }

  def code(expires_at) = LoginCode.create!(email_address: "ada@example.com", code_digest: SecureRandom.hex, expires_at: expires_at)

  def request(created_at) = LoginRequest.create!(key_digest: "k", kind: LoginRequest::CODE_SENT, created_at: created_at)

  def failure(last_failed_at) = LoginFailure.create!(key_digest: SecureRandom.hex, failed_count: 3, last_failed_at: last_failed_at)

  def session(updated_at) = user.sessions.create!.tap { |row| row.update_columns(updated_at: updated_at) }

  it "deletes expired codes and keeps live ones" do
    expired = code(1.second.ago)
    live = code(1.minute.from_now)
    described_class.perform_now
    expect(LoginCode.all).to contain_exactly(live)
    expect(LoginCode.exists?(expired.id)).to be(false)
  end

  it "deletes login requests older than 10 minutes" do
    request(10.minutes.ago - 1.second)
    recent = request(9.minutes.ago)
    described_class.perform_now
    expect(LoginRequest.all).to contain_exactly(recent)
  end

  it "deletes login failures 24 hours past their last failure" do
    failure(24.hours.ago - 1.second)
    recent = failure(23.hours.ago)
    described_class.perform_now
    expect(LoginFailure.all).to contain_exactly(recent)
  end

  it "deletes a failure count that never failed once it is a day old" do
    stale = LoginFailure.create!(key_digest: "stale")
    stale.update_columns(updated_at: 25.hours.ago)
    fresh = LoginFailure.create!(key_digest: "fresh")
    described_class.perform_now
    expect(LoginFailure.all).to contain_exactly(fresh)
  end

  it "deletes sessions unused for a year, never their account" do
    session(1.year.ago - 1.hour)
    used = session(1.year.ago + 1.hour)
    described_class.perform_now
    expect(Session.all).to contain_exactly(used)
    expect(User.all).to contain_exactly(user)
  end

  it "runs hourly in production" do
    recurring = YAML.load_file(Rails.root.join("config/recurring.yml"))
    expect(recurring.dig("production", "cleanup_login_records")).to eq("class" => "CleanupLoginRecordsJob", "schedule" => "every hour")
  end
end
