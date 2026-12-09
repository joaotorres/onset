require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
# require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
# require "action_mailbox/engine"
# require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

require_relative "mail_from"

module Onset
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # The From address, set whole (jt-playbook MAIL.md): production does not boot without it.
    config.x.mail_from = MailFrom.resolve(ENV, production: Rails.env.production?)

    # The login link's path carries a secret token: telemetry gets `/login/link/:token` (jt-telemetry README,
    # Secrets in paths; SPEC §17, Privacy).
    config.jt_telemetry.redact_paths = ["/login/link/:token"]

    # Mailtrap over SMTP, no provider gem (jt-playbook MAIL.md), one block for development and production so
    # they cannot drift. Production's values come from the deploy's secrets (.kamal/secrets), development's
    # from the shell's Sandbox exports.
    config.action_mailer.smtp_settings = {
      address: ENV["MAILTRAP_SMTP_HOST"],
      port: ENV.fetch("MAILTRAP_SMTP_PORT", 587).to_i,
      user_name: ENV["MAILTRAP_SMTP_USERNAME"],
      password: ENV["MAILTRAP_SMTP_PASSWORD"],
      authentication: :plain,
      enable_starttls_auto: true,
      open_timeout: 5,
      read_timeout: 10
    }
  end
end
