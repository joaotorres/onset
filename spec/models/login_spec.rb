require "rails_helper"

# SPEC, Accounts, Codes and limits; jt-playbook AUTH.md.
RSpec.describe Login do
  include ActiveSupport::Testing::TimeHelpers

  let(:email) { "ada@example.com" }

  def send_code(to = email, return_to: "/") = described_class.request_code(email: to, return_to: return_to)

  def try(code, to = email) = described_class.try_code(email: to, code: code)

  def other_than(code) = (code == "000000") ? "000001" : "000000"

  # A failed try needs no live code: every failed try for an email counts.
  def fail_times(count, to = email) = Array.new(count) { try("000000", to).status }

  def failures(to = email) = LoginFailure.find_by!(key_digest: LoginKey.email(to))

  describe "a code" do
    it "is 6 digits, kept only as a digest" do
      code = send_code.code
      expect(code).to match(/\A\d{6}\z/)
      row = LoginCode.sole
      expect(row.attributes.values.map(&:to_s)).not_to include(code)
      expect(row.code_digest).to be_present
      expect(row.link_token_digest).to be_nil
    end

    it "logs in once, handing back its return address" do
      code = send_code(return_to: "/how-to-play").code
      result = try(code)
      expect(result.status).to eq(:ok)
      expect(result.return_to).to eq("/how-to-play")
      expect(LoginCode.sole.used_at).to be_present
      expect(try(code).status).to eq(:invalid)
    end

    it "works for 10 minutes" do
      code = send_code.code
      travel 10.minutes - 1.second
      expect(try(code).status).to eq(:ok)
    end

    it "fails once 10 minutes old" do
      code = send_code.code
      travel 10.minutes + 1.second
      expect(try(code).status).to eq(:invalid)
    end

    it "takes 5 tries" do
      code = send_code.code
      expect(Array.new(4) { try(other_than(code)).status }).to all(eq(:invalid))
      expect(try(code).status).to eq(:ok)
    end

    it "fails after 5 wrong tries, the right code included" do
      code = send_code.code
      5.times { try(other_than(code)) }
      expect(try(code).status).to eq(:invalid)
      expect(LoginCode.sole.tries).to eq(5)
    end

    it "is replaced by a newer code for the same email" do
      first = send_code.code
      second = send_code.code
      expect(LoginCode.order(:id).first.replaced_at).to be_present
      expect(try(first).status).to eq(:invalid) unless first == second
      expect(try(second).status).to eq(:ok)
    end

    it "is not replaced by another email's code" do
      code = send_code.code
      send_code("grace@example.com")
      expect(try(code).status).to eq(:ok)
    end

    it "does not log in another email" do
      code = send_code.code
      send_code("grace@example.com")
      try(code, "grace@example.com")
      expect(LoginCode.where(email_address: email).sole.used_at).to be_nil
    end
  end

  describe "3 codes per email in 10 minutes" do
    it "refuses the fourth with the minutes left, rounded up" do
      freeze_time
      expect(Array.new(3) { send_code.status }).to all(eq(:sent))
      travel 2.minutes + 30.seconds
      refused = send_code
      expect(refused.status).to eq(:wait)
      expect(refused.code).to be_nil
      expect(refused.wait_minutes).to eq(8)
      expect(LoginCode.count).to eq(3)
    end

    it "does not count a refused request, and sends again once the first is 10 minutes old" do
      freeze_time
      3.times { send_code }
      5.times { send_code }
      travel 10.minutes + 1.second
      expect(send_code.status).to eq(:sent)
    end

    it "counts each email on its own, known or not" do
      User.create!(email_address: email)
      3.times { send_code }
      expect(send_code.status).to eq(:wait)
      expect(Array.new(3) { send_code("grace@example.com").status }).to all(eq(:sent))
      expect(send_code("grace@example.com").wait_minutes).to eq(send_code.wait_minutes)
    end

    it "keeps the email out of the counts' table" do
      send_code
      expect(LoginRequest.sole.key_digest).to eq(LoginKey.email(email))
      expect(LoginRequest.sole.key_digest).not_to include("ada")
    end
  end

  describe "the guess limit across codes" do
    before { freeze_time }

    it "asks no wait for the first 10 failures in a row" do
      expect(fail_times(10)).to all(eq(:invalid))
    end

    it "waits 1 minute after the 10th, then 5, 30 and 60 minutes, and 60 after each one more" do
      fail_times(10)
      [1, 5, 30, 60, 60].each do |minutes|
        waiting = try("000000")
        expect(waiting.status).to eq(:wait)
        expect(waiting.wait_minutes).to eq(minutes)
        travel minutes.minutes - 1.second
        expect(try("000000").status).to eq(:wait)
        travel 1.second
        expect(try("000000").status).to eq(:invalid)
      end
    end

    it "neither checks nor counts a try made during a wait" do
      fail_times(10)
      code = send_code.code
      expect(try(code).status).to eq(:wait)
      expect(try(other_than(code)).status).to eq(:wait)
      expect(failures.failed_count).to eq(10)
      expect(LoginCode.sole.tries).to eq(0)
      travel 1.minute
      expect(try(code).status).to eq(:ok)
    end

    it "counts failures across codes" do
      2.times do
        code = send_code.code
        5.times { try(other_than(code)) }
      end
      expect(try("000000").status).to eq(:wait)
    end

    it "is cleared by a login" do
      fail_times(9)
      expect(try(send_code.code).status).to eq(:ok)
      expect(fail_times(10)).to all(eq(:invalid))
    end

    it "reads as zero once the last failure is 24 hours old" do
      fail_times(13)
      travel 24.hours + 1.second
      expect(fail_times(10)).to all(eq(:invalid))
      expect(failures.failed_count).to eq(10)
    end

    it "counts each email on its own, known or not" do
      User.create!(email_address: email)
      fail_times(10)
      expect(try("000000").status).to eq(:wait)
      expect(fail_times(10, "grace@example.com")).to all(eq(:invalid))
      expect(try("000000", "grace@example.com").wait_minutes).to eq(1)
    end
  end
end
