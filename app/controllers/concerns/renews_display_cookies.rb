# SPEC §10 Themes and Palette, "Stored per browser": every page the layout
# renders sends the theme and card_colors cookies back with a fresh year while
# they hold a value the server accepts. Safari caps a cookie a script writes at
# 7 days; one the server sends keeps its full year. The application and TV
# layouts call this, so exactly the pages they render renew, whether an action or a
# halting callback (a rate limit's page) rendered them, and a 204, a redirect,
# a head answer or a static error page never does. A pick, from the settings
# menu (§8, Settings menu, "The year") or the TV's code form, writes the same
# cookies with the same attributes.
module RenewsDisplayCookies
  extend ActiveSupport::Concern

  DISPLAY_PREFERENCES = {
    theme: {accepted: ThemesHelper::THEMES, default: "device"},
    card_colors: {accepted: ThemesHelper::CARD_COLORS, default: "classic"}
  }.freeze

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

  # Writes the cookie for an accepted value, deletes it for the default, and leaves it alone for anything else.
  def choose_display_preference(name, value)
    return unless value.is_a?(String)

    choice = DISPLAY_PREFERENCES.fetch(name)
    if value == choice[:default]
      # Expired, not cookies.delete: that sends nothing when the request held no such cookie.
      cookies[name] = display_cookie("").merge(expires: Time.at(0))
    elsif choice[:accepted].include?(value)
      cookies[name] = display_cookie(value)
    end
  end

  # Not HttpOnly: the settings menu still reads and writes it.
  def display_cookie(value)
    {value: value, path: "/", expires: 1.year.from_now, same_site: :lax, httponly: false}
  end
end
