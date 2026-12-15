require "rails_helper"

# SPEC Shared: 8. Views & UX, Announcements (the game's start and end and the waiting room, ticket 238):
# the room's status in data-announce-status on each hook root, and the waiting and game over sentences.
RSpec.describe "Start and end announcements", type: :request do
  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }

  def sentences(root) = root.css("[data-announce]").map { |e| e["data-announce"] }

  def player_sentence
    get game_controller_path(game.code)
    found = sentences(doc.at_css("#controller_status"))
    expect(found.size).to be <= 1
    found.first.to_s
  end

  def big_sentence
    get game_path(game.code)
    found = sentences(doc.at_css("#announcement"))
    expect(found.size).to be <= 1
    found.first.to_s
  end

  def finish!(scores)
    scores.each { |player, score| player.update!(score: score) }
    game.update!(status: :ended)
  end

  describe "data-announce-status" do
    it "equals the game's status on both hook roots, waiting, playing and ended" do
      create_player(game, name: "Bob", last_seen_at: Time.current)
      %i[waiting playing ended].each do |status|
        game.update!(status: status)
        get game_controller_path(game.code)
        expect(doc.at_css("#controller_status")["data-announce-status"]).to eq(status.to_s)
        get game_path(game.code)
        expect(doc.at_css("#announcement")["data-announce-status"]).to eq(status.to_s)
      end
    end
  end

  describe "the waiting room, player screen" do
    it "says it is waiting for more players when alone" do
      expect(player_sentence).to eq("Waiting for more players to join")
    end

    it "reads the room's size before the vote, bots counted, for every size" do
      game.add_bot!("hard")
      expect(player_sentence).to eq("2 players in the room")
      create_player(game, name: "Bob", last_seen_at: Time.current)
      expect(player_sentence).to eq("3 players in the room")
      create_player(game, name: "Cat", last_seen_at: Time.current)
      expect(player_sentence).to eq("4 players in the room")
    end

    it "reads the voted line after the player's own vote, as the line counts it" do
      bob = create_player(game, name: "Bob", last_seen_at: Time.current)
      create_player(game, name: "Cat", last_seen_at: Time.current)
      game.add_bot!("hard")
      game.update!(start_voters: [alice.id])
      expect(player_sentence).to eq("Ready, waiting for 2 more")
      game.update!(start_voters: [alice.id, bob.id])
      expect(player_sentence).to eq("Ready, waiting for 1 more")
    end

    it "does not change when another player votes before the player's own" do
      bob = create_player(game, name: "Bob", last_seen_at: Time.current)
      create_player(game, name: "Cat", last_seen_at: Time.current)
      before_vote = player_sentence
      game.update!(start_voters: [bob.id])
      expect(player_sentence).to eq(before_vote)
      expect(before_vote).to eq("3 players in the room")
    end

    it "carries no score and the big screen none while waiting" do
      create_player(game, name: "Bob", last_seen_at: Time.current)
      expect(player_sentence).not_to match(/score|point/i)
      expect(big_sentence).to eq("")
    end
  end

  describe "game over" do
    let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }

    before { game.start! }

    it "reads the winner on both screens, and You win on the winner's own" do
      finish!(bob => 9, alice => 4)
      expect(player_sentence).to eq("Game over. Bob wins with 9")
      expect(big_sentence).to eq("Game over. Bob wins")
      finish!(alice => 9, bob => 4)
      expect(player_sentence).to eq("Game over. You win with 9")
      expect(big_sentence).to eq("Game over. Alice wins")
    end

    it "reads a tie on both screens" do
      finish!(alice => 7, bob => 7)
      expect(player_sentence).to eq("Game over. Tied for first at 7")
      expect(big_sentence).to eq("Game over. It's a tie")
    end

    it "keeps the sentence when another player votes Play again before the player's own" do
      finish!(bob => 9, alice => 4)
      game.update!(start_voters: [bob.id])
      expect(player_sentence).to eq("Game over. Bob wins with 9")
    end

    it "reads the voted line after the player's own vote, as the line counts it" do
      cat = create_player(game, name: "Cat", last_seen_at: Time.current)
      create_player(game, name: "Dan", last_seen_at: Time.current)
      finish!(bob => 9, alice => 4)
      [[[alice], 3], [[alice, bob], 2], [[alice, bob, cat], 1]].each do |voters, left|
        game.update!(start_voters: voters.map(&:id))
        expect(player_sentence).to eq("Ready, waiting for #{left} more")
        expect(doc.text).to include("waiting for #{left} more")
      end
    end

    it "carries no check mark or score in a Hide scores room" do
      game.update!(hide_scores: true)
      finish!(bob => 9, alice => 4)
      game.update!(start_voters: [alice.id])
      expect(player_sentence).to eq("Ready, waiting for 1 more")
      expect(player_sentence).not_to match(/✓|\d+ (points|pts)|with/)
    end

    it "leaves the big screen's sentence after a Play again vote" do
      finish!(bob => 9, alice => 4)
      game.update!(start_voters: [alice.id])
      expect(big_sentence).to eq("Game over. Bob wins")
    end

    it "names a bot winner as it is, without the bot mark" do
      game.update!(status: :waiting)
      bot = game.add_bot!("hard")
      game.update!(status: :playing)
      finish!(bot => 9, alice => 4, bob => 1)
      expect(player_sentence).to eq("Game over. #{bot.name} wins with 9")
      expect(big_sentence).to eq("Game over. #{bot.name} wins")
    end

    it "reads every sole-winner score" do
      [0, 5, 12, 27].each do |score|
        finish!(bob => score, alice => score - 1)
        expect(player_sentence).to eq("Game over. Bob wins with #{score}")
      end
    end

    context "in a Hide scores room" do
      let(:game) { Game.create!(hide_scores: true) }

      it "carries the winner's score, as the revealed screen does" do
        finish!(bob => 9, alice => 4)
        expect(player_sentence).to eq("Game over. Bob wins with 9")
      end

      it "carries no score while waiting" do
        game.update!(status: :waiting)
        expect(player_sentence).not_to match(/\d+ (points|pts)|with/)
      end
    end
  end
end
