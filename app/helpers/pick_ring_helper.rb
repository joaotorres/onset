module PickRingHelper
  # SPEC §11, Everyone else sees the picks, live: the attributes a picked card's wrapper
  # carries on every screen but the claimer's, "" for any other card. The hook and the
  # claimer's hex (a validated #RRGGBB) as a custom property, nothing a screen reader reads.
  # Both boards use this one helper; the ring itself is CSS (application.css, Pick ring).
  def pick_ring_attributes(card_id, picks, color)
    return "" unless picks&.include?(card_id)

    tag.attributes(data: {pick_ring: true}, style: "--caller: #{color}")
  end

  # The wrapper's corner radius when it wears the ring: the card's own, so the ring hugs it.
  def pick_ring_radius(card_id, picks)
    "rounded-[6%/4.3%]" if picks&.include?(card_id)
  end
end
