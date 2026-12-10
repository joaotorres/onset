class ClearClaimFlashJob < ApplicationJob
  queue_as :default

  # The end of a claim's result showing (SPEC §6). A correct claim's cards are dealt over, in the
  # same update that clears the showing; a claim whose cards are already gone (resolved before the
  # deal moved here), a wrong one or an expired one only clears it.
  def perform(claim)
    game = claim.game
    game.with_lock do
      return unless game.flash_claim_id == claim.id

      if claim.reload.correct? && game.found_set_showing?
        game.deal_found_set!(claim)
      else
        game.update!(flash_claim_id: nil)
      end
    end
  end
end
