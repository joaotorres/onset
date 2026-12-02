# The player colors a room offers, in order (SPEC.md, Shared: 10. Cards and visual system).
module Presets
  def presets = Player::PRESET_COLORS
end

RSpec.configure { |config| config.include Presets }
