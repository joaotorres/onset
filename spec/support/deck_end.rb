# Ending a room the way the game does, for specs that need an ended room
# without setting its status by hand. `leave_in_deck!` cuts the deck down to
# its last cards, the board as dealt; `end_by_no_set_deal!` then runs the No
# Set deal that empties it (Game#resolve_no_set!, which ends the room).
module DeckEnd
  def leave_in_deck!(game, left) = game.reload.update!(deck: game.deck.first(left))

  def end_by_no_set_deal!(game)
    leave_in_deck!(game, 3)
    game.reload.resolve_no_set!
  end
end

RSpec.configure { |config| config.include DeckEnd }
