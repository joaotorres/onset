require "rails_helper"

# SPEC.md, AI opponent > Changing a bot's level; §4 `Game#change_bot_level!`.
RSpec.describe "Game#change_bot_level!" do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create! }
  let!(:alice) { create_player(game, name: "Alice", color: presets[0], last_seen_at: Time.current) }
  let!(:bot) { game.add_bot!("easy") }
  let!(:last) { game.add_bot!("medium") }

  it "sets the level and the lowest free name of it, keeping color, readiness and join order" do
    changed = game.change_bot_level!(bot.id, "hard")
    expect(changed).to have_attributes(id: bot.id, name: "Hard bot", bot_level: "hard", color: bot.color)
    expect(game.reload.ready?(bot.reload)).to be(true)
    expect(game.players.map(&:id)).to eq([alice.id, bot.id, last.id])
  end

  it "takes the next free name when one of the new level is in the room" do
    game.add_bot!("hard")
    expect(game.change_bot_level!(bot.id, "hard").name).to eq("Hard bot 2")
  end

  it "lets a bot take back its own level's name when it cycles round" do
    game.change_bot_level!(bot.id, "medium")
    expect(bot.reload.name).to eq("Medium bot 2")
    game.change_bot_level!(bot.id, "hard")
    game.change_bot_level!(bot.id, "easy")
    expect(bot.reload).to have_attributes(name: "Easy bot", bot_level: "easy")
  end

  it "writes the bot's row, so its version is newer than anything shown" do
    before = bot.reload.updated_at
    travel 2.seconds do
      game.change_bot_level!(bot.id, "medium")
    end
    expect(bot.reload.updated_at).to be > before
  end

  it "ignores the bot's own level" do
    expect(game.change_bot_level!(bot.id, "easy")).to be_nil
    expect(bot.reload).to have_attributes(name: "Easy bot", bot_level: "easy")
  end

  it "ignores a level that is not one of the three, or not a string" do
    [nil, "", "expert", "EASY", 2, ["hard"]].each do |level|
      expect(game.change_bot_level!(bot.id, level)).to be_nil
    end
    expect(bot.reload.bot_level).to eq("easy")
  end

  it "ignores a person" do
    expect(game.change_bot_level!(alice.id, "hard")).to be_nil
    expect(alice.reload).to have_attributes(name: "Alice", bot_level: nil)
  end

  it "ignores another room's bot" do
    other = Game.create!.add_bot!("easy")
    expect(game.change_bot_level!(other.id, "hard")).to be_nil
    expect(other.reload.bot_level).to eq("easy")
  end

  it "ignores a room playing or ended" do
    game.start!
    expect(game.change_bot_level!(bot.id, "hard")).to be_nil
    game.update!(status: :ended)
    expect(game.change_bot_level!(bot.id, "hard")).to be_nil
    expect(bot.reload.bot_level).to eq("easy")
  end

  it "checks the room is waiting under the lock, so a change from a stale copy loses to a start" do
    stale = Game.find(game.id)
    game.start!
    expect(stale.change_bot_level!(bot.id, "hard")).to be_nil
    expect(bot.reload.bot_level).to eq("easy")
  end
end
