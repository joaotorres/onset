require "rails_helper"

RSpec.describe "Games" do
  describe "GET /games/:code/controller while playing" do
    include_context "games while playing"

    it "lists every player by score, ties in join order" do
      alice.update!(score: 1)
      bob.update!(score: 3)
      cleo.update!(score: 1)
      names = entries(status).map { |li| li.at_css("[data-name]").text.strip }
      expect(names).to eq(%w[Bob Alice Cleo])
    end

    it "turns the claiming player's entry solid yellow" do
      game.try_claim!(bob)
      s = status
      expect(entry(s, "Bob")["class"]).to include("bg-yellow-400", "text-gray-950")
      expect(entry(s, "Cleo")["class"]).not_to include("bg-yellow-400")
    end

    it "tags a locked-out player's entry Locked" do
      bob.update!(locked_until: 5.seconds.from_now)
      s = status
      expect(entry(s, "Bob").text).to include("Locked")
      content = entry(s, "Bob").at_css("[data-entry-content]")
      expect(content["class"]).not_to include("opacity-")
      expect(content.element_children.first["class"]).to include("opacity-45")
      expect(content.at_css("[data-name]")["class"]).to include("text-muted", "light:text-gray-500")
      expect(content.at_css("[data-name]")["class"]).not_to include("opacity-")
      expect(entry(s, "Cleo").text).not_to include("Locked")
    end

    it "tints the player's own entry" do
      s = status
      expect(entry(s, "Alice")["class"]).to include("bg-gray-800", "border-gray-500")
      expect(entry(s, "Bob")["class"]).not_to include("bg-gray-800")
    end

    it "shows the cards left in the deck" do
      expect(status.text).to include("#{game.deck.size} cards left in the deck")
    end

    it "shows no Deck is empty pill, even for a room left with an empty deck" do
      game.update!(deck: [])
      expect(status.text).to include("0 cards left in the deck")
      expect(status.text).not_to include("Deck is empty")
    end

    it "outlines the cards dealt by the last replace" do
      game.update!(last_dealt: game.board.first(3))
      s = status
      game.board.each do |id|
        card = s.at_css("[data-card-id='#{id}']")
        expect(card["class"].include?("animate-arrive")).to eq(game.board.first(3).include?(id))
      end
    end

    it "outlines dealt cards on a read-only board too" do
      game.update!(last_dealt: [game.board.first])
      game.try_claim!(bob)
      expect(status.at_css("[data-card-id='#{game.board.first}']")["class"]).to include("animate-arrive")
    end

    it "shows no header during play" do
      expect(status.at_css("header")).to be_nil
    end

    it "keeps the header while waiting" do
      game.update!(status: :waiting)
      expect(status.at_css("header")).to be_present
    end

    it "fills the idle No Set pill purple-700 with white text" do
      no_set = buttons(status, "No Set").first
      expect(no_set["class"]).to include("bg-purple-700", "text-white")
      expect(no_set["disabled"]).to be_nil
    end

    it "keeps No Set enabled while locked out" do
      alice.update!(locked_until: 5.seconds.from_now)
      no_set = buttons(status, "No Set")
      expect(no_set).not_to be_empty
      expect(no_set.map { |b| b["disabled"] }).to all(be_nil)
    end

    it "offers no End game vote with the deck empty, only No Set" do
      game.update!(deck: [])
      expect(buttons(status, "End game")).to be_empty
      expect(status.text).not_to include("Deck empty")
      expect(buttons(status, "No Set")).not_to be_empty
    end

    it "offers no No Set during the player's own claim" do
      game.try_claim!(alice)
      s = status
      expect(s.text).to include("Your SET!")
      expect(buttons(s, "No Set")).to be_empty
    end

    it "keeps the 64px status slot, empty while idle" do
      slot = status.at_css("[data-status-slot]")
      expect(slot["class"]).to include("h-16")
      expect(slot.text.strip).to be_empty
    end

    it "fills the status slot with the caller's name while someone else claims" do
      game.try_claim!(bob)
      slot = status.at_css("[data-status-slot]")
      expect(slot.text.squish).to include("Bob is calling SET!")
      expect(slot.at_css("[data-caller][class*='border-(--caller-ring)']")["style"]).to include("--caller: #{bob.color}")
    end

    it "fills the status slot with the No Set panel and n/m agreed" do
      game.call_no_set!(bob)
      slot = status.at_css("[data-status-slot]")
      expect(slot.text.squish).to include("No Set called by Bob", "1/3 agreed")
    end

    [
      [:wrong, true, "Wrong! −1"],
      [:wrong, false, "Wrong!"],
      [:expired, true, "Time's up! −1"],
      [:expired, false, "Time's up!"]
    ].each do |result, penalized, text|
      it "fills the status slot red and shaking with \"#{text}\" when locked out after a #{result} claim that #{penalized ? "cost" : "cost no"} point" do
        game.claims.create!(player: alice, result: result, card_ids: [0, 1, 2], penalized: penalized, started_at: Time.current, resolved_at: Time.current)
        alice.update!(locked_until: 5.seconds.from_now)
        panel = status.at_css("[data-status-slot] > *")
        expect(panel.text.strip).to eq(text)
        expect(panel["class"]).to include("bg-red-950", "border-red-600", "animate-shake")
      end
    end

    it "looks up a locked-out player's failed claim once per render" do
      game.claims.create!(player: alice, result: :wrong, card_ids: [0, 1, 2], penalized: true, started_at: Time.current, resolved_at: Time.current)
      alice.update!(locked_until: 5.seconds.from_now)
      expect(claim_queries { status }).to eq(1)
    end

    it "looks up the lockout claim once during a No Set countdown while locked out" do
      game.claims.create!(player: alice, result: :wrong, card_ids: [0, 1, 2], penalized: true, started_at: Time.current, resolved_at: Time.current)
      alice.update!(locked_until: 5.seconds.from_now)
      game.call_no_set!(bob)
      expect(claim_queries(only: /"result" IN/) { status }).to eq(1)
    end

    it "looks up the lockout claim at most once during the block after a refusal" do
      game.claims.create!(player: alice, result: :wrong, card_ids: [0, 1, 2], penalized: true, started_at: Time.current, resolved_at: Time.current)
      alice.update!(locked_until: 5.seconds.from_now)
      game.update!(no_set_refuser_id: bob.id, no_set_refused_at: 1.second.ago)
      expect(claim_queries(only: /"result" IN/) { status }).to be <= 1
    end

    it "counts SET! down from the claim time while locked out" do
      locked_until = Game::CLAIM_TIMEOUT.seconds.from_now.change(usec: 0)
      alice.update!(locked_until: locked_until)
      slot = status.at_css("[data-set-slot]")
      expect(slot["data-countdown-duration-value"]).to eq(Game::CLAIM_TIMEOUT.to_s)
      expect(slot["data-countdown-started-at-value"]).to eq((locked_until - Game::CLAIM_TIMEOUT.seconds).iso8601)
      expect(slot.at_css("[data-countdown-target=display]").text.strip).to eq(Game::CLAIM_TIMEOUT.to_s)
    end

    [[true, Game::SHORT_LOCKOUT], [false, Game::CLAIM_TIMEOUT]].each do |penalized, length|
      it "counts SET! down over #{length} seconds after a claim that #{penalized ? "cost" : "cost no"} point" do
        game.claims.create!(player: alice, result: :wrong, card_ids: [0, 1, 2], penalized: penalized, started_at: Time.current, resolved_at: Time.current)
        locked_until = length.seconds.from_now.change(usec: 0)
        alice.update!(locked_until: locked_until)
        slot = status.at_css("[data-set-slot]")
        expect(slot["data-countdown-duration-value"]).to eq(length.to_s)
        expect(slot["data-countdown-started-at-value"]).to eq((locked_until - length.seconds).iso8601)
        expect(slot.at_css("[data-countdown-target=display]").text.strip).to eq(length.to_s)
      end
    end

    def found_by(player)
      claim = game.claims.create!(player: player, result: :correct, card_ids: game.board.first(3), started_at: Time.current, resolved_at: Time.current)
      game.update!(flash_claim_id: claim.id)
    end

    it "shows the Set found panel in the status slot with the finder and +1, covering nothing" do
      found_by(bob)
      s = status
      panel = s.at_css("[data-status-slot] [data-found-panel]")
      expect(panel.text.squish).to eq("Bob found a Set +1")
      # Read out through the screen's live region, not a role of its own (SPEC Shared: 8. Views & UX, Announcements).
      expect(panel["role"]).to be_nil
      expect(panel["data-announce"]).to eq("Bob found a Set, +1")
      expect(panel["class"]).to include("found-set-flash", "bg-green-950", "border-green-500", "light:bg-green-50", "light:border-green-600")
      expect(s.at_css("[data-found-banner]")).to be_nil
      expect(s.css("[data-found-panel] svg")).to be_empty
      expect(s.css(".absolute.inset-x-0")).to be_empty
    end

    it "reads You found a Set on the finder's own screen" do
      found_by(alice)
      expect(status.at_css("[data-found-panel]").text.squish).to eq("You found a Set +1")
    end

    it "shows the panel to a locked-out viewer with SET!'s lockout countdown running" do
      found_by(bob)
      alice.update!(locked_until: 10.seconds.from_now)
      s = status
      expect(s.at_css("[data-found-panel]").text.squish).to include("Bob found a Set")
      expect(s.at_css("[data-set-slot] [data-countdown-target=display]")).to be_present
    end

    it "shows no panel for another player's wrong claim" do
      claim = game.claims.create!(player: bob, result: :wrong, card_ids: game.board.first(3), started_at: Time.current, resolved_at: Time.current)
      game.update!(flash_claim_id: claim.id)
      expect(status.at_css("[data-found-panel]")).to be_nil
    end
  end
end
