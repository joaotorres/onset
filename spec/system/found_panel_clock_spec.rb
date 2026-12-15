require "rails_helper"

# SPEC §10, Animations keep their clock (ticket 191): a room update during a found Set's showing
# redraws the panel without restarting its fade.
RSpec.describe "The found panel's fade on a redraw", type: :system do
  include_context "pick ring"

  before { dark! }

  it "keeps the player screen's Set found panel about 1 second in after a rebroadcast" do
    resize(375, 667)
    room = host_joins(swatch: 0)
    room.start!
    bob = create_player(room, name: "Bob", color: presets[1])
    room.update!(board: (0..11).to_a, deck: (12..80).to_a)
    claim = room.try_claim!(bob)
    visit game_controller_path(room.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)

    claim.submit!(set_ids(room.reload))
    expect(page).to have_css("[data-found-panel]")
    sleep 1
    room.reload.broadcast_game_state
    sleep 0.3
    # A negative delay shifts the effect's own clock, not the animation's currentTime, so the time
    # into the fade is currentTime less the delay.
    time = evaluate_script(<<~JS)
      (() => { const a = document.querySelector('[data-found-panel]').getAnimations()[0]; return a.currentTime - a.effect.getTiming().delay })()
    JS
    expect(time).to be >= 900
  end
end
