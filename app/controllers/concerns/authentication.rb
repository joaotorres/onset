# Who is logged in (SPEC, Accounts, Login): Rails' authentication generator without its password parts. A
# signed, httponly, SameSite Lax cookie names a `sessions` row; both last a year from last use, renewed on
# each page a logged-in browser loads. Nothing here requires a login: every page and action stays open to a
# guest, and a controller that needs an account says so itself.
module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :resume_session
    helper_method :current_user
  end

  private

  def current_user = Current.user

  def resume_session
    session_id = cookies.signed[:session_id]
    return unless session_id

    Current.session = Session.active.find_by(id: session_id)
    return cookies.delete(:session_id) unless Current.session

    renew_session if request.get?
  end

  # A page load, never a game action: a tap in play writes no session row.
  def renew_session
    Current.session.touch
    write_session_cookie
  end

  # Logs the User in on this browser. As the generator has it, the Rails session is not reset, here or at
  # logout: it holds no login (the signed cookie does), and a reset would change the CSRF token under a
  # player screen open in another tab, whose every tap would then be refused (SPEC §5, 422).
  def start_new_session_for(user)
    Current.session = user.sessions.create!(ip_address: request.remote_ip, user_agent: request.user_agent.to_s.first(255))
    write_session_cookie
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
