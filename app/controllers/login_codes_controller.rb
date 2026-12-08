# The code step of login, `/login/code` (SPEC, Accounts, Screens, Code step).
class LoginCodesController < ApplicationController
  include LoginFlow

  # One message whether the code was wrong, replaced, expired or out of tries.
  FAILED = "That code didn't work. Check it, or get a new one.".freeze

  before_action :send_logged_in_on
  before_action :require_login_email

  def new
  end

  def create
    @code = params[:login_code].to_s.gsub(/\s/, "")
    result = Login.try_code(email: login_email, code: @code, ip: request.remote_ip, browser: known_browser_id_for(login_email))

    case result.status
    when :ok then log_in(result.return_to)
    when :wait then refuse(wait_text(result.wait_minutes))
    else refuse(FAILED)
    end
  end

  private

  def require_login_email
    redirect_to login_path, status: :see_other unless login_email
  end

  # The code was right: the email's account, made now and silently when it has none, is logged in.
  def log_in(return_to)
    email = login_email
    user = User.find_by(email_address: email)
    new_account = user.nil?
    user ||= User.create_or_find_by!(email_address: email)

    start_new_session_for(user)
    session.delete(:login)
    track_event "logged_in", method: "code", new_account: new_account
    redirect_to ReturnAddress.safe(return_to), status: :see_other
  end

  # The typed code stays in the field, for a failed code and a wait alike.
  def refuse(error)
    @error = error
    render :new, status: :unprocessable_content
  end
end
