require "rails_helper"

# SPEC.md, §8 Player screen (no page scroll with 8 players and 18 cards); DESIGN v8, Screens > Player screen,
# during play (A bot claiming) and Game over (A bot wins): the bot mark keeps every layout in its box.
RSpec.describe "Player screen with bots in play, computer", type: :system do
  include_context "bots in play"

  include_examples "bots in play fit", 1024, 640
end
