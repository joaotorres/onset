require "rails_helper"

RSpec.describe TrackingHelper do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create!(mode: :quick) }
  let!(:alice) { create_player(game, name: "Alice") }
  let!(:bob) { create_player(game, name: "Bob") }

  def props(room = game, player = alice) = JSON.parse(helper.game_events_tag(room.reload, player)[/data-game-events-props-value="([^"]*)"/, 1].gsub("&quot;", '"'))

  # Starts the room on a known board holding a Set, with deck_left cards in the deck.
  def deal!(room, deck_left: 69)
    room.start! if room.waiting?
    room.reload.update!(board: (0..11).to_a, deck: (12..80).to_a.first(deck_left))
  end

  # A claim judged the game's way, its showing ended by the job that deals (and may end the room).
  def claim_and_submit!(room, player, ids)
    claim = room.reload.try_claim!(player)
    claim.submit!(ids.call(room.reload))
    ClearClaimFlashJob.perform_now(claim)
  end

  def find_set!(room, player) = claim_and_submit!(room, player, method(:set_ids))

  def wrong_claim!(room, player) = claim_and_submit!(room, player, method(:non_set_ids))

  describe "end_reason" do
    it "names a First to 5 room won at #{Game::QUICK_WIN_SCORE} points with cards left quick_win" do
      deal!(game)
      alice.update!(score: Game::QUICK_WIN_SCORE - 1)
      find_set!(game, alice)
      expect(game.reload).to be_ended
      expect(game.deck).not_to be_empty
      expect(props).to eq("mode" => "quick", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false, "player_count" => 2, "bot_count" => 0, "end_reason" => "quick_win", "is_tie" => false)
    end

    it "names a Win by 2 room won 6-4 at a found Set quick_win" do
      game.update!(win_by_two: true)
      deal!(game)
      alice.update!(score: 5)
      bob.update!(score: 4)
      find_set!(game, alice)
      expect(game.reload).to be_ended
      expect(props).to include("end_reason" => "quick_win", "is_tie" => false)
    end

    context "in a Win by 2 room at 6-4 after the runner-up's wrong claim" do
      before do
        game.update!(win_by_two: true)
        deal!(game)
        alice.update!(score: 6)
        bob.update!(score: 5)
        wrong_claim!(game, bob)
        expect(game.reload).to be_playing
        expect(bob.reload.score).to eq(4)
      end

      it "names the deck running out at a No Set deal deck_exhausted" do
        end_by_no_set_deal!(game)
        expect(game.reload).to be_ended
        expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => false)
      end

      it "names the deck running out at the runner-up's found Set deck_exhausted" do
        leave_in_deck!(game, 3)
        travel(Game::CLAIM_TIMEOUT.seconds + 1.second)
        find_set!(game, bob)
        expect(game.reload).to be_ended
        expect(bob.reload.score).to eq(5)
        expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => false)
      end
    end

    it "names a Standard room's deck running out deck_exhausted, at a No Set deal and at a found Set's deal" do
      game.update!(mode: :standard)
      deal!(game)
      end_by_no_set_deal!(game)
      expect(game.reload).to be_ended
      expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => true)

      room = Game.create!(mode: :standard)
      carol = create_player(room, name: "Carol")
      create_player(room, name: "Dave")
      deal!(room, deck_left: 3)
      find_set!(room, carol)
      expect(room.reload).to be_ended
      expect(props(room, carol)).to include("end_reason" => "deck_exhausted", "is_tie" => false)
    end

    it "names a First to 5 win at the very deal that empties the deck deck_exhausted" do
      deal!(game, deck_left: 3)
      alice.update!(score: Game::QUICK_WIN_SCORE - 1)
      find_set!(game, alice)
      expect(game.reload).to be_ended
      expect(game.quick_win?(alice.reload)).to be(true)
      expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => false)
    end

    it "names a two-player room ended by forfeit forfeit, even at a winning score" do
      deal!(game)
      alice.update!(score: Game::QUICK_WIN_SCORE)
      game.forfeit!(bob)
      expect(game.reload).to be_ended
      expect(props).to include("end_reason" => "forfeit")
    end

    it "names a room that played on after a forfeit and ran out of deck deck_exhausted" do
      room = Game.create!(mode: :standard)
      carol = create_player(room, name: "Carol")
      dave = create_player(room, name: "Dave")
      create_player(room, name: "Erin")
      deal!(room)
      room.forfeit!(carol)
      expect(room.reload).to be_playing
      end_by_no_set_deal!(room)
      expect(room.reload).to be_ended
      expect(props(room, dave)).to include("end_reason" => "deck_exhausted")
    end

    it "names a First to 5 or Win by 2 room's deck running out at a No Set deal deck_exhausted, whatever the scores" do
      [false, true].product([[0, 0], [3, 1], [5, 5], [6, 4], [7, 2]]).each do |win_by_two, (a, b)|
        room = Game.create!(mode: :quick, win_by_two: win_by_two)
        carol = create_player(room, name: "Carol")
        dave = create_player(room, name: "Dave")
        deal!(room)
        carol.update!(score: a)
        dave.update!(score: b)
        end_by_no_set_deal!(room)
        expect(room.reload).to be_ended
        expect(props(room, carol)).to include("end_reason" => "deck_exhausted", "is_tie" => a == b), "win_by_two #{win_by_two}, #{a}-#{b}"
      end
    end

    it "names a 5-5 tie at the deck's end in a First to 5 room deck_exhausted, never quick_win" do
      deal!(game, deck_left: 3)
      alice.update!(score: Game::QUICK_WIN_SCORE)
      bob.update!(score: Game::QUICK_WIN_SCORE - 1)
      find_set!(game, bob)
      expect(game.reload).to be_ended
      expect(props).to include("end_reason" => "deck_exhausted", "is_tie" => true)
    end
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

  it "carries hide_scores on the room's events" do
    game.update!(hide_scores: true)
    expect(props).to include("hide_scores" => true)
  end

  it "carries win_by_two on the room's events" do
    expect(props).to include("win_by_two" => false)
    game.update!(win_by_two: true)
    expect(props).to include("win_by_two" => true)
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
