# A bot's claim, 2 seconds on (SPEC §12): submits the three cards it picked, judged as any Submit (§11).
# Claim#submit! ignores a claim that is no longer the room's current one (§6 Key invariants).
class BotSubmitJob < ApplicationJob
  queue_as :default

  def perform(claim)
    claim.submit!(claim.card_ids)
  end
end
