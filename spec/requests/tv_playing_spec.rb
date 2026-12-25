require "rails_helper"

# SPEC, TV screen > What it shows, Playing, and How it updates, Swapped only when changed: the board and the deck
# line of a room in play.
RSpec.describe "TV screen playing", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create! }
  let(:people) { Array.new(2) { create_player(game, last_seen_at: Time.current) } }

  before do
    people
    game.start!
    game.update!(board: striped.first(12), deck: (0..80).to_a - striped.first(12))
  end

  # Every third card from 1, so every shape on the board is filled from a pattern.
  def striped = (1..80).step(3).to_a

  def tv
    get tv_room_path(game.code)
    doc
  end

  def expect_same_body
    get tv_state_path(game.code)
    first = response.body
    travel 1.second
    get tv_state_path(game.code)
    expect(response.body).to eq(first)
  end

  def deck_line(page) = page.at_css("[data-deck-count], [data-deck-line]").text.squish

  it "answers the same body while nothing changes: striped cards, a claim open, a deal just made" do
    expect_same_body
    claim = game.try_claim!(people.first)
    claim.pick!(game.board.first(2))
    expect_same_body
    claim.submit!(set_ids(game.reload))
    expect_same_body
    ClearClaimFlashJob.perform_now(claim)
    expect(game.reload.last_dealt.size).to eq(3)
    expect_same_body
    get tv_state_path(game.code)
    expect(response.body).to include("tv-arrival")
  end

  it "repeats no id in the page, with 18 striped cards" do
    game.update!(board: striped.first(18))
    ids = tv.css("[id]").map { |el| el["id"] }
    expect(ids.size).to be >= 18
    expect(ids.uniq).to eq(ids)
  end

  it "has the big screen's cards in the big screen's order" do
    big = big_screen.css("[data-board-card]").map { |card| name_in_classic(card.at_css(".sr-only")) }
    expect(tv.css(".tv-board > g").map { |g| g["aria-label"] }).to eq(big)
  end

  def name_in_classic(name)
    name.css(".cc-colorblind").each(&:remove)
    name.text
  end

  it "takes the palette from the cookie, Classic without one or with one it does not know" do
    expect(tv.at_css(".tv-board")["class"]).to eq("tv-board")
    cookies[:card_colors] = "sepia"
    expect(tv.at_css(".tv-board")["class"]).to eq("tv-board")
    cookies[:card_colors] = "colorblind"
    expect(tv.at_css(".tv-board")["class"]).to eq("tv-board tv-board-colorblind")
    expect(tv.at_css(".tv-board > g")["aria-label"]).to eq("one blue striped oval")
  end

  describe "the deck line" do
    it "is the big screen's count" do
      [69, 7, 1].each do |left|
        game.update!(deck: (39..80).to_a.concat((0..26).to_a).first(left))
        expect(deck_line(tv)).to eq("#{left} cards left in the deck")
        expect(deck_line(tv)).to eq(deck_line(big_screen))
      end
    end

    it "is the big screen's level in a Deck levels room, with its bars lit and no number" do
      game.update!(deck_levels: true)
      levels = [69, 40, 5].map do |left|
        game.update!(deck: (39..80).to_a.concat((0..26).to_a).first(left))
        page = tv
        lit = page.css("[data-deck-marker] [data-step=lit]").size
        marker = page.at_css("[data-deck-marker]")
        expect(marker["aria-hidden"]).to eq("true")
        expect(marker.css("[data-step]").size).to eq(3)
        expect(page.at_css(".tv-status").text).not_to match(/\d/)
        line = deck_line(page)
        big = big_screen
        expect(line).to eq(deck_line(big))
        expect(lit).to eq(big.css("[data-deck-marker] [data-step=lit]").size)
        [line, lit]
      end
      expect(levels).to eq([["Deck: beginning", 1], ["Deck: middle", 2], ["Deck: end", 3]])
    end
  end

  it "has no board and no deck line while waiting" do
    game.update!(status: :waiting, board: [], deck: [])
    page = tv
    expect(page.at_css(".tv-board")).to be_nil
    expect(page.at_css(".tv-status").text.strip).to eq("")
  end
end
