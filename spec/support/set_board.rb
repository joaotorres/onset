# One home for finding Sets in specs. `set_ids(game)` and `non_set_ids(game)` read
# `game.board_cards` as given (a caller that reloaded before passes `game.reload`);
# `set_free_ids` is the greedy cap set: each card in id order, taken when it makes
# no Set with two already taken (20 cards).
module SetBoard
  def set_ids(game) = Card.sets_among(game.board_cards).first.map(&:id)

  def non_set_ids(game)
    game.board_cards.combination(3).find { |trio| !Card.valid_set?(*trio) }.map(&:id)
  end

  def set_free_ids
    Card.deck.each_with_object([]) do |card, taken|
      taken << card unless taken.combination(2).any? { |a, b| Card.valid_set?(a, b, card) }
    end.map(&:id)
  end
end

RSpec.configure { |config| config.include SetBoard }
