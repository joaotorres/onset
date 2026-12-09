# The login code (SPEC, Accounts, The email): plain text, the code first in the subject so it shows in the
# phone's notification.
class LoginMailer < ApplicationMailer
  def code(email, code, link_token)
    @code = code
    @link = login_link_url(link_token)
    mail to: email, subject: "#{code} is your Onset login code"
  end
end
