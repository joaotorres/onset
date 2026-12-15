require "rails_helper"

RSpec.describe ClearForfeitNoticeJob do
  include Turbo::Broadcastable::TestHelper

  let(:game) { Game.create!.tap(&:start!) }
  let!(:alice) { create_player(game, name: "Alice", last_seen_at: Time.current) }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:carol) { create_player(game, name: "Carol", last_seen_at: Time.current) }

  it "broadcasts the game state with no write while the room plays" do
    game.forfeit!(alice)
    before = game.reload.updated_at
    streams = capture_turbo_stream_broadcasts("game:#{game.code}") { described_class.new.perform(game) }

    expect(streams.map { |s| s["target"] }).to include("announcement", "board")
    expect(game.reload.updated_at).to eq(before)
  end

  it "does nothing for an ended room" do
    game.forfeit!(alice)
    game.update!(status: :ended)
    streams = capture_turbo_stream_broadcasts("game:#{game.code}") { described_class.new.perform(game) }

    expect(streams).to be_empty
  end
end
