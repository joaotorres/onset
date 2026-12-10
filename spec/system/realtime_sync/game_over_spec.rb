require "rails_helper"

RSpec.describe "Realtime sync", type: :system do
  include_context "realtime sync"

  # A Set whose deal deals the deck's last cards ends the game (§2 Game end), after its showing:
  # both phones and no vote, so no screen ever waits on a vote.
  it "both phones see game over when a Set empties the deck" do
    game = Game.find_by!(code: @code)
    game.update!(board: (0..11).to_a, deck: [12, 13, 14], discard: [])
    claim = game.try_claim!(game.players.find_by!(name: "Alice"))
    claim.submit!(set_ids(game.reload))
    on("phone1") { expect(page).to have_no_content(/game over/i) }
    ClearClaimFlashJob.perform_now(claim)

    on("phone1") { expect(page).to have_content(/game over/i) }
    on("phone2") { expect(page).to have_content(/game over/i) }
    expect(page).to have_button("Play again")
  end
end
