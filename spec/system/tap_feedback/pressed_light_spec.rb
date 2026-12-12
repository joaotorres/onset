require "rails_helper"

# SPEC §8 Tap feedback; DESIGN v25, Components > Pressed look: the light values on the landing, How to play, the join
# page and the account's form pages. The game screens are in pressed_light_game_spec.rb.
RSpec.describe "The pressed look in light, around a game", type: :system do
  it_behaves_like "pressed look on the pages around a game", :light
end
