# The logged-in User's own stats (SPEC, Accounts, Stats). Anyone else is sent to log in and back.
class StatsController < ApplicationController
  before_action :require_login

  def show
    @summary = GameResult.summary(current_user.game_results)
  end

  private

  def require_login
    redirect_to login_path(return_to: stats_path), status: :see_other unless current_user
  end
end
