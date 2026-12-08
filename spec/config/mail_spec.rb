require "rails_helper"

# SPEC, Accounts, Mail and §13; jt-playbook MAIL.md, New app.
RSpec.describe "Mail settings" do
  describe "MAIL_FROM" do
    let(:from) { "Onset <no-reply-onset@mail.joaotorr.es>" }

    it "is taken whole" do
      expect(MailFrom.resolve({"MAIL_FROM" => from}, production: true)).to eq(from)
    end

    it "stops production booting when it is missing or blank" do
      expect { MailFrom.resolve({}, production: true) }.to raise_error(KeyError, /MAIL_FROM/)
      expect { MailFrom.resolve({"MAIL_FROM" => " "}, production: true) }.to raise_error(KeyError, /MAIL_FROM/)
    end

    it "lets the image build compile assets without it" do
      expect(MailFrom.resolve({"SECRET_KEY_BASE_DUMMY" => "1"}, production: true)).to eq("Onset <no-reply@localhost>")
    end

    it "falls back to a local address in development and test" do
      expect(MailFrom.resolve({}, production: false)).to eq("Onset <no-reply@localhost>")
      expect(Rails.configuration.x.mail_from).to eq(MailFrom.resolve(ENV, production: false))
    end
  end

  describe "production" do
    let(:deploy) { Rails.root.join("config/deploy.yml").read }
    let(:secrets) { Rails.root.join(".kamal/secrets").read }
    let(:smtp) { %w[MAILTRAP_SMTP_HOST MAILTRAP_SMTP_PORT MAILTRAP_SMTP_USERNAME MAILTRAP_SMTP_PASSWORD] }

    it "sets MAIL_FROM in the clear and the four SMTP settings as secrets" do
      expect(deploy).to include("MAIL_FROM: Onset <no-reply-onset@mail.joaotorr.es>")
      smtp.each { |name| expect(deploy).to match(/^    - #{name}$/) }
    end

    it "reads each SMTP setting from its Keychain item, storing no value" do
      smtp.each do |name|
        item = "onset-#{name.downcase.tr("_", "-")}"
        expect(secrets).to include("#{name}=$(security find-generic-password -w -s #{item})")
      end
    end

    it "names the four Keychain items and the one-time mail check in the runbook" do
      runbook = Rails.root.join("docs/deploy.md").read
      smtp.each { |name| expect(runbook).to include("onset-#{name.downcase.tr("_", "-")}") }
      expect(runbook).to include("d=mail.joaotorr.es")
    end

    it "delivers by SMTP, with links on onset.joaotorr.es" do
      production = Rails.root.join("config/environments/production.rb").read
      expect(production).to include("config.action_mailer.delivery_method = :smtp")
      expect(production).to include('config.action_mailer.default_url_options = {host: "onset.joaotorr.es", protocol: "https"}')
    end
  end
end
