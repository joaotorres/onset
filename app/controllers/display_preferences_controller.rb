# SPEC §5 and §8, Settings menu, "The year": the menu's background request after
# a pick. It writes each cookie the body names an accepted value for, a year
# long, or deletes it for Match device and Classic; anything else is left alone.
# Nothing is stored, and no room or player is needed.
class DisplayPreferencesController < ApplicationController
  rate_limit to: 120, within: 1.minute, name: "display_preferences", with: :refuse_over_limit

  CHOICES = {
    theme: {accepted: ThemesHelper::THEMES, default: "device"},
    card_colors: {accepted: ThemesHelper::CARD_COLORS, default: "classic"}
  }.freeze

  def create
    CHOICES.each do |name, choice|
      value = params[name]
      next unless value.is_a?(String)

      if value == choice[:default]
        # Expired, not cookies.delete: that sends nothing when the request held no such cookie.
        cookies[name] = display_cookie("").merge(expires: Time.at(0))
      elsif choice[:accepted].include?(value)
        cookies[name] = display_cookie(value)
      end
    end
    head :no_content
  end
end
