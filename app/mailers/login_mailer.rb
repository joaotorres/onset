# The login code (SPEC, Accounts, The email): plain text, the code first in the subject so it shows in the
# phone's notification.
class LoginMailer < ApplicationMailer
  def code(email, code)
    @code = code
    mail to: email, subject: "#{code} is your Onset login code"
  end
end
