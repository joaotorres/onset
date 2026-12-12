require "rails_helper"

# SPEC §8 Tap feedback; DESIGN v25, Components > Pressed look: the light values on the player screen and the big screen.
RSpec.describe "The pressed look in light, on the game screens", type: :system do
  it_behaves_like "pressed look on the game screens", :light
end
