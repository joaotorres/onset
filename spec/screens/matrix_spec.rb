require "spec_helper"
require "tmpdir"
require_relative "../../script/screens/matrix"

# Ticket 204: bin/screens photographs every row at every viewport.
RSpec.describe Screens do
  it "lists the 7 viewports in the column order, phones as touch devices and desktops not" do
    expect(Screens::VIEWPORTS.map { |v| [v.name, v.width, v.height, v.touch] }).to eq([
      ["Phone portrait", 375, 667, true],
      ["Phone portrait", 390, 844, true],
      ["Phone landscape", 844, 390, true],
      ["Phone landscape", 667, 375, true],
      ["Desktop", 1280, 720, false],
      ["Desktop", 1440, 900, false],
      ["Desktop", 1920, 1080, false]
    ])
  end

  it "lists the 26 rows in the row order, each a screen and a state" do
    expect(Screens::ROWS.map { |r| [r.screen, r.state] }).to eq([
      ["Content page", "landing"],
      ["Content page", "join page"],
      ["Content page", "How to play"],
      ["Content page", "stats"],
      ["Content page", "login email step"],
      ["Content page", "login code step"],
      ["Content page", "login link page"],
      ["Content page", "name and colors page"],
      ["Content page", "delete account page"],
      ["Player screen", "waiting, host, no bots"],
      ["Player screen", "waiting, host, with 2 bots"],
      ["Player screen", "waiting, another player, with 2 bots"],
      ["Player screen", "playing, idle"],
      ["Player screen", "claiming (mine, 1 card picked)"],
      ["Player screen", "someone else claiming"],
      ["Player screen", "No Set countdown"],
      ["Player screen", "game over"],
      ["Big screen", "waiting, no bots"],
      ["Big screen", "waiting, with 2 bots"],
      ["Big screen", "playing, idle"],
      ["Big screen", "claiming (1 card picked)"],
      ["Big screen", "No Set countdown"],
      ["Big screen", "ended"],
      ["Settings menu open", "on the landing"],
      ["Settings menu open", "on the player screen, playing"],
      ["Settings menu open", "on the big screen, playing"]
    ])
  end

  it "names 182 shots, each file unique, labelled with its screen, state and size" do
    shots = Screens.shots
    expect(shots.size).to eq(182)
    expect(shots.map(&:file).uniq.size).to eq(182)
    expect(shots.map(&:file)).to all(match(/\A[a-z0-9-]+-\d+x\d+\.png\z/))
    shot = shots.first
    expect(shot.label).to eq("Content page, landing, 375x667")
    expect(shots.last.label).to eq("Settings menu open, on the big screen, playing, 1920x1080")
  end

  it "reads a PNG's width and height from its header" do
    png = "\x89PNG\r\n\x1A\n".b + [13].pack("N") + "IHDR" + [375, 1200].pack("NN") + "\x08\x06\x00\x00\x00".b
    path = File.join(Dir.mktmpdir, "shot.png")
    File.binwrite(path, png)
    expect(Screens.png_size(path)).to eq([375, 1200])
  end

  it "empties the output folder, keeping nothing from a previous run" do
    dir = File.join(Dir.mktmpdir, "screens")
    FileUtils.mkdir_p(File.join(dir, "old"))
    File.write(File.join(dir, "old.png"), "x")
    Screens.clear(dir)
    expect(Dir.exist?(dir)).to be(true)
    expect(Dir.children(dir)).to be_empty
  end

  it "runs outside bin/test-all: the screens run is no spec file" do
    expect(Dir.glob("spec/**/*.rb")).not_to include(a_string_including("screens_run"))
    expect(File).to exist("script/screens/screens_run.rb")
  end
end
