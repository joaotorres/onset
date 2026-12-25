class ApplicationController < ActionController::Base
  include TracksEvents
  include RenewsDisplayCookies

  helper_method :host?

  # SPEC.md §8, Search engines: every page is noindex unless its controller
  # skips this, so a new page stays out of search results. First, so it
  # covers pages a before_action renders too.
  before_action :keep_out_of_search_results

  # After the noindex header, so it stays first. Every page and action is open to a guest (SPEC, Accounts).
  include Authentication

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern, unless: :open_to_old_browsers?

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  # SPEC §5, 406: true in the TV screen's controller and in the clock its timers read, nowhere else.
  def open_to_old_browsers? = false

  # SPEC.md §5, Rate limits: a refused in-game request answers 429 with no body.
  def refuse_over_limit
    head :too_many_requests
  end

  # Counted per player, never by the shared table IP; by IP only without the cookie.
  def player_limit_key
    cookies.encrypted[:player_token].presence || request.remote_ip
  end

  # The room the host cookie names; by IP without it, so a stranger never uses up the host's count.
  def host_limit_key
    cookies.encrypted[:host_game].presence || request.remote_ip
  end

  # This browser holds the room's host cookie (SPEC.md §5): never true without one.
  def host?(game)
    cookies.encrypted[:host_game] == game.code
  end

  def keep_out_of_search_results
    response.headers["X-Robots-Tag"] = "noindex"
  end
end
