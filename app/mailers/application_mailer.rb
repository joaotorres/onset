class ApplicationMailer < ActionMailer::Base
  # The whole From address, from MAIL_FROM (jt-playbook MAIL.md).
  default from: -> { Rails.configuration.x.mail_from }
  layout "mailer"
end
