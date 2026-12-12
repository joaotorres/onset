require "rails_helper"

# SPEC §8 Tap feedback (Pending: a tap on an idle board's card, on its wrapper);
# DESIGN v25, Components > Card pressed ring and Pending look.
RSpec.describe "The card ring pending", type: :system do
  include_context "pending look"
  include_context "card ring"

  def tap_held(game)
    visit game_controller_path(game.code)
    find("#board_card_4")
    probe("#board_card_4", delay: 500)
  end

  [:dark, :light].each do |theme|
    it "pulses the ring after 100 ms of SET! out, the face unchanged, until the claim opens, in #{theme}" do
      in_theme(theme)
      resize(375, 667)
      game = ada_playing
      look = tap_held(game)

      expect(look["at50"]["spinner"]).to eq("none")
      pending = look["at150"]
      expect(pending["pending"]).to be(true)
      expect(pending["spinner"]).to eq('""')
      expect(pending["animation"]).to eq("card-ring-pulse")
      expect(pending["mask"]).to eq("none")
      expect(pending["image"]).to eq("none")
      expect(pending["children"]).to all(eq(["1", "visible"]))
      expect([pending["fill"], pending["color"]]).to eq([look["rest"]["fill"], look["rest"]["color"]])
      expect(pending["size"]).to eq(look["rest"]["size"])

      expect(look["after"]["connected"]).to be(false)
      expect(page).to have_content("Your SET!")
      expect(page).to have_css("#board_card_4[aria-pressed=true]")
    end
  end

  it "keeps the pending ring steady under reduced motion" do
    in_theme(:dark)
    resize(375, 667)
    game = ada_playing
    reduce_motion!
    look = tap_held(game)
    expect(look["at150"]["pending"]).to be(true)
    expect(look["at150"]["spinner"]).to eq('""')
    expect(look["at150"]["animation"]).to eq("none")
  ensure
    allow_motion!
  end
end
