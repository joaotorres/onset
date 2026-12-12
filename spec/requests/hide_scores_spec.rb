require "rails_helper"

# SPEC, Hide scores: no points number, score order or penalty sign in any page while the
# room is waiting or playing, and everything as in any room once it has ended.
RSpec.describe "Hide scores", type: :request do
  let(:game) { Game.create!(hide_scores: true) }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:cleo) { create_player(game, name: "Cleo", last_seen_at: Time.current) }

  def names(scoreboard) = scoreboard.css("li [data-name], li .truncate").map { |n| n.text.strip }.reject(&:empty?)

  def marks(node) = node.css("[role=img][aria-label='Score hidden']")

  describe "POST /games" do
    it "creates a Hide scores room with hide_scores=1" do
      post games_path, params: {hide_scores: "1"}
      expect(Game.last.hide_scores).to be true
    end

    it "creates a room with the option off for any other value or none" do
      post games_path
      expect(Game.last.hide_scores).to be false
      post games_path, params: {hide_scores: "0"}
      expect(Game.last.hide_scores).to be false
      post games_path, params: {hide_scores: "yes"}
      expect(Game.last.hide_scores).to be false
    end
  end

  describe "the player screen while playing" do
    before do
      game.start!
      alice.update!(score: 4)
      bob.update!(score: 9)
      cleo.update!(score: 2)
    end

    it "lists every player in join order, each score the hidden mark" do
      s = status
      rows = s.css("[data-scoreboard] li:not([data-scores-note])")
      expect(rows.map { |li| li.at_css("[data-name]").text.strip }).to eq(%w[Alice Bob Cleo])
      rows.each { |li| expect(marks(li).size).to eq(1) }
      expect(s.css("[data-score]").map { |e| e.text.strip }).to all(be_empty)
    end

    it "carries the Scores hidden note" do
      expect(status.text).to include("Scores hidden")
    end

    it "has no digit of a score, nor a penalty sign, in the page source" do
      get game_controller_path(game.code)
      status_html = doc.at_css("#controller_status").to_html
      expect(status_html).not_to match(/data-score[^>]*>\s*\d/)
      expect(status_html).not_to include("−1", "+1")
      expect(doc.at_css("[data-scoreboard]").text).not_to match(/\d/)
    end

    it "keeps the claiming row solid yellow and the Locked tag" do
      game.try_claim!(bob)
      bob_row = status.css("[data-scoreboard] li").find { |li| li.text.include?("Bob") }
      expect(bob_row["class"]).to include("bg-yellow-400")
      cleo.update!(locked_until: 5.seconds.from_now)
      cleo_row = status.css("[data-scoreboard] li").find { |li| li.text.include?("Cleo") }
      expect(cleo_row.text).to include("Locked")
    end

    it "reads Wrong! alone in the locked-out panel, with the usual lockout" do
      game.claims.create!(player: alice, started_at: 2.seconds.ago, resolved_at: Time.current, result: :wrong, penalized: true, card_ids: game.board.first(3))
      alice.update!(locked_until: 3.seconds.from_now)
      panel = status.at_css("[data-status-slot] p[role=status]")
      expect(panel.text.strip).to eq("Wrong!")
    end

    it "has no +1 in the Set found panel, nor in the page" do
      game.start!
      claim = game.claims.create!(player: bob, started_at: Time.current, result: :correct, card_ids: game.board.first(3), resolved_at: Time.current)
      game.update!(flash_claim_id: claim.id)
      get game_controller_path(game.code)
      expect(doc.at_css("[data-found-panel]").text.squish).to eq("Bob found a Set")
      expect(response.body).not_to include("+1")
    end
  end

  describe "the player screen while waiting" do
    # Ticket 216: the eye beside the waiting line is the one mark; the header and the top row drop the score slot.
    it "shows the hidden mark once, in the waiting line, with no score in the header or the top row" do
      alice.update!(score: 0)
      s = status
      expect(s.css("[data-hidden-score]").size).to eq(1)
      expect(s.at_css("[data-option-line] [data-hidden-score]")).to be_present
      expect(marks(s)).to be_empty
      expect(s.text).to include("Scores are hidden until the game ends")
      expect(s.text).not_to include("Scores hidden")
      header = s.at_css("header")
      # The room code (ticket 214) may hold digits: only the rest of the header is checked.
      header.at_css("[data-top-room-code]").remove
      expect(header.text).not_to include("Score")
      expect(header.css("[data-score]")).to be_empty
      expect(header.text).not_to match(/\d/)
      top_row = s.at_css("[data-waiting-top-row]")
      expect(top_row.text.squish).to eq("Alice")
      expect(top_row.css("[data-score]")).to be_empty
    end
  end

  describe "the big screen" do
    it "lists the rail in join order with marks and the note, waiting and playing" do
      bob.update!(score: 5)
      page = big_screen
      expect(page.css("#scoreboard li:not([data-scores-note])").map { |li| li.text[/Alice|Bob|Cleo/] }).to eq(%w[Alice Bob Cleo])
      expect(marks(page.at_css("#scoreboard")).size).to eq(3)
      expect(page.text).to include("Scores hidden")
      expect(page.text).to include("Scores are hidden until the game ends")
      expect(page.at_css("[data-hero-text]")["data-option-lines"]).to eq("1")
      game.start!
      bob.update!(score: 5)
      page = big_screen
      expect(page.css("#scoreboard li:not([data-scores-note])").map { |li| li.text[/Alice|Bob|Cleo/] }).to eq(%w[Alice Bob Cleo])
      expect(page.at_css("#scoreboard").text).not_to match(/\d/)
      expect(page.text).to include("Scores hidden")
      expect(page.text).not_to include("Scores are hidden until the game ends")
    end

    it "shows the Correct, Wrong and Time's up panels without a number" do
      game.start!
      correct = game.claims.create!(player: bob, started_at: Time.current, result: :correct, card_ids: game.board.first(3))
      wrong = game.claims.create!(player: bob, started_at: Time.current, result: :wrong, penalized: true, card_ids: game.board.first(3))
      expired = game.claims.create!(player: bob, started_at: Time.current, result: :expired, penalized: true, card_ids: [])
      [correct, wrong, expired].each do |claim|
        html = ApplicationController.render(partial: "games/announcement", locals: {game: game, flash_claim: claim})
        expect(html).not_to include("+1", "−1")
      end
      html = ApplicationController.render(partial: "games/announcement", locals: {game: game, flash_claim: wrong})
      expect(html).to include("Wrong!", "locked out for 3 seconds")
    end
  end

  describe "once the room has ended" do
    before do
      game.start!
      alice.update!(score: 4)
      bob.update!(score: 9)
      cleo.update!(score: 2)
      game.update!(status: :ended)
    end

    it "shows every score in score order on the big screen" do
      page = big_screen
      expect(page.text).to include("9 pts")
      expect(page.css("#scoreboard li:not([data-scores-note])").map { |li| li.text[/Alice|Bob|Cleo/] }).to eq(%w[Bob Alice Cleo])
      expect(page.text).not_to include("Scores hidden")
      expect(marks(page)).to be_empty
    end

    it "shows the standings, header and winner line on the player screen" do
      s = status
      expect(s.css("[data-row-score]").map { |e| e.text.strip }).to eq(%w[9 4 2])
      expect(s.text).to include("Bob wins with 9")
      expect(marks(s)).to be_empty
    end
  end

  describe "a room with the option off" do
    let(:game) { Game.create! }

    it "renders scores and no note, in score order" do
      game.start!
      bob.update!(score: 3)
      s = status
      expect(s.css("[data-score]").map { |e| e.text.strip }).to eq(%w[3 0 0])
      expect(s.text).not_to include("Scores hidden")
      expect(marks(big_screen)).to be_empty
    end

    it "keeps the waiting hero without an option line" do
      page = big_screen
      expect(page.text).not_to include("Scores are hidden")
      expect(page.at_css("[data-hero-text]")["data-option-lines"]).to be_nil
    end
  end
end
