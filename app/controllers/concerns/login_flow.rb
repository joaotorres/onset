# What the login steps share (SPEC, Accounts, Screens): the email in progress, kept in the Rails session for
# 10 minutes with its return address, the way on for a browser already logged in, and the wait's words.
module LoginFlow
  extend ActiveSupport::Concern

  EMAIL_IN_PROGRESS_LASTS = 10.minutes

  included do
    helper_method :login_email
  end

  private

  # A logged-in browser has nothing to do on a login step: on to its return address.
  def send_logged_in_on
    redirect_to ReturnAddress.safe(params[:return_to]), status: :see_other if current_user
  end

  # Keys are strings, as the session's cookie hands them back.
  def hold_login_email(email, return_to)
    session[:login] = {"email" => email, "return_to" => return_to, "at" => Time.current.to_i}
  end

  def login_in_progress
    login = session[:login]
    login if login.is_a?(Hash) && login["at"].to_i > EMAIL_IN_PROGRESS_LASTS.ago.to_i
  end

  # The email the code step checks codes for, typed at the email step.
  def login_email = login_in_progress&.dig("email").presence

  def login_return_to = login_in_progress&.dig("return_to")

  # The code or the link was right: the email's account, made now when it has none, is logged in on this
  # browser, and the email in progress ends. `method` is "code" or "link", for `logged_in`.
  def log_in(email, return_to, method:)
    user = User.find_by(email_address: email)
    new_account = user.nil?
    user ||= User.create_or_find_by!(email_address: email)

    start_new_session_for(user)
    Player.claim_for(user, cookies.encrypted[:player_token])
    session.delete(:login)
    track_event "logged_in", method: method, new_account: new_account
    # A User with no name is asked for it first, and goes on to the return address from there.
    return_to = ReturnAddress.safe(return_to)
    return redirect_to edit_account_path(return_to: return_to), status: :see_other if user.last_player_name.blank?

    redirect_to return_to, status: :see_other
  end

  # The same words for any email and any limit (SPEC, Accounts, Codes and limits, Over a limit).
  def wait_text(minutes) = "Try again in #{helpers.pluralize(minutes, "minute")}"
end
