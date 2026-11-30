# Creates a room in the given session (the example's own by default), which
# then holds the room's host_game cookie (SPEC §5, Adding a bot), and returns
# the room.
module HostRoom
  def host_room(session = self)
    session.post games_path
    Game.last
  end
end

RSpec.configure { |config| config.include HostRoom, type: :request }
