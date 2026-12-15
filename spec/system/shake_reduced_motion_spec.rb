require "rails_helper"

# SPEC Shared: 8. Views & UX, Reduced motion: the locked-out panel's shake does not play, its red
# fill and text stay.
RSpec.describe "The locked-out shake under reduced motion", type: :system do
  include MotionPreference

  after { allow_motion! }

  def locked_out_after(result)
    game = host_joins(swatch: 0)
    game.start!
    player = game.players.find_by!(name: "Alice")
    game.claims.create!(player: player, result: result, card_ids: [0, 1, 2], penalized: true,
      started_at: Time.current, resolved_at: Time.current)
    player.update!(locked_until: 30.seconds.from_now)
    visit game_controller_path(game.code)
  end

  def panel = find("[data-status-slot] > *")

  def animation_name = page.evaluate_script("getComputedStyle(document.querySelector('[data-status-slot] > *')).animationName")

  {wrong: "Wrong!", expired: "Time's up!"}.each do |result, text|
    it "plays the shake with motion allowed and holds still under reduced motion after a #{result} claim" do
      locked_out_after(result)
      expect(panel).to have_text(text)
      expect(animation_name).to eq("shake")

      reduce_motion!
      expect(animation_name).to eq("none")
      expect(panel).to have_text(text)
      expect(panel[:class]).to include("bg-red-950", "border-red-600")
    end
  end
end
