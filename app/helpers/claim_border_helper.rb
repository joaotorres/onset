module ClaimBorderHelper
  # SPEC §11, Everyone else sees the picks, live and The result on the board: the attribute a
  # bordered card's wrapper carries on every screen, the claimer's own included, "" for any other
  # card. The border is the same wherever it shows: its color is the state (:pick or :miss, from
  # Game#claim_border), its widths and radius are CSS (application.css, Claim border).
  def claim_border_attributes(card_id, border)
    state, ids = border
    return "" unless ids&.include?(card_id)

    tag.attributes(data: {claim_border: state})
  end
end
