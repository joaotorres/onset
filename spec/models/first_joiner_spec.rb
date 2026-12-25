require "rails_helper"

# SPEC, TV screen > Who hosts it; §4 `first_joiner_hosts`: the join that saves first takes the room, under its lock.
RSpec.describe Game, "#save_join" do
  let(:room) { Game.create!(first_joiner_hosts: true) }

  def join(game, name, color) = game.players.build(name: name, color: color).then { |player| [game.save_join(player), player] }

  it "defaults to a room its creator hosts" do
    expect(Game.create!.first_joiner_hosts).to be(false)
  end

  it "makes one host of two joins that both loaded the room with nobody in it" do
    first, second = Array.new(2) { Game.find(room.id) }
    expect([first, second].map(&:first_joiner_hosts)).to eq([true, true])

    saved, bob = join(second, "Bob", "#2ECC71")
    expect(saved).to be(true)
    saved, alice = join(first, "Alice", "#E74C3C")
    expect(saved).to be(true)

    expect(room.reload).to have_attributes(host_player_id: bob.id, first_joiner_hosts: false)
    expect(first.host_player_id).to eq(bob.id)
    expect(alice).to be_persisted
  end

  it "changes nothing for a join it refuses" do
    saved, player = join(room, " ", "#E74C3C")
    expect(saved).to be(false)
    expect(player.errors[:name]).to be_present
    expect(Game.find(room.id)).to have_attributes(host_player_id: nil, first_joiner_hosts: true)
  end

  it "changes nothing for a join that loses its color at the index" do
    player = room.players.build(name: "Alice", color: "#E74C3C")
    allow(player).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)
    expect { room.save_join(player) }.to raise_error(ActiveRecord::RecordNotUnique)
    expect(Game.find(room.id)).to have_attributes(host_player_id: nil, first_joiner_hosts: true)
  end

  it "gives a landing room's first join no host" do
    landing = Game.create!
    saved, = join(landing, "Alice", "#E74C3C")
    expect(saved).to be(true)
    expect(landing.reload.host_player_id).to be_nil
  end
end
