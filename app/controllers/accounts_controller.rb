# The logged-in User's own account (SPEC, Accounts, Deleting an account). Anyone else is sent to log in.
class AccountsController < ApplicationController
  EDIT_PATH = "/account/edit".freeze
  STATS_PATH = "/stats".freeze

  # The name and colors page (SPEC, Accounts, Name and colors). A guest logs in and comes back.
  def edit
    return redirect_to login_path(return_to: edit_account_path), status: :see_other unless current_user

    @return_to = save_return_address
    @name, @colors = prefill
    @name_errors = []
  end

  # Saves both or neither, tracks the save and goes on to the return address.
  def update
    return redirect_to login_path, status: :see_other unless current_user

    @return_to = save_return_address
    first_time = current_user.last_player_name.blank?
    colors = sent_colors
    if current_user.save_name_and_colors(name: params[:name], colors: colors)
      track_event "name_and_colors_saved", first_time: first_time, color_count: colors.size
      redirect_to @return_to, status: :see_other
    else
      refuse(colors)
    end
  end

  # The confirm page: a form page, asking before anything is deleted. A guest logs in and comes back.
  def delete
    redirect_to login_path(return_to: delete_account_path), status: :see_other unless current_user
  end

  # Deletes the account and its stats, then this browser forgets it: the session and known-browser cookies
  # (the latter holds the email) and a login in progress. Nothing changes for a browser with no session.
  def destroy
    return redirect_to login_path, status: :see_other unless current_user

    current_user.delete_account!
    Current.session = nil
    cookies.delete(:session_id)
    cookies.delete(:known_browser)
    session.delete(:login)
    track_event "account_deleted"
    flash[:notice] = "Your account and your stats are deleted."
    redirect_to root_path, status: :see_other
  end

  private

  # Where Save goes: the return address, which never leads back to the page itself. None given reads as the stats.
  def save_return_address
    given = params[:return_to].to_s
    return STATS_PATH if given.blank?

    path = ReturnAddress.safe(given)
    (path.split(/[?#]/).first == EDIT_PATH) ? STATS_PATH : path
  end

  # The hidden fields in tap order; nothing sent is none marked. Anything else is kept as sent, so it fails.
  def sent_colors
    sent = params[:preferred_colors]
    return [] if sent.nil?

    Array.wrap(sent.is_a?(Array) ? sent : sent.to_s).map(&:to_s)
  end

  # The stored name and marks. With no name yet, the Player this browser's cookie names, when it is this
  # User's (the guest the login just claimed), fills the name and comes marked first.
  def prefill
    return [current_user.last_player_name, current_user.preferred_colors] if current_user.last_player_name.present?

    token = cookies.encrypted[:player_token]
    claimed = Player.find_by(session_token: token, user_id: current_user.id) if token.present?
    return [nil, current_user.preferred_colors] unless claimed

    [claimed.name, Player::PRESET_COLORS.include?(claimed.color) ? [claimed.color] : []]
  end

  # The page again with what was sent, nothing saved.
  def refuse(colors)
    @name = params[:name].to_s
    @colors = colors
    @name_errors = current_user.errors.messages_for(:last_player_name).map { |message| "Name #{message}" }
    @colors_error = current_user.errors.messages_for(:preferred_colors).first
    render :edit, status: :unprocessable_content
  end
end
