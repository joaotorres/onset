require "rails_helper"

# SPEC, TV screen > What it shows, Playing: the announcement band with every panel the big screen has, in the same
# words for the same game, and the same body while nothing changes (How it updates).
RSpec.describe "TV screen announcement band", type: :request do
  include ActiveSupport::Testing::TimeHelpers
  include CallerShadeTables

  let(:game) { Game.create! }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:cat) { create_player(game, name: "Cat", last_seen_at: Time.current) }
  let!(:dan) { create_player(game, name: "Dan", last_seen_at: Time.current) }
  let(:bot) { create_player(game, name: "Hard bot", bot_level: "hard", last_seen_at: Time.current) }

  before do
    bot
    game.start!
  end

  def band
    get tv_state_path(game.code)
    Nokogiri::HTML5.fragment(response.body).at_css(".tv-band")
  end

  def words(node) = [node.text.squish, node.css("[data-bot-mark]").size]

  # The TV's panel, checked against the big screen's: the same panel, words and bot mark.
  def expect_big_screens_words
    tv = band
    big = big_screen.at_css("#announcement")
    expect(words(tv)).to eq(words(big))
    expect(tv.at_css("[data-ring-from]").present?).to eq(big.at_css("[data-controller=countdown]").present?)
    expect(tv.at_css("[data-band-flag]").present?).to eq(big.at_css("[data-band-flag]").present?)
    tv.text.squish
  end

  def flash!(result, player: bob, **attrs)
    claim = game.claims.create!({player: player, started_at: 2.seconds.ago, resolved_at: Time.current,
                                 result: result, penalized: true, card_ids: game.board.first(3)}.merge(attrs))
    game.update!(flash_claim_id: claim.id)
  end

  describe "says the big screen's words" do
    it "when no panel shows" do
      expect(expect_big_screens_words).to eq("Spot a Set? Hit SET! on your screen.")
    end

    it "for a claim, a person's and a bot's" do
      game.try_claim!(bob)
      expect(expect_big_screens_words).to eq("15 Bob is calling SET!")
      game.release_claim!
      game.try_claim!(bot)
      expect(expect_big_screens_words).to eq("15 Hard bot is calling SET!")
      expect(band.css("[data-bot-mark]").size).to eq(1)
    end

    it "for No Set as votes come, and for its refusal" do
      game.call_no_set!(bob)
      expect(expect_big_screens_words).to eq("15 Bob called No Set Agree on your screen, or find one first 1/3 agreed")
      game.join_no_set!(cat)
      expect(expect_big_screens_words).to include("2/3 agreed")
      game.refuse_no_set!(dan)
      expect(expect_big_screens_words).to eq("15 Dan says there's a Set No Set is back when the ring runs out")
    end

    it "for a found Set, a person's and a bot's" do
      flash!(:correct)
      expect(expect_big_screens_words).to eq("Bob found a Set +1")
      flash!(:correct, player: bot)
      expect(expect_big_screens_words).to eq("Hard bot found a Set +1")
    end

    it "for a wrong claim and a time's up, whatever it held and cost" do
      said = [[:wrong, 3], [:expired, 0], [:expired, 1], [:expired, 2]].product([true, false]).map do |(result, picks), penalized|
        flash!(result, penalized: penalized, card_ids: game.board.first(picks))
        expect_big_screens_words
      end
      expect(said).to eq([
        "Bob · Wrong! Not a Set · locked out for 3 seconds −1",
        "Bob · Wrong! Not a Set · locked out for 15 seconds",
        "Bob · Time's up! No cards picked · locked out for 3 seconds −1",
        "Bob · Time's up! No cards picked · locked out for 15 seconds",
        "Bob · Time's up! 1 card picked, not 3 · locked out for 3 seconds −1",
        "Bob · Time's up! 1 card picked, not 3 · locked out for 15 seconds",
        "Bob · Time's up! 2 cards picked, not 3 · locked out for 3 seconds −1",
        "Bob · Time's up! 2 cards picked, not 3 · locked out for 15 seconds"
      ])
    end

    it "for a forfeit" do
      game.forfeit!(cat)
      expect(expect_big_screens_words).to eq("Cat forfeited")
    end

    it "with no point in a Hide scores room" do
      game.update!(hide_scores: true)
      flash!(:correct)
      expect(expect_big_screens_words).to eq("Bob found a Set")
      flash!(:wrong)
      expect(expect_big_screens_words).to eq("Bob · Wrong! Not a Set · locked out for 3 seconds")
    end

    it "for the panel that comes first when several could show" do
      game.forfeit!(cat)
      expect(expect_big_screens_words).to eq("Cat forfeited")
      game.call_no_set!(bob)
      expect(expect_big_screens_words).to include("Bob called No Set")
      game.refuse_no_set!(dan)
      expect(expect_big_screens_words).to include("says there's a Set")
      game.try_claim!(dan)
      expect(expect_big_screens_words).to include("Dan is calling SET!")
      flash!(:wrong)
      expect(expect_big_screens_words).to include("Bob · Wrong!")
    end
  end

  it "shows only while playing, and is no live region" do
    game.try_claim!(bob)
    node = band
    expect(node.to_html).not_to match(/data-announce|aria-live|role="(status|alert)"/)
    game.update!(status: :waiting, claim_player_id: nil, claim_started_at: nil)
    expect(band).to be_nil
  end

  describe "answers the same body seconds apart" do
    def expect_same_body
      start = Time.current
      bodies = [0, 0.4, 1.3, 2.6].map do |seconds|
        travel_to(start + seconds, with_usec: true)
        get tv_state_path(game.code)
        response.body
      end
      expect(bodies.uniq.size).to eq(1)
      expect(bodies.first).to match(/data-(ring|fade)-from="\d{13}"/)
    end

    {
      "a claim" => -> { game.try_claim!(bob) },
      "a No Set call" => -> { game.call_no_set!(bob) },
      "a refusal" => -> { game.call_no_set!(bob) && game.refuse_no_set!(dan) },
      "a found Set" => -> { flash!(:correct) },
      "a forfeit" => -> { game.forfeit!(cat) }
    }.each do |name, state|
      it "during #{name}" do
        instance_exec(&state)
        expect_same_body
      end
    end
  end

  it "stamps each countdown and fade with its own moment and length" do
    ms = ->(time) { (time.to_r * 1000).to_i.to_s }
    ring = -> { band.at_css("[data-ring-from]").then { |r| [r["data-ring-from"], r["data-ring-for"]] } }
    fade = -> { band.then { |b| [b["data-fade"], b["data-fade-from"], b["data-fade-for"]] } }

    game.forfeit!(cat)
    expect(fade.call).to eq(["tv-fade-notice", ms.call(cat.reload.forfeited_at), "5000"])
    game.call_no_set!(bob)
    expect(ring.call).to eq([ms.call(game.reload.no_set_started_at), "15000"])
    game.refuse_no_set!(dan)
    expect(ring.call).to eq([ms.call(game.reload.no_set_refused_at), "15000"])
    game.try_claim!(bob)
    expect(ring.call).to eq([ms.call(game.reload.claim_started_at), "15000"])
    flash!(:correct)
    expect(fade.call).to eq(["tv-fade-found", ms.call(game.reload.flash_claim.resolved_at), "3000"])
    flash!(:wrong)
    expect(fade.call).to eq([nil, nil, nil])
  end

  describe "the caller's shades" do
    # Out of the presets, as a room has each color once.
    before { [cat, dan, bot].each_with_index { |player, i| player.update_columns(color: "#01010#{i}") } }

    def claiming_style(color)
      bob.update_columns(color: color)
      game.reload.try_claim!(bob)
      style = band["style"]
      expect(response.body).not_to include("color-mix")
      game.release_claim!
      style
    end

    it "are the design system's dark ones for each preset" do
      Player::PRESET_COLORS.zip(dark_strongs).each do |color, strong|
        rgb = color.scan(/\h\h/).map(&:hex).join(", ")
        expect(claiming_style(color)).to eq("--tint: rgba(#{rgb}, 0.1); --ring: #{color}; --strong: #{strong}")
      end
    end

    it "are mixed the same way for a color outside them" do
      {"#000000" => "#4D4D4D", "#ffffff" => "#FFFFFF", "#0A64c8" => "#5493D9"}.each do |color, strong|
        expect(claiming_style(color)).to end_with("--ring: #{color}; --strong: #{strong}")
      end
    end
  end
end
