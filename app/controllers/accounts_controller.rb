# The logged-in User's own account (SPEC, Accounts, Deleting an account). Anyone else is sent to log in.
class AccountsController < ApplicationController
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
end
