require "rails_helper"

# SPEC Forfeit, The notice; §4 Game Methods: who the screens announce a forfeit of, and the job that redraws them.
RSpec.describe "Game#forfeit_notice" do
  include ActiveSupport::Testing::TimeHelpers
  include ActiveJob::TestHelper

  let(:game) { Game.create!.tap(&:start!) }
  let!(:alice) { create_player(game, name: "Alice", last_seen_at: Time.current) }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:carol) { create_player(game, name: "Carol", last_seen_at: Time.current) }
  let!(:dave) { create_player(game, name: "Dave", last_seen_at: Time.current) }

  # The clock at an offset from now, to the microsecond (travel truncates it to the second).
  def later(seconds, &) = travel_to(Time.current + seconds, with_usec: true, &)

  it "is nil with no forfeit" do
    expect(game.reload.forfeit_notice).to be_nil
  end

  # Offsets around the 5 s edge: the forfeiter until RESULT_TIME has passed, nil from then on.
  [0, 1, 2.5, 4, 4.9].each do |seconds|
    it "names the forfeiter #{seconds} s after the forfeit" do
      game.forfeit!(alice)
      later(seconds.seconds) { expect(game.reload.forfeit_notice).to eq(alice) }
    end
  end

  [5, 5.1, 30, 600].each do |seconds|
    it "is nil #{seconds} s after the forfeit" do
      game.forfeit!(alice)
      later(seconds.seconds) { expect(game.reload.forfeit_notice).to be_nil }
    end
  end

  it "names the later of two forfeits until 5 s after its own, then nil" do
    game.forfeit!(alice)
    later(2.seconds) { game.forfeit!(bob) }
    later(3.seconds) { expect(game.reload.forfeit_notice).to eq(bob) }
    later(6.9.seconds) { expect(game.reload.forfeit_notice).to eq(bob) }
    later(7.1.seconds) { expect(game.reload.forfeit_notice).to be_nil }
  end

  it "is nil once the room has ended, and while it waits" do
    game.forfeit!(alice)
    game.update!(status: :ended)
    expect(game.reload.forfeit_notice).to be_nil
    game.update!(status: :waiting)
    expect(game.reload.forfeit_notice).to be_nil
  end

  describe "ClearForfeitNoticeJob" do
    it "is enqueued RESULT_TIME later by a forfeit that leaves the room playing" do
      expect { game.forfeit!(alice) }.to have_enqueued_job(ClearForfeitNoticeJob).with(game)
      job = enqueued_jobs.find { |j| j["job_class"] == "ClearForfeitNoticeJob" }
      expect(Time.zone.parse(job["scheduled_at"]) - Time.current).to be_within(1.5).of(Game::RESULT_TIME)
    end

    it "is not enqueued by a forfeit that ends the room" do
      game.forfeit!(alice)
      game.forfeit!(bob)
      clear_enqueued_jobs
      expect { game.forfeit!(carol) }.not_to have_enqueued_job(ClearForfeitNoticeJob)
      expect(game.reload).to be_ended
    end

    it "is not enqueued by an ignored forfeit" do
      game.forfeit!(alice)
      clear_enqueued_jobs
      expect { game.forfeit!(alice) }.not_to have_enqueued_job(ClearForfeitNoticeJob)
    end
  end
end
