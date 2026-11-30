require "rails_helper"

# SPEC.md, AI opponent > Adding a bot (Shown everywhere a player is); DESIGN v8, Shared: Rules added in v8,
# Components > Bot mark: the mark after a bot's name in every play and game over place.
RSpec.describe "The bot mark in play and game over" do
  let(:game) { Game.create! }
  let!(:alice) do
    post game_players_path(game.code), params: {player: {name: "Alice", color: Player::PRESET_COLORS[0]}}
    game.players.find_by!(name: "Alice").tap { |p| p.update_column(:last_seen_at, Time.current) }
  end
  let!(:bot) { game.add_bot!("hard") }

  before do
    game.start!
    game.update!(board: (0..11).to_a, deck: (12..80).to_a)
  end

  def big_screen
    get game_path(game.code)
    Nokogiri::HTML(response.body)
  end

  def player_screen
    get game_controller_path(game.code)
    Nokogiri::HTML(response.body).at_css("#controller_status")
  end

  def marks(node) = node.css("svg[role=img][aria-label=bot]")

  def bot_claims! = BotMoveJob.perform_now(bot, bot.reload.bot_timer)

  def bot_finds_a_set!
    bot_claims!
    BotSubmitJob.perform_now(game.reload.current_claim)
  end

  def row_named(rows, name) = rows.find { |li| li.text.include?(name) }

  describe "big screen" do
    it "marks the bot's rail row, gray-950 while it claims, and no person's" do
      bot_claims!
      rows = big_screen.css("#scoreboard li")
      bot_row = row_named(rows, "Hard bot")
      expect(marks(bot_row).size).to eq(1)
      expect(marks(bot_row).first["class"]).to include("text-gray-950", "size-[26px]")
      expect(marks(row_named(rows, "Alice"))).to be_empty
    end

    it "marks the Claiming band in the band's name color" do
      bot_claims!
      band = big_screen.at_css("#announcement")
      expect(band.text.squish).to include("Hard bot is calling SET!")
      expect(marks(band).first["class"]).to include("text-yellow-400", "light:text-yellow-800", "size-11")
    end

    it "marks the Correct band in its name color" do
      bot_finds_a_set!
      band = big_screen.at_css("#announcement")
      expect(band.text.squish).to include("Hard bot found a Set")
      expect(marks(band).first["class"]).to include("text-green-400", "light:text-green-700")
    end

    it "marks the ended headline and the podium" do
      bot.update_column(:score, 9)
      game.update!(status: :ended)
      board = big_screen.at_css("#board")
      expect(board.at_css("h2").text.squish).to eq("Hard bot wins")
      expect(marks(board.at_css("h2")).size).to eq(1)
      expect(marks(board).size).to eq(2)
    end
  end

  describe "player screen" do
    it "marks the bot's scoreboard entry, gray-950 while it claims, and the status panel" do
      bot_claims!
      s = player_screen
      entry = row_named(s.css("[data-scoreboard] li"), "Hard bot")
      expect(marks(entry).first["class"]).to include("text-gray-950")
      expect(marks(row_named(s.css("[data-scoreboard] li"), "Alice"))).to be_empty
      panel = s.at_css("[role=status]")
      expect(panel.text.squish).to include("Hard bot is calling SET!")
      expect(marks(panel).size).to eq(1)
    end

    it "marks the found-set banner" do
      bot_finds_a_set!
      banner = player_screen.at_css("[data-found-banner]")
      expect(banner.text.squish).to include("Hard bot found a Set")
      expect(marks(banner).size).to eq(1)
    end

    it "marks the winner line and the bot's standings row" do
      bot.update_column(:score, 9)
      game.update!(status: :ended)
      s = player_screen
      line = s.at_css("[data-winner-line]")
      expect(line.text.squish).to eq("★ Hard bot wins with 9")
      expect(marks(line).size).to eq(1)
      rows = s.css("[data-standings] li")
      expect(marks(row_named(rows, "Hard bot")).size).to eq(1)
      expect(marks(row_named(rows, "Alice"))).to be_empty
    end
  end
end
