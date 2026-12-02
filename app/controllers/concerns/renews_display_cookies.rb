# SPEC §10 Themes and Palette, "Stored per browser": every page the layout
# renders sends the theme and card_colors cookies back with a fresh year while
# they hold a value the server accepts. Safari caps a cookie a script writes at
# 7 days; one the server sends keeps its full year. The application layout
# calls this, so exactly the pages it renders renew, whether an action or a
# halting callback (a rate limit's page) rendered them, and a 204, a redirect,
# a head answer or a static error page never does. DisplayPreferencesController
# (§8, Settings menu, "The year") writes the same cookies, with the same
# attributes, after a pick.
module RenewsDisplayCookies
  extend ActiveSupport::Concern

  included do
    helper_method :renew_display_cookies
  end

  private

  def renew_display_cookies
    {theme: helpers.chosen_theme, card_colors: helpers.chosen_card_colors}.each do |name, value|
      next unless value

      cookies[name] = display_cookie(value)
    end
    nil
  end

  # Not HttpOnly: the settings menu still reads and writes it.
  def display_cookie(value)
    {value: value, path: "/", expires: 1.year.from_now, same_site: :lax, httponly: false}
  end
end
