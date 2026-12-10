# The email step of login, `/login`, and log out (SPEC, Accounts). It answers the same for an email with an
# account and one without: the name and colors page comes only after the code or link, never here.
class LoginsController < ApplicationController
  include LoginFlow

  EMAIL_FORMAT = URI::MailTo::EMAIL_REGEXP
  EMAIL_MAX = 254

  before_action :send_logged_in_on, only: [:new, :create]

  # `back` is the code step's Use a different email: the email typed there is filled in again. It is read
  # from the session, never the URL, so no address ever holds an email.
  def new
    @email = login_email if params[:back]
    @return_to = ReturnAddress.safe(params[:return_to] || (login_return_to if params[:back]))
  end

  def create
    @email = params[:email].to_s
    @return_to = ReturnAddress.safe(params[:return_to])
    email = User.normalize_email(@email)
    return refuse("Enter your email.") if email.empty?
    return refuse("That doesn't look like an email.") unless email.length <= EMAIL_MAX && email.match?(EMAIL_FORMAT)

    result = Login.request_code(email: email, return_to: @return_to, ip: request.remote_ip, browser: known_browser_id_for(email))
    return refuse(wait_text(result.wait_minutes)) if result.status == :wait

    # Sent before the response, never queued: a queued mail would keep the code in the jobs table.
    LoginMailer.code(email, result.code, result.link_token).deliver_now
    hold_login_email(email, @return_to)
    track_event "login_code_requested"
    redirect_to login_code_path, status: :see_other
  end

  # Log out: ends this browser's session and lands on the landing.
  def destroy
    was_logged_in = current_user.present?
    terminate_session
    session.delete(:login)
    track_event "logged_out" if was_logged_in
    redirect_to root_path, status: :see_other
  end

  private

  def refuse(error)
    @error = error
    render :new, status: :unprocessable_content
  end
end
