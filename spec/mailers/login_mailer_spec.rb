require "rails_helper"

# SPEC, Accounts, The email.
RSpec.describe LoginMailer do
  subject(:mail) { described_class.code("ada@example.com", "042917", "tok_en-123") }

  it "puts the code first in the subject" do
    expect(mail.subject).to eq("042917 is your Onset login code")
  end

  it "goes to the email typed, from MAIL_FROM" do
    expect(mail.to).to eq(["ada@example.com"])
    expect(mail[:from].value).to eq(Rails.configuration.x.mail_from)
  end

  it "is plain text only" do
    expect(mail.content_type).to start_with("text/plain")
    expect(mail).not_to be_multipart
  end

  it "says the code, how long it works and that it can be ignored" do
    expect(mail.body.to_s.lines.map(&:strip).reject(&:empty?)).to eq([
      "042917",
      "It works for 10 minutes.",
      "Or log in on this device: http://example.com/login/link/tok_en-123",
      "If you didn't ask for this, you can ignore this email."
    ])
  end
end
