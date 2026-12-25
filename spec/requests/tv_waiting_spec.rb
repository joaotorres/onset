require "rails_helper"

# SPEC, TV screen > What it shows, Waiting: the big screen's waiting room with one line in place of Start game.
RSpec.describe "TV screen waiting", type: :request do
  let(:game) { Game.create! }

  def tv
    get tv_room_path(game.code)
    doc.at_css(".tv-wait")
  end

  def vote_line = tv.at_css(".tv-vote").text.squish

  it "shows a room with no players the hero and why it cannot start" do
    waiting = tv
    expect(waiting.text.squish).to include(
      "Scan to join, or open www.example.com and enter #{game.code}",
      "New to Set? The rules are at www.example.com/how-to-play"
    )
    expect(waiting.at_css(".tv-pills")).to be_nil
    expect(waiting.css(".tv-option-line")).to be_empty
    expect(waiting.at_css(".tv-vote").text.squish).to eq("Need at least 2 players")
  end

  it "says who picks the options in a room made on the TV screen, until the first join" do
    game.update!(first_joiner_hosts: true)
    expect(vote_line).to eq("The first to join picks the game options")
    sign_in_player
    expect(vote_line).to eq("Need at least 2 players")
  end

  it "has the big screen's QR" do
    tile = tv.at_css("[role=img][aria-label='QR code to join room #{game.code}']")
    expect(tile.at_css("svg path")["d"]).to eq(big_screen.at_css("[data-qr-tile] svg path")["d"])
  end

  it "has the big screen's option lines, each with a decorative mark" do
    game.update!(mode: :quick, hide_scores: true, deck_levels: true, win_by_two: true)
    lines = tv.css(".tv-option-line")
    expect(lines.map { |line| line.text.squish }).to eq(big_screen.css("[data-hero-option]").map { |line| line.text.squish })
    expect(lines.size).to eq(3)
    expect(lines.map { |line| line.at_css("svg")["aria-hidden"] }).to all(eq("true"))
  end

  it "shows who is ready, bots marked, and the count" do
    people = Array.new(5) { |i| create_player(game, name: "Person #{i + 1}") }
    bots = Array.new(3) { |i| create_player(game, name: "Bot #{i + 1}", bot_level: :easy) }
    people.first(3).each { |person| game.vote_start!(person) }

    pills = tv.css(".tv-pill")
    expect(pills.map { |pill| pill.at_css(".tv-pill-name").text }).to eq((people + bots).map(&:name))
    expect(pills.map { |pill| pill.at_css("[aria-label=ready]").present? }).to eq([true] * 3 + [false] * 2 + [true] * 3)
    expect(pills.map { |pill| pill.at_css("[aria-label=bot]").present? }).to eq([false] * 5 + [true] * 3)
    expect(vote_line).to eq("6 of 8 ready Tap I'm ready on your screen to start")
  end

  it "says why it cannot start, alone" do
    create_player(game)
    expect(vote_line).to eq("Need at least 2 players")

    game.players.destroy_all
    2.times { |i| create_player(game, name: "Bot #{i}", bot_level: :easy) }
    expect(vote_line).to eq("Need a person to play")
  end

  it "goes once the room starts" do
    2.times { create_player(game) }
    game.start!
    expect(tv).to be_nil
  end
end
