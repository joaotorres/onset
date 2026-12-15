# Who is logged in (SPEC, Accounts, Login): Rails' authentication generator without its password parts. A
# signed, httponly, SameSite Lax cookie names a `sessions` row; both last a year from last use, renewed on
# each page load of a logged-in browser. Nothing here requires a login: every page and action stays open to a
# guest, and a controller that needs an account says so itself.
module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :resume_session
    helper_method :current_user
  end

  private

  def current_user = Current.user

  # The known-browser cookie's value (SPEC, Accounts, Login): `{"email", "id"}`, or nil for none.
  def known_browser
    value = cookies.encrypted[:known_browser]
    value if value.is_a?(Hash) && value["email"].present? && value["id"].present?
  end

  # The id of this browser when it is a known browser for the email, else nil: a cookie for another email
  # earns nothing.
  def known_browser_id_for(email)
    known_browser&.then { |cookie| cookie["id"] if cookie["email"] == email }
  end

  # Set at every login and renewed on each page load of a logged-in browser, for a year from then. The id stays
  # with the browser whatever the email, and is random on the first login.
  def write_known_browser_cookie(email)
    id = known_browser&.dig("id") || SecureRandom.hex(16)
    cookies.encrypted[:known_browser] = {value: {"email" => email, "id" => id}, expires: Session::LIFETIME.from_now, httponly: true, same_site: :lax}
  end

  def resume_session
    session_id = cookies.signed[:session_id]
    return unless session_id

    Current.session = Session.active.find_by(id: session_id)
    return cookies.delete(:session_id) unless Current.session

    renew_session if page_load?
  end

  # A page load (SPEC, Accounts, Login): a GET or HEAD that asks for an HTML page, a redirect answer included.
  # HEAD is named beside GET so no GET-only check treats it apart (Brakeman's VerbConfusion check).
  def page_load? = (request.get? || request.head?) && request.format.html?

  # On a page load only, never a request a page makes behind the scenes (the `/clock` fetches) nor a POST,
  # PATCH or DELETE: those resume the session and write neither the row nor a cookie, so a tap in play
  # writes no session row.
  def renew_session
    Current.session.touch
    write_session_cookie
    write_known_browser_cookie(Current.user.email_address)
  end

  # Logs the User in on this browser. As the generator has it, the Rails session is not reset, here or at
  # logout: it holds no login (the signed cookie does), and a reset would change the CSRF token under a
  # player screen open in another tab, whose every tap would then be refused (SPEC §5, 422).
  def start_new_session_for(user)
    Current.session = user.sessions.create!(ip_address: request.remote_ip, user_agent: request.user_agent.to_s.first(255))
    write_session_cookie
    write_known_browser_cookie(user.email_address)
  end

  def terminate_session
    Current.session&.destroy
    Current.session = nil
    cookies.delete(:session_id)
  end

  # Secure too in production, where force_ssl marks every cookie.
  def write_session_cookie
    cookies.signed[:session_id] = {value: Current.session.id, expires: Session::LIFETIME.from_now, httponly: true, same_site: :lax}
  end
end
