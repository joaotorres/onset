require "rails_helper"

# SPEC §8 Big screen, Announcement band; §8 Player screen, state 4 (Someone else claiming);
# DESIGN v12, Shared: Tokens, Caller shades: the call's announcement takes the caller's color.
RSpec.describe "The SET! call in the caller's color" do
  include Turbo::Broadcastable::TestHelper
  include StreamHelpers
  include CallerShadeTables

  include_context "games while playing"

  # Every shade docs/design-system.md, Shared: Tokens gives for the 8 presets.
  def shade_values = dark_strongs + light_rings + light_strongs

  let(:bot) { create_player(game, name: "Hard bot", bot_level: "hard", last_seen_at: Time.current) }

  def band = big_screen.at_css("#announcement")

  def classes(node) = node.css("*").to_a.push(node).flat_map { |n| n["class"].to_s.split }

  def yellow_classes(node) = classes(node).grep(/yellow/)

  def caller_style(node) = node["style"].to_s[/--caller:\s*(#\h{6})/, 1]

  # The node's markup with its own --caller and the dot's own color taken out: no hex is left.
  def hexes_left(node)
    copy = node.dup
    copy.remove_attribute("style")
    copy.css("span[style^='background-color']").each { |dot| dot.remove_attribute("style") }
    copy.to_html.scan(/#\h{6}\b/)
  end

  describe "the big screen's Claiming band" do
    it "carries the caller's color as --caller with no yellow, the words staying neutral" do
      game.try_claim!(bob)
      panel = band.at_css("[data-caller]")
      expect(panel).to be_present
      expect(caller_style(panel)).to eq(bob.color)
      expect(yellow_classes(band)).to be_empty
      expect(panel["class"]).to include("bg-(--caller-tint)", "ring-(--caller-ring)", "ring-2", "ring-inset")
      words = panel.at_css("p.font-display")
      expect(words.at_css("span")["class"]).to include("text-(--caller-strong)")
      expect(words["class"]).not_to include("caller")
      expect(panel.at_css("[data-countdown-target=ring]")["class"]).to include("stroke-(--caller-strong)")
      expect(panel.at_css("[data-countdown-target=display]")["class"]).to include("text-(--caller-strong)")
    end

    it "gives a bot caller its own color and the bot mark the name's shade" do
      game.try_claim!(bot)
      b = band
      expect(caller_style(b.at_css("[data-caller]"))).to eq(bot.color)
      expect(b.at_css("[data-bot-mark]")["class"]).to include("text-(--caller-strong)")
      expect(yellow_classes(b)).to be_empty
    end
  end

  describe "another player's screen" do
    it "carries the caller's color on the status panel and the SET! ring, the rest neutral" do
      game.try_claim!(bob)
      s = status
      panel = s.at_css("[data-status-slot] [data-caller]")
      set_slot = s.at_css("[data-set-slot][data-caller]")
      expect(caller_style(panel)).to eq(bob.color)
      expect(caller_style(set_slot)).to eq(bob.color)
      expect(yellow_classes(s.at_css("[data-status-slot]"))).to be_empty
      expect(yellow_classes(set_slot)).to be_empty

      expect(panel["class"]).to include("border-2", "border-(--caller-ring)", "bg-gray-900", "light:bg-white", "caller-tint-over")
      expect(panel.at_css("span[style]")["style"]).to include("background-color: #{bob.color}")
      expect(panel.at_css("span.font-bold")["class"]).to include("text-(--caller-strong)")
      expect(panel.at_css("p:last-child")["class"]).to include("text-gray-300", "light:text-gray-700")
      expect(set_slot.at_css("[data-countdown-target=ring]")["class"]).to include("stroke-(--caller-strong)")
      button = set_slot.at_css("#set_button")
      expect(button["class"]).to include("text-gray-200", "light:text-gray-800")
      expect(button.at_css("span:last-child")["class"]).to include("text-gray-400", "light:text-gray-600")
      expect(button["aria-label"]).to eq("SET! unavailable, Bob is claiming")
    end

    it "gives a bot caller its own color and leaves the panel's bot mark neutral" do
      game.try_claim!(bot)
      s = status
      expect(caller_style(s.at_css("[data-status-slot] [data-caller]"))).to eq(bot.color)
      expect(caller_style(s.at_css("[data-set-slot][data-caller]"))).to eq(bot.color)
      expect(s.at_css("[data-status-slot] [data-bot-mark]")["class"]).to include("text-gray-400", "light:text-gray-600")
    end
  end

  it "renders each of the 8 presets as its own --caller and no hex or shade elsewhere" do
    Player::PRESET_COLORS.each do |hex|
      game.release_claim! if game.claim_active?
      game.players.where(color: hex).where.not(id: bob.id).each { |p| p.update_column(:color, "#0000#{p.id.to_s.rjust(2, "0")}") }
      bob.update_column(:color, hex)
      game.try_claim!(bob.reload)
      b = band
      s = status
      nodes = [b.at_css("[data-caller]"), s.at_css("[data-status-slot] [data-caller]"), s.at_css("[data-set-slot][data-caller]")]
      expect(nodes.map { |n| caller_style(n) }).to all(eq(hex))
      expect(nodes.flat_map { |n| hexes_left(n) }).to be_empty
      body = b.to_html + s.to_html
      expect(shade_values.select { |v| body.downcase.include?(v.downcase) }).to be_empty
    end
  end

  describe "unchanged" do
    it "keeps the claiming rows solid yellow on both scoreboards" do
      game.try_claim!(bob)
      row = big_screen.css("#scoreboard li").find { |li| li.text.include?("Bob") }
      expect(row["class"]).to include("bg-yellow-400", "text-gray-950")
      expect(entry(status, "Bob")["class"]).to include("bg-yellow-400", "text-gray-950")
    end

    it "keeps the claimer's own screen yellow, with no caller color" do
      game.try_claim!(alice)
      s = status
      expect(s.at_css("[data-status-slot] [role=status]")["class"]).to include("bg-yellow-400")
      expect(s.at_css("[data-claim-block]")["class"]).to include("bg-yellow-400")
      expect(s.css("[data-caller]")).to be_empty
      expect(s.to_html).not_to include("--caller")
    end

    it "gives the No Set, Refused, flash and locked panels no caller color" do
      game.call_no_set!(bob)
      expect(band.to_html).not_to include("caller")
      expect(status.at_css("[data-status-slot]").to_html).not_to include("caller")

      game.update!(no_set_caller_id: nil, no_set_started_at: nil, no_set_voters: [], no_set_refuser_id: bob.id, no_set_refused_at: 1.second.ago)
      expect(band.to_html).not_to include("caller")
      expect(status.at_css("[data-status-slot]").to_html).not_to include("caller")

      game.update!(no_set_refuser_id: nil, no_set_refused_at: nil)
      %i[correct wrong expired].each do |result|
        claim = game.claims.create!(player: bob, result: result, card_ids: game.board.first(3), started_at: Time.current, resolved_at: Time.current)
        game.update!(flash_claim_id: claim.id)
        expect(band.to_html).not_to include("caller")
      end

      game.update!(flash_claim_id: nil)
      game.claims.create!(player: alice, result: :wrong, card_ids: [0, 1, 2], penalized: true, started_at: Time.current, resolved_at: Time.current)
      alice.update!(locked_until: 5.seconds.from_now)
      expect(status.at_css("[data-status-slot]").to_html).not_to include("caller")
    end
  end

  it "sends the same color in the room update as on a page load, with no new broadcast" do
    sent = {}
    sent[:big] = capture_turbo_stream_broadcasts("game:#{game.code}") do
      sent[:alice] = capture_turbo_stream_broadcasts("player:#{alice.id}") { game.try_claim!(bob) }
    end
    expect(sent[:big].map { |s| s["target"] }).to eq(%w[board scoreboard announcement start_button room_tile])
    expect(sent[:alice].map { |s| s["target"] }).to eq(["controller_status"])

    update_band = sent[:big].find { |s| s["target"] == "announcement" }.at_css("template")
    update_status = sent[:alice].first.at_css("template")
    expect(caller_style(update_band.at_css("[data-caller]"))).to eq(bob.color)
    expect(caller_style(update_status.at_css("[data-status-slot] [data-caller]"))).to eq(bob.color)
    expect(caller_style(update_status.at_css("[data-set-slot][data-caller]"))).to eq(bob.color)
    expect(caller_style(band.at_css("[data-caller]"))).to eq(bob.color)
    expect(caller_style(status.at_css("[data-status-slot] [data-caller]"))).to eq(bob.color)
  end
end
