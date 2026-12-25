# SPEC §5 and §8, Settings menu, "The year": the menu's background request after
# a pick. It writes each cookie the body names an accepted value for, a year
# long, or deletes it for Match device and Classic; anything else is left alone.
# Nothing is stored, and no room or player is needed.
class DisplayPreferencesController < ApplicationController
  rate_limit to: 120, within: 1.minute, name: "display_preferences", with: :refuse_over_limit

  def create
    DISPLAY_PREFERENCES.each_key { |name| choose_display_preference(name, params[name]) }
    head :no_content
  end
end
