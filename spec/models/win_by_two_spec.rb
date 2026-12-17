require "rails_helper"

# SPEC Win by 2: a First to 5 room with the option ends only with a lead of Game::WIN_BY_MARGIN.
RSpec.describe "Win by 2 rule" do
  let(:game) { Game.create!(mode: :quick, win_by_two: true).tap(&:start!) }
  let!(:alice) { create_player(game, name: "Alice") }
  let!(:bob) { create_player(game, name: "Bob") }
  let(:carol) { create_player(game, name: "Carol") }

  # Alice's and Bob's scores, and any other player named by its let, such as carol: 5.
  def scores(a, b, **others)
    alice.update!(score: a)
    bob.update!(score: b)
    others.each { |name, score| public_send(name).update!(score: score) }
  end

  it "has the columns, off by default" do
    expect(Game.create!.win_by_two).to be false
    expect(Game.columns_hash["win_by_two"]).to have_attributes(default: false, null: false)
    expect(GameResult.columns_hash["win_by_two"]).to have_attributes(default: false, null: false)
    expect(Game::WIN_BY_MARGIN).to eq(2)
  end

  describe "#quick_win?" do
    def win?(player) = game.reload.quick_win?(player.reload)

    it "is false in a Standard room at any score" do
      game.update!(mode: :standard)
      scores(9, 0)
      expect(win?(alice)).to be false
    end

    it "is true at 5 whatever the others have without Win by 2" do
      game.update!(win_by_two: false)
      scores(5, 5)
      expect(win?(alice)).to be true
      scores(5, 4)
      expect(win?(alice)).to be true
      scores(4, 0)
      expect(win?(alice)).to be false
    end

    it "needs 5 points and a 2-point lead with Win by 2" do
      scores(5, 4)
      expect(win?(alice)).to be false
      scores(6, 5)
      expect(win?(alice)).to be false
      scores(6, 4)
      expect(win?(alice)).to be true
      scores(7, 5)
      expect(win?(alice)).to be true
      scores(5, 3)
      expect(win?(alice)).to be true
      scores(4, 2)
      expect(win?(alice)).to be false
    end

    it "counts every other player, a bot included" do
      bot = game.players.create!(name: "Bot", color: game.free_colors.first, bot_level: :easy, score: 5)
      scores(6, 0)
      expect(win?(alice)).to be false
      bot.update!(score: 4)
      expect(win?(alice)).to be true
    end

    it "counts a forfeited player's frozen score" do
      scores(6, 0, carol: 5)
      game.forfeit!(carol)
      expect(carol.reload).to be_forfeited
      expect(win?(alice)).to be false
      carol.update!(score: 4)
      expect(win?(alice)).to be true
      (0..8).each do |frozen|
        carol.update!(score: frozen)
        expect(win?(alice)).to be(frozen <= 4), "Carol forfeited at #{frozen}"
      end
    end
  end

  describe "ending at the deal that follows a correct Set" do
    def find_set_as(player, own_score, other_score)
      player.update!(score: own_score - 1)
      (game.players - [player]).each { |p| p.update!(score: other_score) }
      find_set(player)
    end

    # The player finds a Set on a fresh board; the block runs during its showing, before the deal.
    def find_set(player)
      game.update!(board: (0..11).to_a, deck: (12..80).to_a)
      game.try_claim!(player).submit!(set_ids(game.reload))
      yield if block_given?
      ClearClaimFlashJob.perform_now(game.reload.flash_claim)
      game.reload
    end

    it "plays on at 5-4 and ends at 6-4" do
      expect(find_set_as(alice, 5, 4)).to be_playing
      expect(find_set_as(alice, 6, 4)).to be_ended
    end

    it "plays on at 6-5 and ends at 7-5" do
      expect(find_set_as(alice, 6, 5)).to be_playing
      expect(find_set_as(alice, 7, 5)).to be_ended
    end

    it "plays on at 6 against a forfeited player's 5 and ends at 7" do
      scores(5, 3, carol: 5)
      game.forfeit!(carol)
      expect(find_set(alice)).to be_playing
      expect(alice.reload.score).to eq(6)
      expect(find_set(alice)).to be_ended
      expect(alice.reload.score).to eq(7)
    end

    it "ends when the finder forfeits during their own Set's showing at a winning lead" do
      scores(5, 4, carol: 4)
      showing = find_set(alice) do
        game.forfeit!(alice)
        expect(game.reload).to be_playing
      end
      expect(alice.reload).to be_forfeited
      expect(alice.score).to eq(6)
      expect(showing).to be_ended
    end

    it "does not end when a penalty opened the lead, until the leader's next Set" do
      alice.update!(score: 5)
      bob.update!(score: 3)
      expect(game.reload).to be_playing
      expect(find_set_as(bob, 4, 5)).to be_playing
    end

    it "ends at 5-4 in a First to 5 room without Win by 2" do
      game.update!(win_by_two: false)
      expect(find_set_as(alice, 5, 4)).to be_ended
    end

    it "lets the deck running out end it, a tie included" do
      alice.update!(score: 4)
      bob.update!(score: 4)
      game.update!(board: (0..11).to_a, deck: [])
      game.try_claim!(alice).submit!(set_ids(game.reload))
      ClearClaimFlashJob.perform_now(game.reload.flash_claim)
      expect(game.reload).to be_ended
    end
  end

  describe "the result row" do
    it "copies the room's win_by_two" do
      user = User.create!(email_address: "ada@example.com")
      alice.update!(user_id: user.id)
      game.update!(status: :ended)
      expect(user.game_results.sole.win_by_two).to be true
    end
  end
end
