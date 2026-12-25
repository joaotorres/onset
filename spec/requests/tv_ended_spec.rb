require "rails_helper"

# SPEC, TV screen > What it shows, Ended: the big screen's podium with one line in place of Play again.
RSpec.describe "TV screen ended", type: :request do
  let(:game) { Game.create! }

  # The room ended, its players named by `scores`; a name with "bot" in it is a bot's. Returns the players by name.
  def end_with(scores)
    players = scores.to_h do |name, score|
      [name, create_player(game, name: name, score: score, last_seen_at: Time.current, bot_level: (:easy if name.include?("bot")))]
    end
    game.reload.update!(status: :ended, board: [], deck: [], discard: [])
    players
  end

  def tv
    get tv_room_path(game.code)
    doc.at_css(".tv-ended")
  end

  def headline = tv.at_css("h2")
  def vote_line = tv.at_css(".tv-vote").text.squish

  # What one podium column says on either screen, in the same words.
  def podium(screen, column)
    screen.css(column).map do |node|
      {
        text: node.text.squish,
        star: node.text.include?("★"),
        bot: node.at_css("[aria-label=bot]").present?,
        color: node.at_css("[style*=background]")["style"][/#\h{8}/]
      }
    end
  end

  def expect_same_podium
    columns = podium(tv, ".tv-podium-column")
    expect(columns).to eq(podium(big_screen, "[data-podium-column]"))
    columns
  end

  it "names the winner over the big screen's podium, second, first, third" do
    end_with("Alex" => 9, "Priya" => 6, "Medium bot" => 5, "Jonas" => 2)
    expect(tv.text.squish).to start_with("Game over Alex wins")
    columns = expect_same_podium
    expect(columns.map { |column| column[:text] }).to eq(["Priya 6 pts #2", "★ Alex 9 pts #1", "Medium bot 5 pts #3"])
    expect(columns.map { |column| column[:bot] }).to eq([false, false, true])
  end

  it "marks a bot that won in the headline too, as the big screen does" do
    end_with("Easy bot" => 5, "Alex" => 1)
    expect(headline.text.squish).to eq("Easy bot wins")
    expect(headline.at_css("[aria-label=bot]")).to be_present
    expect(expect_same_podium.size).to eq(2)
  end

  it "says a tie in the big screen's words, both first and none starred" do
    end_with("Alex" => 7, "Priya" => 7, "Sam" => 4)
    expect(headline.text.squish).to eq("It's a tie")
    expect(headline.text.squish).to eq(big_screen.at_css("#board h2").text.squish)
    columns = expect_same_podium
    expect(columns.map { |column| column[:text][/#\d/] }).to eq(%w[#1 #1 #3])
    expect(columns.map { |column| column[:star] }).to eq([false] * 3)
  end

  it "takes the smaller headline from 9 characters, never for a tie" do
    {"Al" => false, "Eightish" => false, "Nineishes" => true, "W" * 20 => true}.each do |name, long|
      game.players.destroy_all
      end_with(name => 5, "Sam" => 1)
      expect(headline["class"].split.include?("tv-ended-headline-long")).to be(long), name
    end

    game.players.destroy_all
    end_with("Bartholomew Nakamura" => 5, "Alexandria Pemberton" => 5)
    expect(headline["class"].split).not_to include("tv-ended-headline-long")
  end

  it "shows Hide scores rooms their scores" do
    game.update!(hide_scores: true)
    end_with("Alex" => 9, "Priya" => 6)
    expect(tv.text.squish).to include("Alex 9 pts", "Priya 6 pts")
  end

  describe "the vote line" do
    it "counts who is left once someone has voted, never who left the room" do
      players = end_with("Alex" => 9, "Priya" => 6, "Sam" => 5, "Jonas" => 2)
      players["Jonas"].update!(last_seen_at: 1.hour.ago)
      expect(vote_line).to eq("Tap Play again on your screen")

      game.reload.vote_play_again!(players["Alex"])
      expect(vote_line).to eq("Tap Play again on your screen waiting for 2 more")

      game.reload.vote_play_again!(players["Priya"])
      expect(vote_line).to eq("Tap Play again on your screen waiting for 1 more")

      # The last one left without voting: nobody to wait for, though only a vote starts the next game.
      players["Sam"].update!(last_seen_at: 1.hour.ago)
      expect(vote_line).to eq("Tap Play again on your screen")
    end

    it "goes with the podium once everyone has voted" do
      players = end_with("Alex" => 9, "Priya" => 6)
      players.each_value { |player| game.reload.vote_play_again!(player) }
      expect(tv).to be_nil
      expect(doc.at_css(".tv-board")).to be_present
    end
  end

  it "is not there while waiting or playing" do
    2.times { create_player(game, last_seen_at: Time.current) }
    expect(tv).to be_nil
    game.reload.start!
    expect(tv).to be_nil
  end
end
