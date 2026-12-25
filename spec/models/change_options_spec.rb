require "rails_helper"

# SPEC Options while waiting: Game#change_options!, the host's change to a waiting room's options.
RSpec.describe "Game#change_options!" do
  include Turbo::Broadcastable::TestHelper

  let(:game) { Game.create! }

  def options = game.reload.attributes.slice("mode", "win_by_two", "hide_scores", "deck_levels")

  def change(**changes) = game.change_options!(changes)

  def streams_of(&) = capture_turbo_stream_broadcasts("game:#{game.code}", &)

  it "changes each option alone, both ways" do
    change(mode: "quick")
    expect(options).to eq("mode" => "quick", "win_by_two" => false, "hide_scores" => false, "deck_levels" => false)
    change(win_by_two: "1")
    change(hide_scores: "1")
    change(deck_levels: "1")
    expect(options).to eq("mode" => "quick", "win_by_two" => true, "hide_scores" => true, "deck_levels" => true)
    change(win_by_two: "0")
    change(hide_scores: "0")
    change(deck_levels: "0")
    change(mode: "standard")
    expect(options).to eq("mode" => "standard", "win_by_two" => false, "hide_scores" => false, "deck_levels" => false)
  end

  it "ignores Win by 2 in a Standard room, and takes it with a change to First to 5" do
    change(win_by_two: "1")
    expect(options).to include("mode" => "standard", "win_by_two" => false)
    change(mode: "quick", win_by_two: "1")
    expect(options).to include("mode" => "quick", "win_by_two" => true)
  end

  it "turns Win by 2 off with Standard, and leaves it off with First to 5 again" do
    game.update!(mode: :quick, win_by_two: true)
    change(mode: "standard")
    expect(options).to include("mode" => "standard", "win_by_two" => false)
    change(mode: "quick")
    expect(options).to include("mode" => "quick", "win_by_two" => false)
  end

  it "leaves an option as it is with a value that is not one of its own" do
    game.update!(mode: :quick, win_by_two: true, hide_scores: true)
    before = game.reload.updated_at
    change(mode: "1", win_by_two: "", hide_scores: "off", deck_levels: "true")
    change(mode: nil, hide_scores: nil, status: "playing")
    change
    expect(options).to eq("mode" => "quick", "win_by_two" => true, "hide_scores" => true, "deck_levels" => false)
    expect(game).to be_waiting
    expect(game.updated_at).to eq(before)
  end

  it "takes the good value beside a bad one" do
    change(mode: "blitz", hide_scores: "1")
    expect(options).to include("mode" => "standard", "hide_scores" => true)
  end

  it "writes and broadcasts nothing for a value the room already has" do
    game.update!(hide_scores: true)
    before = game.reload.updated_at
    expect(streams_of { change(hide_scores: "1", mode: "standard") }).to be_empty
    expect(game.reload.updated_at).to eq(before)
    expect(streams_of { change(hide_scores: "0") }).not_to be_empty
  end

  it "is ignored once the game plays or has ended" do
    %i[playing ended].each do |status|
      game.update!(status: status)
      change(mode: "quick", hide_scores: "1")
      expect(options).to include("mode" => "standard", "hide_scores" => false)
    end
  end

  it "is ignored when the last ready vote reached the lock first" do
    ada, bob = %w[Ada Bob].map { |name| create_player(game, name: name, last_seen_at: Time.current) }
    stale = Game.find(game.id)
    [ada, bob].each { |player| Game.find(game.id).vote_start!(player) }
    expect(stale).to be_waiting
    stale.change_options!(mode: "quick")
    expect(options).to include("mode" => "standard")
    expect(game).to be_playing
  end

  it "keeps the ready votes, the bots and the host" do
    ada = create_player(game, name: "Ada", last_seen_at: Time.current)
    create_player(game, name: "Bob", last_seen_at: Time.current)
    bot = game.add_bot!("hard")
    game.update!(host_player: ada)
    game.vote_start!(ada)
    before = game.reload.start_voters
    expect(before).to include(ada.id)
    change(mode: "quick")
    expect(game.reload).to have_attributes(start_voters: before, host_player_id: ada.id, status: "waiting")
    expect(game.players.bots.sole).to eq(bot)
  end

  # A started game plays by the options last picked.
  describe "the game that follows" do
    let!(:ada) { create_player(game, name: "Ada", last_seen_at: Time.current) }
    let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }

    def start_with(**changes)
      change(**changes)
      game.reload.start!
      bob.update!(score: 4)
      ada.update!(score: 5)
    end

    def win? = game.reload.quick_win?(ada.reload)

    it "ends First to 5 at 5" do
      start_with(mode: "quick")
      expect(win?).to be(true)
    end

    it "ends First to 5 with Win by 2 only on a 2-point lead" do
      change(mode: "quick")
      start_with(win_by_two: "1")
      expect(win?).to be(false)
      ada.update!(score: 6)
      expect(win?).to be(true)
    end

    it "plays on at 5 when the last pick was Standard" do
      change(mode: "quick")
      start_with(mode: "standard")
      expect(win?).to be(false)
    end
  end
end
