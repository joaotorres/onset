require "rails_helper"

# SPEC Shared: 8. Views & UX, Announcements; §7 Hooks: one empty live region per game screen, outside every
# hook root, and each state's sentence in data-announce inside the hook root it belongs to.
RSpec.describe "Announcements", type: :request do
  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:cat) { create_player(game, name: "Cat", last_seen_at: Time.current) }

  let(:hook_ids) { %w[controller_status board scoreboard announcement start_button room_tile] }
  let(:live) { "[role=status], [role=alert], [aria-live]" }

  def sentences(root) = root.css("[data-announce]").map { |e| e["data-announce"] }

  def player_sentence
    get game_controller_path(game.code)
    found = sentences(doc.at_css("#controller_status"))
    expect(found.size).to be <= 1
    found.first.to_s
  end

  def band_sentence
    get game_path(game.code)
    found = sentences(doc.at_css("#announcement"))
    expect(found.size).to be <= 1
    found.first.to_s
  end

  def expect_one_region(path)
    get path
    regions = doc.css("[role=status]")
    expect(regions.size).to eq(1)
    region = regions.first
    expect(region.text).to eq("")
    expect(region["class"].split).to include("sr-only")
    expect(region.ancestors.map { |a| a["id"] }.compact & hook_ids).to be_empty
    expect(region.ancestors("main")).to be_present
  end

  def lock_out!(player, result:, penalized:, picks: 3)
    claim = game.claims.create!(player: player, started_at: 2.seconds.ago, resolved_at: Time.current,
      result: result, penalized: penalized, card_ids: game.board.first(picks))
    player.update!(locked_until: claim.lockout_seconds.seconds.from_now)
    game.update!(flash_claim_id: claim.id)
    claim
  end

  def find_set!(player)
    claim = game.claims.create!(player: player, started_at: Time.current, resolved_at: Time.current,
      result: :correct, card_ids: game.board.first(3))
    game.update!(flash_claim_id: claim.id)
  end

  describe "the live region" do
    it "is one per screen, empty, sr-only, inside main and outside every hook root, while waiting" do
      expect_one_region(game_controller_path(game.code))
      expect_one_region(game_path(game.code))
    end

    it "is the same mid-claim, and no live role sits inside the hook roots in any state" do
      game.start!
      [
        -> { game.try_claim!(alice) },
        -> { game.update!(claim_player_id: nil) && game.try_claim!(bob) },
        -> { game.update!(claim_player_id: nil) && game.call_no_set!(bob) },
        -> { game.refuse_no_set!(cat) }
      ].each do |step|
        step.call
        expect_one_region(game_controller_path(game.code))
        expect(doc.at_css("#controller_status").css(live)).to be_empty
        expect_one_region(game_path(game.code))
        expect(doc.at_css("#announcement").css(live)).to be_empty
      end
    end

    it "has no live role inside the hook roots while locked out, a Set shows or the game is over" do
      game.start!
      lock_out!(alice, result: :wrong, penalized: true)
      expect_one_region(game_controller_path(game.code))
      expect(doc.at_css("#controller_status").css(live)).to be_empty
      find_set!(bob)
      expect_one_region(game_controller_path(game.code))
      expect(doc.at_css("#controller_status").css(live)).to be_empty
      game.update!(status: :ended)
      expect_one_region(game_controller_path(game.code))
      expect(doc.at_css("#controller_status").css(live)).to be_empty
    end
  end

  describe "the player screen's sentence" do
    it "has no play sentence while waiting and at game over (ticket 238 gives them their own)" do
      expect(player_sentence).to eq("2 players in the room").or(eq("3 players in the room"))
      game.start!
      game.update!(status: :ended)
      expect(player_sentence).to start_with("Game over.")
    end

    context "while playing" do
      before { game.start! }

      it "is none while idle" do
        expect(player_sentence).to eq("")
      end

      it "is the claimer's own, once though the panel draws twice" do
        game.try_claim!(alice)
        expect(player_sentence).to eq("Your SET! Tap 3 cards")
      end

      it "names someone else claiming" do
        game.try_claim!(bob)
        expect(player_sentence).to eq("Bob is calling SET!")
      end

      it "names the No Set caller, whatever the vote count" do
        game.call_no_set!(bob)
        expect(player_sentence).to eq("No Set called by Bob")
        game.join_no_set!(cat)
        expect(player_sentence).to eq("No Set called by Bob")
      end

      it "names the refuser, or says You on the refuser's own screen" do
        game.call_no_set!(bob)
        game.refuse_no_set!(cat)
        expect(player_sentence).to eq("Cat says there's a Set")
        game.update!(no_set_refuser_id: alice.id)
        expect(player_sentence).to eq("You say there's a Set")
      end

      it "names the finder, or says You on the finder's own screen" do
        find_set!(bob)
        expect(player_sentence).to eq("Bob found a Set, +1")
        find_set!(alice)
        expect(player_sentence).to eq("You found a Set, +1")
      end

      it "reads the locked panel as it reads" do
        lock_out!(alice, result: :wrong, penalized: true)
        expect(player_sentence).to eq("Wrong! −1")
        lock_out!(alice, result: :wrong, penalized: false)
        expect(player_sentence).to eq("Wrong!")
        lock_out!(alice, result: :expired, penalized: true, picks: 2)
        expect(player_sentence).to eq("Time's up! −1")
        lock_out!(alice, result: :expired, penalized: false, picks: 0)
        expect(player_sentence).to eq("Time's up!")
      end
    end
  end

  describe "the big screen's sentence" do
    it "is none while waiting and the game over sentence once ended (ticket 238)" do
      expect(band_sentence).to eq("")
      game.start!
      game.update!(status: :ended)
      expect(band_sentence).to start_with("Game over.")
    end

    context "while playing" do
      before { game.start! }

      it "is none while idle" do
        expect(band_sentence).to eq("")
      end

      it "names the claimer, the No Set caller and the refuser" do
        game.try_claim!(bob)
        expect(band_sentence).to eq("Bob is calling SET!")
        game.update!(claim_player_id: nil)
        game.call_no_set!(bob)
        expect(band_sentence).to eq("Bob called No Set")
        game.refuse_no_set!(cat)
        expect(band_sentence).to eq("Cat says there's a Set")
      end

      it "names the finder" do
        find_set!(bob)
        expect(band_sentence).to eq("Bob found a Set, +1")
      end

      it "reads the Wrong and Time's up panels' headline, reason and point" do
        lock_out!(bob, result: :wrong, penalized: true)
        expect(band_sentence).to eq("Bob, Wrong! Not a Set, locked out for #{Game::SHORT_LOCKOUT} seconds, −1")
        lock_out!(bob, result: :expired, penalized: true, picks: 2)
        expect(band_sentence).to eq("Bob, Time's up! 2 cards picked, not 3, locked out for #{Game::SHORT_LOCKOUT} seconds, −1")
        lock_out!(bob, result: :expired, penalized: false, picks: 0)
        expect(band_sentence).to eq("Bob, Time's up! No cards picked, locked out for #{Game::CLAIM_TIMEOUT} seconds")
      end
    end
  end

  it "carries no countdown seconds, vote count, pick count or hint" do
    game.start!
    game.try_claim!(alice)
    # "Tap 3 cards" is the panel's words as it opens; the n/3 pick count and the live hint are left out.
    expect(player_sentence).not_to match(/\/3|\d+ ?s\b|agreed/)
    expect(band_sentence).not_to match(/\d/)
    game.update!(claim_player_id: nil)
    game.call_no_set!(bob)
    expect(player_sentence).not_to match(/\d|agreed/)
    expect(band_sentence).not_to match(/\d|agreed|Agree on your screen/)
  end

  context "in a Hide scores room" do
    let(:game) { Game.create!(hide_scores: true) }

    before { game.start! }

    it "has no +1 or −1 in any sentence while the game runs" do
      find_set!(bob)
      expect(player_sentence).to eq("Bob found a Set")
      expect(band_sentence).to eq("Bob found a Set")
      lock_out!(alice, result: :wrong, penalized: true)
      expect(player_sentence).to eq("Wrong!")
      expect(band_sentence).to eq("Alice, Wrong! Not a Set, locked out for #{Game::SHORT_LOCKOUT} seconds")
    end
  end
end
