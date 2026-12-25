# DESIGN v6 cards/_card: the color mark per card color (triangle, plus,
# five-point star), shown under Color-blind only. Read by the card and by the
# settings menu's Color-blind chip.
module CardsHelper
  COLOR_MARKS = [
    "0,-14 14,12 -14,12",
    "-4.5,-14 4.5,-14 4.5,-4.5 14,-4.5 14,4.5 4.5,4.5 4.5,14 -4.5,14 -4.5,4.5 -14,4.5 -14,-4.5 -4.5,-4.5",
    "0,-13.5 3.64,-3.52 14.27,-3.14 5.9,3.42 8.82,13.64 0,7.7 -8.82,13.64 -5.9,3.42 -14.27,-3.14 -3.64,-3.52"
  ].freeze

  COUNT_WORDS = %w[one two three].freeze
  CLASSIC_WORDS = %w[red green purple].freeze
  COLORBLIND_WORDS = %w[blue orange magenta].freeze
  SHADING_WORDS = %w[solid striped outline].freeze
  SHAPE_WORDS = %w[oval squiggle diamond].freeze

  # SPEC §10 Component, Text alternative (ticket 229): "two red striped ovals".
  # Both color words are in the markup, the cc-classic / cc-colorblind CSS
  # showing one, so the name follows the palette with the same markup for all.
  def card_name(card)
    color = tag.span(CLASSIC_WORDS[card.color], class: "cc-classic") +
      tag.span(COLORBLIND_WORDS[card.color], class: "cc-colorblind")
    safe_join(card_words(card, color), " ")
  end

  # The same name as plain text in one palette's word, for an aria-label: card_colors as chosen_card_colors gives it.
  def card_label(card, card_colors)
    words = (card_colors == "colorblind") ? COLORBLIND_WORDS : CLASSIC_WORDS
    card_words(card, words[card.color]).join(" ")
  end

  private

  def card_words(card, color)
    shape = SHAPE_WORDS[card.shape]
    shape += "s" if card.number > 0
    [COUNT_WORDS[card.number], color, SHADING_WORDS[card.shading], shape]
  end
end
