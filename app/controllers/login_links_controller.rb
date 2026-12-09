# The login link page, `/login/link/:token` (SPEC, Accounts, Screens, Login link page; jt-playbook AUTH.md,
# Login link beside the code). Opening it signs nobody in, so a mail scanner that opens the link cannot use it
# up: only the Log in button's POST does. Every link that no longer works reads the same, whether it expired,
# was used, was replaced or never existed.
class LoginLinksController < ApplicationController
  include LoginFlow

  before_action :send_logged_in_on
  before_action :keep_the_token_private

  def show
    @email = LoginCode.for_link(params[:token])&.email_address
    render_dead_link unless @email
  end

  def create
    result = Login.try_link(token: params[:token], ip: request.remote_ip) { |email| known_browser_id_for(email) }

    case result.status
    when :ok then log_in(result.email, result.return_to, method: "link")
    when :wait then refuse_for_wait(result)
    else render_dead_link
    end
  end

  private

  # The token is in the address: no referrer carries it to another site, and no cache keeps the page.
  def keep_the_token_private
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Cache-Control"] = "no-store"
  end

  # One page and one status for every dead link, with no email and no Log in.
  def render_dead_link
    render :dead, status: :gone
  end

  # Over the address's try limit: the link page again with the wait, the link still usable afterwards.
  def refuse_for_wait(result)
    @email = LoginCode.for_link(params[:token])&.email_address
    return render_dead_link unless @email

    @error = wait_text(result.wait_minutes)
    render :show, status: :unprocessable_content
  end
end
