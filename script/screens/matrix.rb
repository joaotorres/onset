require "fileutils"

# The screen matrix bin/screens photographs (ticket 204): every row at every viewport.
# Plain Ruby, outside app/: the screens run and spec/screens/ load it, production never does.
module Screens
  # A viewport, set exactly by device metrics emulation. A touch one emulates a phone (coarse pointer).
  Viewport = Data.define(:name, :width, :height, :touch) do
    def size = "#{width}x#{height}"
  end

  # One state of one screen. The key names its files and its scene in the screens run.
  Row = Data.define(:key, :screen, :state)

  Shot = Data.define(:row, :viewport) do
    def file = "#{row.key}-#{viewport.size}.png"

    def label = "#{row.screen}, #{row.state}, #{viewport.size}"
  end

  VIEWPORTS = [
    Viewport.new("Phone portrait", 375, 667, true),
    Viewport.new("Phone portrait", 390, 844, true),
    Viewport.new("Phone landscape", 844, 390, true),
    Viewport.new("Phone landscape", 667, 375, true),
    Viewport.new("Desktop", 1280, 720, false),
    Viewport.new("Desktop", 1440, 900, false),
    Viewport.new("Desktop", 1920, 1080, false)
  ].freeze

  ROWS = [
    ["landing", "Content page", "landing"],
    ["join", "Content page", "join page"],
    ["how-to-play", "Content page", "How to play"],
    ["stats", "Content page", "stats"],
    ["login-email", "Content page", "login email step"],
    ["login-code", "Content page", "login code step"],
    ["login-link", "Content page", "login link page"],
    ["name-and-colors", "Content page", "name and colors page"],
    ["delete-account", "Content page", "delete account page"],
    ["player-waiting", "Player screen", "waiting, host, no bots"],
    ["player-waiting-bots-host", "Player screen", "waiting, host, with 2 bots"],
    ["player-waiting-bots-other", "Player screen", "waiting, another player, with 2 bots"],
    ["player-idle", "Player screen", "playing, idle"],
    ["player-claiming-mine", "Player screen", "claiming (mine, 1 card picked)"],
    ["player-claiming-other", "Player screen", "someone else claiming"],
    ["player-no-set", "Player screen", "No Set countdown"],
    ["player-game-over", "Player screen", "game over"],
    ["big-waiting", "Big screen", "waiting, no bots"],
    ["big-waiting-bots", "Big screen", "waiting, with 2 bots"],
    ["big-idle", "Big screen", "playing, idle"],
    ["big-claiming", "Big screen", "claiming (1 card picked)"],
    ["big-no-set", "Big screen", "No Set countdown"],
    ["big-ended", "Big screen", "ended"],
    ["settings-landing", "Settings menu open", "on the landing"],
    ["settings-player", "Settings menu open", "on the player screen, playing"],
    ["settings-big", "Settings menu open", "on the big screen, playing"]
  ].map { |key, screen, state| Row.new(key, screen, state) }.freeze

  # Every shot, row by row, each row's viewports in column order.
  def self.shots = ROWS.flat_map { |row| VIEWPORTS.map { |viewport| Shot.new(row, viewport) } }

  # [width, height] from a PNG's IHDR chunk.
  def self.png_size(path) = File.binread(path, 8, 16).unpack("NN")

  # Empties the output folder, creating it when missing.
  def self.clear(dir)
    FileUtils.rm_rf(dir)
    FileUtils.mkdir_p(dir)
  end
end
