require "rails_helper"

RSpec.describe TrackingHelper do
  let(:game) { Game.create!(mode: :quick) }
  let!(:alice) { create_player(game, name: "Alice") }
  let!(:bob) { create_player(game, name: "Bob") }

  def props = JSON.parse(helper.game_events_tag(game.reload, alice)[/data-game-events-props-value="([^"]*)"/, 1].gsub("&quot;", '"'))

  it "names the end of a quick game won at #{Game::QUICK_WIN_SCORE} points" do
    alice.update!(score: Game::QUICK_WIN_SCORE)
    game.update!(status: :ended)
    expect(props).to eq("mode" => "quick", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false, "player_count" => 2, "bot_count" => 0, "end_reason" => "quick_win", "is_tie" => false)
  end

  it "counts the bots among the players, waiting, playing and ended" do
    game.add_bot!("easy")
    game.add_bot!("hard")
    expect(props).to eq("mode" => "quick", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false, "player_count" => 4, "bot_count" => 2)
    game.start!
    expect(props).to include("player_count" => 4, "bot_count" => 2)
    game.update!(status: :ended)
    expect(props).to include("player_count" => 4, "bot_count" => 2)
  end

  it "makes the first person the reporter, never a bot first in join order" do
    room = Game.create!
    bot = room.add_bot!("easy")
    carol = create_player(room, name: "Carol")
    dave = create_player(room, name: "Dave")
    expect(room.standings.first).to eq(bot)
    expect(helper.game_events_tag(room, carol)).to include('data-game-events-reporter-value="true"')
    expect(helper.game_events_tag(room, dave)).to include('data-game-events-reporter-value="false"')
  end

  it "keeps a person the reporter when a bot leads the standings" do
    bot = game.add_bot!("hard")
    bot.update!(score: 3)
    expect(helper.game_events_tag(game, alice)).to include('data-game-events-reporter-value="true"')
  end

  it "names a standard game's end the deck running out, never a vote" do
    [alice, bob].each(&:seen!)
    game.update!(mode: :standard, status: :ended)
    expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => true)
  end

  it "carries hide_scores on the room's events" do
    game.update!(hide_scores: true)
    expect(props).to include("hide_scores" => true)
  end

  it "carries win_by_two on the room's events" do
    expect(props).to include("win_by_two" => false)
    game.update!(win_by_two: true)
    expect(props).to include("win_by_two" => true)
  end

  it "names a Win by 2 game the deck ended at 6-5 deck_exhausted, and 6-4 quick_win" do
    game.update!(win_by_two: true, status: :ended)
    alice.update!(score: 6)
    bob.update!(score: 5)
    expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => false)
    bob.update!(score: 4)
    expect(props).to include("end_reason" => "quick_win")
  end

  it "names a game ended by forfeit forfeit, even at a winning score, and one the deck ended otherwise" do
    game.start!
    alice.update!(score: Game::QUICK_WIN_SCORE)
    game.forfeit!(bob)
    expect(props).to include("end_reason" => "forfeit")

    room = Game.create!(mode: :standard).tap(&:start!)
    carol = create_player(room, name: "Carol", last_seen_at: Time.current)
    create_player(room, name: "Dave", last_seen_at: Time.current)
    create_player(room, name: "Erin", last_seen_at: Time.current)
    room.forfeit!(carol)
    expect(room.reload).to be_playing
    room.update!(status: :ended)
    expect(helper.game_events_tag(room, carol)).not_to include("forfeit")
  end

  it "never names a tie quick_win" do
    alice.update!(score: 5)
    bob.update!(score: 5)
    game.update!(status: :ended)
    expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => true)
  end

  it "carries deck_levels on the room's events" do
    game.update!(deck_levels: true)
    expect(props).to include("deck_levels" => true)
  end

  context "in a Hide scores room" do
    before { game.update!(hide_scores: true) }

    it "makes the first non-bot player in join order the reporter, whatever the scores" do
      bob.update!(score: 3)
      expect(helper.game_events_tag(game, alice)).to include('data-game-events-reporter-value="true"')
      expect(helper.game_events_tag(game, bob)).to include('data-game-events-reporter-value="false"')
      bob.update!(score: 8)
      expect(helper.game_events_tag(game, alice)).to include('data-game-events-reporter-value="true"')
    end

    it "makes the top of the standings the reporter once the room has ended" do
      bob.update!(score: 3)
      game.update!(status: :ended)
      expect(helper.game_events_tag(game, bob)).to include('data-game-events-reporter-value="true"')
      expect(helper.game_events_tag(game, alice)).to include('data-game-events-reporter-value="false"')
    end
  end

  it "makes only the player at the top of the standings the reporter" do
    bob.update!(score: 2)
    expect(helper.game_events_tag(game, bob)).to include('data-game-events-reporter-value="true"')
    expect(helper.game_events_tag(game, alice)).to include('data-game-events-reporter-value="false"')
  end
end
