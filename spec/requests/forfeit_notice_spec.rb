require "rails_helper"

# SPEC Forfeit, The notice; DESIGN v29: the band's Forfeited panel and the status slot's notice, which take only
# the empty band and the idle slot, carry the fade from forfeited_at and the sentence for the live region.
RSpec.describe "The forfeit notice", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:cat) { create_player(game, name: "Cat", last_seen_at: Time.current) }
  let!(:dan) { create_player(game, name: "Dan", last_seen_at: Time.current) }

  before { game.start! }

  # The clock at an offset from now, to the microsecond (travel truncates it to the second).
  def later(seconds, &) = travel_to(Time.current + seconds, with_usec: true, &)

  def band = big_screen.at_css("#announcement")

  def slot = status.at_css("[data-status-slot]")

  def notice = slot.at_css("[data-forfeit-notice]")

  def band_panel = band.at_css("[data-band-panel='forfeited']")

  def flash!(result, player: bob)
    claim = game.claims.create!(player: player, started_at: 2.seconds.ago, resolved_at: Time.current,
      result: result, penalized: true, card_ids: game.board.first(3))
    game.update!(flash_claim_id: claim.id)
  end

  describe "the big screen's band" do
    it "shows the Forfeited panel where the empty text was, for the room's forfeiter" do
      game.forfeit!(bob)
      panel = band_panel
      expect(panel.at_css("[data-band-headline]").text.squish).to eq("Bob forfeited")
      expect(panel["data-announce"]).to eq("Bob forfeited")
      expect(band.at_css("[data-band-idle]")).to be_nil
      expect(band["data-off-play"]).to be_nil
    end

    it "has the flag circle, no ring, bot mark, number or subline" do
      game.forfeit!(bob)
      panel = band_panel
      expect(panel.at_css("[data-band-flag][aria-hidden='true'] svg")).to be_present
      expect(panel.css("[data-band-ring] [data-band-seconds], [data-bot-mark], [data-band-points], [data-band-subline]")).to be_empty
      expect(panel["role"]).to be_nil
      expect(panel.at_css("[role=status]")).to be_nil
    end

    it "carries the fade and its clock from forfeited_at" do
      game.forfeit!(bob)
      later(2.seconds) do
        expect(band_panel["class"].split).to include("forfeit-notice-fade")
        expect(band_panel["style"]).to match(/\Aanimation-delay: -(2\.\d{3})s\z/)
      end
    end

    it "is the same in a Hide scores room" do
      game.update!(hide_scores: true)
      game.forfeit!(bob)
      expect(band_panel["data-announce"]).to eq("Bob forfeited")
    end

    it "gives way to every other panel and returns once they end" do
      game.forfeit!(bob)
      game.try_claim!(cat)
      expect(band.at_css("[data-band-panel]")["data-band-panel"]).to eq("claiming")
      game.release_claim!
      expect(band_panel).to be_present

      game.call_no_set!(cat)
      expect(band.at_css("[data-band-panel]")["data-band-panel"]).to eq("no-set")
      game.cancel_no_set!

      flash!(:wrong, player: cat)
      expect(band.at_css("[data-band-panel]")["data-band-panel"]).to eq("result")
      game.update!(flash_claim_id: nil)
      expect(band_panel).to be_present
    end

    it "shows the Claiming panel over it, and what is left of it after the result" do
      game.forfeit!(bob)
      game.try_claim!(cat)
      expect(band_panel).to be_nil
      game.release_claim!
      later(3.seconds) { expect(band_panel["style"]).to match(/-3\.\d{3}s/) }
      later(5.5.seconds) { expect(band_panel).to be_nil }
      later(5.5.seconds) { expect(band.at_css("[data-band-idle]")).to be_present }
    end

    it "shows the later of two forfeits" do
      game.forfeit!(bob)
      later(2.seconds) { game.forfeit!(cat) }
      later(6.seconds) { expect(band_panel["data-announce"]).to eq("Cat forfeited") }
    end

    it "shows none once the forfeit ends the room, or after 5 s" do
      game.forfeit!(bob)
      later(5.1.seconds) { expect(band_panel).to be_nil }
      game.forfeit!(cat)
      game.forfeit!(dan)
      expect(game.reload).to be_ended
      expect(band_panel).to be_nil
    end
  end

  describe "the player screen's status slot" do
    it "shows the notice with the forfeiter's dot and name on idle" do
      game.forfeit!(bob)
      panel = notice
      expect(panel.text.squish).to eq("Bob forfeited")
      expect(panel.at_css("span[style*='background-color: #{bob.color}']")).to be_present
      expect(panel["data-announce"]).to eq("Bob forfeited")
      expect(panel["role"]).to be_nil
      expect(panel.at_css("[role=status]")).to be_nil
    end

    it "carries the fade and its clock from forfeited_at" do
      game.forfeit!(bob)
      later(3.seconds) do
        expect(notice["class"].split).to include("forfeit-notice-fade")
        expect(notice["style"]).to match(/\Aanimation-delay: -(3\.\d{3})s\z/)
      end
    end

    it "leaves SET!, the pill, the board and the Forfeit control as on idle" do
      game.forfeit!(bob)
      s = status
      expect(s.at_css("#set_button")).to be_present
      expect(s.at_css("[data-pill-slot]")).to be_present
      expect(s.at_css("#forfeit_button")).to be_present
    end

    it "shows nothing after 5 s, and none of their own to the forfeiter" do
      game.forfeit!(bob)
      later(5.1.seconds) { expect(notice).to be_nil }
    end

    it "never shows the forfeiter their own notice" do
      game.forfeit!(alice)
      expect(status.at_css("[data-forfeit-notice]")).to be_nil
    end

    it "keeps the claim and No Set panels, the refused panel and a locked-out viewer's own panel first" do
      game.forfeit!(bob)
      game.try_claim!(cat)
      expect(notice).to be_nil
      expect(slot.text).to include("is calling SET!")
      game.release_claim!

      game.call_no_set!(cat)
      expect(notice).to be_nil
      game.cancel_no_set!

      alice.update!(locked_until: 3.seconds.from_now)
      expect(notice).to be_nil
      expect(slot.text).to include("Wrong!")
    end

    it "shows a found Set's panel first" do
      game.forfeit!(bob)
      claim = game.claims.create!(player: cat, started_at: 2.seconds.ago, resolved_at: Time.current, result: :correct, card_ids: game.board.first(3))
      game.update!(flash_claim_id: claim.id)
      expect(notice).to be_nil
      expect(slot.text).to include("found a Set")
    end

    it "keeps the refused panel first" do
      game.forfeit!(bob)
      game.call_no_set!(cat)
      game.refuse_no_set!(dan)
      expect(notice).to be_nil
      expect(slot.text).to include("says there's a Set")
    end

    it "shows a later forfeiter's notice above a forfeited viewer's Forfeited state, which stays" do
      game.forfeit!(alice)
      expect(notice).to be_nil
      game.forfeit!(bob)
      s = status
      expect(s.at_css("[data-forfeit-notice]").text.squish).to eq("Bob forfeited")
      expect(s.at_css("[data-forfeited]").text).to include("You forfeited")
      # The viewer's own sentence is the one the live region reads, as for their other panels.
      expect(s.css("[data-announce]").map { |n| n["data-announce"] }).to eq(["You forfeited"])
    end

    it "is the same in a Hide scores room" do
      game.update!(hide_scores: true)
      game.forfeit!(bob)
      expect(notice.text.squish).to eq("Bob forfeited")
    end

    it "shows none when the forfeit ends the room" do
      game.forfeit!(bob)
      game.forfeit!(cat)
      game.forfeit!(dan)
      expect(game.reload).to be_ended
      expect(status.at_css("[data-forfeit-notice]")).to be_nil
    end
  end
end
