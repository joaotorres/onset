require "rails_helper"

# SPEC, TV screen > How it updates, Countdowns and fades: the band's ring and fades run in the browser from the
# server's moments, corrected with /clock, so no swap starts one again and a wrong TV clock changes nothing.
RSpec.describe "TV screen band clock", type: :system do
  include_context "tv polls"

  let(:tv_speed) { 4 }
  let(:game) { Game.create! }
  let(:people) { Array.new(3) { create_player(game, last_seen_at: Time.current) } }

  before do
    people
    game.start!
  end

  def seconds_shown = find(".tv-ring-seconds").text.to_i

  # The seconds the ring says are gone.
  def ring_gone = page.evaluate_script("parseFloat(document.querySelector('.tv-ring-left').style.strokeDashoffset)") / (2 * Math::PI * 45) * 15

  def mark_room = page.execute_script("document.querySelector('.tv-room').kept = true")

  def room_kept? = page.evaluate_script("document.querySelector('.tv-room').kept === true")

  def flash!(result, ago: 0)
    claim = game.claims.create!(player: people.first, started_at: 5.seconds.ago, resolved_at: Time.current - ago,
      result: result, card_ids: game.board.first(3))
    game.update!(flash_claim_id: claim.id)
  end

  describe "the countdown" do
    it "runs with no state change, and a pick's swap does not restart it" do
      claim = game.try_claim!(people.first)
      visit tv_room_path(game.code)
      wait_for_polls(1)
      mark_room
      before = seconds_shown
      gone = ring_gone
      expect(page).to have_css(".tv-ring-seconds", exact_text: (before - 1).to_s, wait: 5)
      expect(ring_gone).to be > gone
      expect(room_kept?).to be(true)

      claim.pick!([game.board.first])
      expect(page).to have_css("[data-claim-border=pick]", wait: 5)
      expect(room_kept?).to be(false)
      elapsed = Time.current - game.reload.claim_started_at
      expect(ring_gone).to be_within(1).of(elapsed)
      expect(seconds_shown).to be_within(1).of((15 - elapsed).ceil)
    end

    it "runs for a claim made while the band was empty" do
      visit tv_room_path(game.code)
      expect(page).to have_css(".tv-band-idle")
      wait_for_polls(1)
      game.try_claim!(people.first)
      expect(page).to have_css(".tv-ring-seconds", exact_text: "14", wait: 5)
      expect(ring_gone).to be_between(1, 2.1)
    end

    # [seconds since the start, the digits, the ring's seconds gone]
    [[20, 0, 15], [-20, 15, 0]].each do |ago, digits, gone|
      it "stops at #{digits} for a claim started #{ago} seconds ago" do
        game.try_claim!(people.first)
        game.update!(claim_started_at: ago.seconds.ago)
        visit tv_room_path(game.code)
        wait_for_polls(1)
        expect(seconds_shown).to eq(digits)
        expect(ring_gone).to be_within(0.01).of(gone)
      end
    end

    it "shows the big screen's seconds on a TV whose clock is 7 minutes off" do
      browser = page.driver.browser
      script = browser.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: "(() => { const now = Date.now; Date.now = () => now() + 7 * 60 * 1000 })()")
      game.try_claim!(people.first)
      visit tv_room_path(game.code)
      wait_for_polls(1)
      on("big screen") do
        visit game_path(game.code)
        expect(page).to have_css("[data-band-seconds]", text: /\A(?!15)\d+\z/, wait: 5)
      end
      big = on("big screen") { find("[data-band-seconds]").text.to_i }
      expect(big).to be > 0
      expect(seconds_shown).to be_within(1).of(big)
    ensure
      browser.execute_cdp("Page.removeScriptToEvaluateOnNewDocument", identifier: script["identifier"])
    end
  end

  describe "the fades" do
    def expect_fade_running(selector)
      expect(page).to have_css(selector, visible: :all, wait: 5) do |panel|
        panel.evaluate_script("this.getAnimations().some(a => a.startTime !== null)")
      end
    end

    def began
      page.evaluate_script("(() => { const fade = document.querySelector('.tv-band').getAnimations()[0]; return fade.startTime + fade.effect.getTiming().delay })()")
    end

    def band_opacity = css(".tv-band", "opacity").to_f

    # The panel's opacity with its fade stopped at each of `times`, in seconds.
    def opacities(selector, times)
      page.evaluate_script(<<~JS)
        (() => {
          const panel = document.querySelector(#{selector.to_json}), fade = panel.getAnimations()[0]
          fade.pause()
          return #{times.to_json}.map(s => {
            fade.currentTime = s * 1000 + fade.effect.getTiming().delay
            return Number(getComputedStyle(panel).opacity)
          })
        })()
      JS
    end

    {
      "found Set" => [".tv-band-found", ".found-set-flash", [0, 1, 1.95, 2.3, 2.5, 2.8, 3, 4], -> { flash!(:correct) }],
      "forfeit" => [".tv-band-forfeited", ".forfeit-notice-fade", [0, 2, 3.95, 4.3, 4.5, 4.8, 5, 6], -> { game.forfeit!(people.last) }]
    }.each do |name, (tv, big, times, state)|
      it "take the big screen's times for a #{name}" do
        instance_exec(&state)
        visit tv_room_path(game.code)
        expect_fade_running(tv)
        shown = opacities(tv, times)
        expect(shown.first(3)).to eq([1, 1, 1])
        expect(shown[4]).to be_between(0.3, 0.7)
        expect(shown.last(2)).to eq([0, 0])

        instance_exec(&state) if name == "found Set"
        people.last.update_columns(forfeited_at: Time.current) if name == "forfeit"
        visit game_path(game.code)
        expect_fade_running(big)
        opacities(big, times).zip(shown).each { |theirs, ours| expect(ours).to be_within(0.01).of(theirs) }
      end
    end

    it "do not start again on a swap" do
      game.forfeit!(people.last)
      visit tv_room_path(game.code)
      expect_fade_running(".tv-band-forfeited")
      before = began
      mark_room
      people.first.update!(score: 4)
      expect(page).to have_css("[data-score-value]", text: "4", wait: 4)
      expect(room_kept?).to be(false)
      expect_fade_running(".tv-band-forfeited")
      expect(began).to be_within(50).of(before)
    end

    it "show no panel already over, nor one before the server's clock is known" do
      gate = Queue.new
      allow_any_instance_of(ClocksController).to receive(:show) do |controller|
        gate.pop
        controller.render json: {now: (Time.current.to_f * 1000).round}
      end
      flash!(:correct, ago: 3.5)
      visit tv_room_path(game.code)
      expect(page).to have_css(".tv-band-found", visible: :all)
      expect(band_opacity).to eq(0)
      3.times { gate << true }
      expect_fade_running(".tv-band-found").then { expect(band_opacity).to eq(0) }
    ensure
      3.times { gate << true }
    end
  end
end
