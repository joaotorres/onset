require "rails_helper"

# SPEC.md §11, Everyone else sees the picks, live; Shared: 7. Realtime, Streams and
# Screens ignore broadcasts older than what they show.
RSpec.describe "Picks shown live" do
  include Turbo::Broadcastable::TestHelper
  include StreamHelpers

  let(:game) {
    Game.create!.tap { |g| g.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: []) }
  }
  let!(:bob) { create_player(game, name: "Bob", color: "#2ECC71") }
  let(:alice) { sign_in_player }
  let(:claim) { game.try_claim!(alice) }
  let(:streams) { ["game:#{game.code}", "player:#{alice.id}", "player:#{bob.id}"] }

  def pick(ids, claim: self.claim) = patch(game_claim_path(game.code, claim.id), params: {card_ids: ids}, as: :json)

  # Every stream's broadcasts while the block runs, by stream name.
  def capture(names = streams, &block)
    results = {}
    runner = names.reverse.reduce(block) do |inner, name|
      -> { results[name] = capture_turbo_stream_broadcasts(name, &inner) }
    end
    runner.call
    results
  end

  def targets(list) = list.map { |s| s["target"] }

  def ringed(node) = node.css("[data-pick-ring]")

  # Positions on the board of the cards that carry the ring, in board order.
  def ringed_positions(node, selector)
    node.css(selector).each_with_index.select { |card, _| card["data-pick-ring"] }.map(&:last)
  end

  describe "a pick that changes the stored picks" do
    it "sends the big screen's board and every other person's status, and nothing to the claimer or a bot" do
      bot = create_player(game, name: "Bot", bot_level: "hard", color: presets[4])
      claim
      sent = capture(streams + ["player:#{bot.id}"]) { pick([0, 5]) }

      expect(targets(sent["game:#{game.code}"])).to eq(["board"])
      expect(targets(sent["player:#{bob.id}"])).to eq(["controller_status"])
      expect(sent["player:#{alice.id}"]).to be_empty
      expect(sent["player:#{bot.id}"]).to be_empty
    end

    it "rings exactly the picked cards in the claimer's color, with nothing a screen reader reads" do
      claim
      sent = capture { pick([0, 5]) }
      board = sent["game:#{game.code}"].first.at_css("template").children
      status = sent["player:#{bob.id}"].first.at_css("template").children

      expect(ringed_positions(board, "[data-board-card]")).to eq([0, 5])
      expect(ringed_positions(status, "[data-card-id]")).to eq([0, 5])
      [board, status].each do |node|
        expect(ringed(node).map { |w| w["style"] }).to all(include("--caller: #E74C3C"))
        expect(ringed(node).flat_map { |w| w.xpath(".//@*[starts-with(name(), 'aria-')] | @*[starts-with(name(), 'aria-')]") }).to be_empty
        expect(ringed(node).map { |w| w["title"] }).to all(be_nil)
      end
      expect(status.css("[aria-pressed]")).to be_empty
    end

    it "removes a ring on an unpick and leaves none when unpicked to none" do
      claim
      pick([0, 5])
      sent = capture { pick([0]) }
      expect(ringed_positions(sent["game:#{game.code}"].first.at_css("template").children, "[data-board-card]")).to eq([0])

      sent = capture { pick([]) }
      expect(ringed(sent["game:#{game.code}"].first.at_css("template").children)).to be_empty
      expect(ringed(sent["player:#{bob.id}"].first.at_css("template").children)).to be_empty
    end

    it "keeps three picks ringed after Submit is tapped, until the claim resolves" do
      claim
      pick(set_ids(game))
      get game_path(game.code)
      expect(ringed(doc.at_css("#board")).size).to eq(3)
    end

    it "shows a found-set banner still on screen, as a room update keeps it" do
      claim
      game.reload
      claim.submit!(set_ids(game))
      claim_two = game.reload.try_claim!(bob)
      sent = capture { claim_two.pick!([game.reload.board.first]) }
      expect(sent["player:#{alice.id}"].first.to_html).to include("found a Set")
    end
  end

  describe "a pick that changes nothing" do
    it "sends nothing for the same picks" do
      claim
      pick([0, 5])
      sent = capture { pick([0, 5]) }
      expect(sent.values).to all(be_empty)
    end

    it "sends nothing for an invalid selection" do
      claim
      [[99], [1, 1], [0, 1, 2, 3]].each do |ids|
        sent = capture { pick(ids) }
        expect(sent.values).to all(be_empty)
      end
    end

    it "sends nothing for a claim that is no longer current" do
      claim
      game.reload
      claim.expire!
      sent = capture { pick([0]) }
      expect(sent.values).to all(be_empty)
    end

    it "sends nothing, answering 403, for a player who does not hold the claim" do
      bobs = game.try_claim!(bob)
      alice
      sent = capture { pick([0], claim: bobs) }
      expect(response).to have_http_status(:forbidden)
      expect(sent.values).to all(be_empty)
    end

    it "sends nothing for a request refused with 429" do
      claim
      allow(ActionController::Base.cache_store).to receive(:increment).and_return(10_000)
      sent = capture { pick([0, 5]) }
      expect(response).to have_http_status(:too_many_requests)
      expect(sent.values).to all(be_empty)
    end
  end

  describe "a claim's start and end" do
    it "opens with no ring on the other screens, and the first pick adds it" do
      alice
      sent = capture { post game_claims_path(game.code) }
      expect(sent["game:#{game.code}"].flat_map { |s| ringed(s.at_css("template").children).to_a }).to be_empty
      expect(sent["player:#{bob.id}"].flat_map { |s| ringed(s.at_css("template").children).to_a }).to be_empty

      sent = capture { pick([0], claim: game.reload.current_claim) }
      expect(ringed_positions(sent["game:#{game.code}"].first.at_css("template").children, "[data-board-card]")).to eq([0])
    end

    it "carries no ring in the broadcasts that resolve it, and no pick broadcast follows" do
      claim
      pick(set_ids(game))
      sent = capture { post submit_game_claim_path(game.code, claim.id), params: {card_ids: set_ids(game)}, as: :json }
      expect(sent.values.flatten.flat_map { |s| ringed(s.at_css("template").children).to_a }).to be_empty
      expect(targets(sent["game:#{game.code}"]).count("board")).to eq(1)

      sent = capture { pick([0]) }
      expect(sent.values).to all(be_empty)
    end

    it "carries no ring when the time runs out, wrong or expired" do
      claim
      pick(non_set_ids(game))
      sent = capture { ExpireClaimJob.perform_now(claim) }
      expect(sent.values.flatten.flat_map { |s| ringed(s.at_css("template").children).to_a }).to be_empty
    end
  end

  describe "a page load mid-claim" do
    it "rings the stored picks on the big screen, in the claimer's color" do
      claim.pick!([0, 5])
      get game_path(game.code)
      expect(ringed_positions(doc, "#board [data-board-card]")).to eq([0, 5])
      expect(ringed(doc).map { |w| w["style"] }).to all(include("--caller: #E74C3C"))
    end

    it "gives the claimer's own screen the blue ring and aria-pressed, and no pick ring" do
      claim.pick!([0, 5])
      get game_controller_path(game.code)
      expect(ringed(doc)).to be_empty
      expect(doc.css("[aria-pressed='true']").size).to eq(2)
      expect(doc.css("[data-card-id='0']").first["class"]).to include("ring-blue-400")
    end

    it "rings the picks for another player, a locked-out one too" do
      claim.pick!([0, 5])
      bob.update!(locked_until: 10.seconds.from_now)
      bobs_screen = ApplicationController.render(partial: "players/controller_status", locals: {player: bob, game: game.reload})
      shown = Nokogiri::HTML.fragment(bobs_screen)
      expect(ringed_positions(shown, "[data-card-id]")).to eq([0, 5])
    end

    it "draws no ring in a player screen state with no running claim" do
      sign_in_player(name: "Cy", color: presets[4])
      get game_controller_path(game.code)
      expect(ringed(doc)).to be_empty

      game.call_no_set!(game.players.find_by!(name: "Cy"))
      get game_controller_path(game.code)
      expect(ringed(doc)).to be_empty

      game.players.find_by!(name: "Cy").update!(locked_until: 10.seconds.from_now)
      game.update!(no_set_started_at: nil, no_set_caller_id: nil)
      get game_controller_path(game.code)
      expect(ringed(doc)).to be_empty
    end
  end

  describe "a bot's claim" do
    let(:room) { Game.create! }
    let!(:person) { create_player(room, name: "Pat", last_seen_at: Time.current) }
    let!(:bot) { room.add_bot!("hard") }

    before do
      room.start!
      room.update!(board: (0..11).to_a, deck: (12..80).to_a)
    end

    it "rings its three cards in its color on every screen once opened, and none after it submits" do
      sent = capture(["game:#{room.code}", "player:#{person.id}"]) { BotMoveJob.perform_now(bot, bot.reload.bot_timer) }
      board = sent["game:#{room.code}"].find { |s| s["target"] == "board" }.at_css("template").children
      status = sent["player:#{person.id}"].last.at_css("template").children

      expect(ringed(board).size).to eq(3)
      expect(ringed(status).size).to eq(3)
      expect(ringed(board).map { |w| w["style"] }).to all(include("--caller: #{bot.color}"))

      sent = capture(["game:#{room.code}", "player:#{person.id}"]) { BotSubmitJob.perform_now(room.reload.current_claim) }
      expect(sent.values.flatten.flat_map { |s| ringed(s.at_css("template").children).to_a }).to be_empty
    end
  end

  describe "versions" do
    it "carry the claim's updated_at while it runs, newer with each pick" do
      claim
      first = capture { pick([0]) }
      claim.reload
      expect(version(first["game:#{game.code}"].first)).to eq(micros(claim.updated_at))
      expect(version(first["player:#{bob.id}"].first)).to eq(micros(claim.updated_at))
      expect(micros(claim.updated_at)).to be > micros(game.reload.updated_at)

      second = capture { pick([0, 5]) }
      expect(version(second["game:#{game.code}"].first)).to be > version(first["game:#{game.code}"].first)
      expect(version(second["player:#{bob.id}"].first)).to be > version(first["player:#{bob.id}"].first)
    end

    it "carry the claim's too on the claimer's own screen" do
      claim.pick!([0])
      get game_controller_path(game.code)
      expect(doc.at_css("#controller_status")["data-version"].to_i).to eq(micros(claim.reload.updated_at))
    end

    it "carry what they carried with no running claim" do
      alice
      get game_path(game.code)
      expect(doc.at_css("#board")["data-version"].to_i).to eq(micros(game.reload.updated_at))
      get game_controller_path(game.code)
      newest = [game, *game.players].map(&:updated_at).max
      expect(doc.at_css("#controller_status")["data-version"].to_i).to eq(micros(newest))
    end
  end
end
