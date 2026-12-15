require "rails_helper"

# SPEC, Forfeit > Everyone else's screens: a forfeited entry is greyed with a Forfeited tag
# in place of any Locked tag, keeping its place by score, on every scoreboard and the standings.
RSpec.describe "The Forfeited tag", type: :request do
  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:cleo) { create_player(game, name: "Cleo", last_seen_at: Time.current) }

  before { game.start! }

  def big_rows = big_screen.css("#scoreboard [data-score-row]")

  def big_row(name) = big_rows.find { |li| li.at_css("[data-score-name]").text.strip == name }

  def entries(s) = s.css("[data-scoreboard] li[class*='rounded-lg']")

  def entry(s, name) = entries(s).find { |li| li.at_css("[data-name]")&.text&.strip == name }

  def end_game = game.update!(status: :ended, board: [], deck: [], discard: [])

  # Varied scores and join orders: the forfeiter keeps its place whatever it is.
  [[0, 5, 2], [3, 3, 3], [9, 1, 4]].each do |scores|
    context "with scores #{scores.inspect}" do
      before do
        [alice, bob, cleo].zip(scores).each { |p, s| p.update!(score: s) }
        bob.update!(forfeited_at: Time.current)
      end

      it "keeps the forfeiter's place on the big screen, during play and once ended" do
        expected = game.players.reload.sort_by { |p| [-p.score, p.id] }.map(&:name)
        expect(big_rows.map { |li| li.at_css("[data-score-name]").text.strip }).to eq(expected)
        end_game
        expect(big_rows.map { |li| li.at_css("[data-score-name]").text.strip }).to eq(expected)
      end

      it "ranks the forfeiter by score in the game over standings" do
        end_game
        rows = status.css("[data-standings] li")
        expect(rows.map { |r| r.at_css("[data-name]").text.strip }).to eq(game.standings.map(&:name))
        expect(rows.find { |r| r.text.include?("Bob") }.at_css("[data-forfeited-tag]").text.strip).to eq("Forfeited")
        expect(rows.count { |r| r.at_css("[data-forfeited-tag]") }).to eq(1)
      end
    end
  end

  describe "the big screen" do
    it "renders the Forfeited pill, greyed, and no Locked pill, for a forfeited and locked row" do
      bob.update!(forfeited_at: Time.current, locked_until: 10.seconds.from_now)
      row = big_row("Bob")
      expect(row.at_css("[data-forfeited-tag]").text.strip).to eq("Forfeited")
      expect(row.at_css("[data-locked-tag]")).to be_nil
      expect(row["class"]).to include("text-muted")
      expect(row.at_css("[data-score-dot]")["class"]).to include("opacity-50")
      expect(big_row("Cleo").at_css("[data-forfeited-tag]")).to be_nil
    end

    it "still renders Locked on a locked, not forfeited, row" do
      cleo.update!(locked_until: 10.seconds.from_now)
      expect(big_row("Cleo").at_css("[data-locked-tag]").text.strip).to eq("Locked")
      expect(big_row("Cleo").at_css("[data-forfeited-tag]")).to be_nil
    end

    it "renders the pill in the ended rail and none on the podium" do
      [alice, bob, cleo].zip([5, 9, 7]).each { |p, s| p.update!(score: s) }
      bob.update!(forfeited_at: Time.current)
      end_game
      get game_path(game.code)
      expect(doc.css("#scoreboard [data-forfeited-tag]").size).to eq(1)
      expect(doc.css("[data-podium-bar] [data-forfeited-tag]")).to be_empty
      expect(doc.css("[data-podium-bar]").map(&:text).join).not_to include("Forfeited")
    end
  end

  describe "the player screen's play scoreboard" do
    it "tags a forfeited entry Forfeited, greyed, with no Locked tag" do
      bob.update!(forfeited_at: Time.current, locked_until: 10.seconds.from_now)
      li = entry(status, "Bob")
      expect(li.at_css("[data-forfeited-tag]").text.strip).to eq("Forfeited")
      expect(li.at_css("[data-forfeited-tag]")["class"]).to include("bg-gray-600", "text-white")
      expect(li.at_css("[data-locked-tag]")).to be_nil
      expect(li.at_css("[data-name]")["class"]).to include("text-muted", "light:text-gray-500")
      expect(li.at_css("span[style*='background-color']")["class"]).to include("opacity-45")
    end

    it "greys the own entry in secondary text" do
      alice.update!(forfeited_at: Time.current)
      li = entry(status, "Alice")
      expect(li.at_css("[data-forfeited-tag]")).to be_present
      expect(li.at_css("[data-name]")["class"]).to include("text-gray-400", "light:text-gray-600")
    end

    it "tags nothing for a player who has not forfeited" do
      expect(status.css("[data-forfeited-tag]")).to be_empty
    end

    context "in a Hide scores room" do
      let(:game) { Game.create!(hide_scores: true) }

      before do
        cleo.update!(score: 6)
        bob.update!(score: 1, forfeited_at: Time.current)
      end

      it "keeps the join-order place and the hidden-score mark, with the tag" do
        s = status
        expect(entries(s).map { |li| li.at_css("[data-name]").text.strip }).to eq(%w[Alice Bob Cleo])
        expect(entry(s, "Bob").at_css("[data-forfeited-tag]")).to be_present
        expect(entry(s, "Bob").css("[role=img][aria-label='Score hidden']")).to be_present
      end

      it "does the same on the big screen" do
        expect(big_rows.map { |li| li.at_css("[data-score-name]").text.strip }).to eq(%w[Alice Bob Cleo])
        expect(big_row("Bob").at_css("[data-forfeited-tag]")).to be_present
        expect(big_row("Bob").css("[role=img][aria-label='Score hidden']")).to be_present
      end
    end
  end

  describe "the game over standings" do
    it "tags no row and the centre block when no one forfeited" do
      end_game
      expect(status.css("[data-forfeited-tag]")).to be_empty
    end

    it "carries no tag in the centre block" do
      bob.update!(forfeited_at: Time.current)
      end_game
      s = status
      s.at_css("[data-standings]").remove
      expect(s.text).not_to include("Forfeited")
    end
  end
end
