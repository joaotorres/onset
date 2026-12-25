require "rails_helper"

# SPEC §10, Animations keep their clock, on the TV screen: the arrival outline holds for half of its 3 s and fades
# over the rest, from the moment the server dealt, whatever the TV's own clock says.
RSpec.describe "TV screen arrival outline", type: :system do
  include ActiveSupport::Testing::TimeHelpers

  include_context "tv polls"

  let(:tv_speed) { 4 }
  let(:game) { Game.create! }
  let(:people) { Array.new(2) { create_player(game, last_seen_at: Time.current) } }

  before { people }

  def deal(ago)
    game.start!
    game.update!(board: (0..11).to_a, deck: (12..80).to_a, last_dealt: [0, 4, 8], last_dealt_at: Time.current - ago)
    visit tv_room_path(game.code)
    expect_fades_running
  end

  # The script has started every outline's fade, and the browser has begun it.
  def expect_fades_running
    expect(page).to have_css(".tv-arrival", count: 3, visible: :all, wait: 5) do |outline|
      outline.evaluate_script("this.getAnimations().some(a => a.startTime !== null)")
    end
  end

  # When each fade began, in ms on the page's own timeline: the same before and after a swap that restarts nothing.
  def began
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll(".tv-arrival")].map(o => {
        const fade = o.getAnimations()[0]
        return fade.startTime + fade.effect.getTiming().delay
      })
    JS
  end

  # The outlines' opacity with the fade stopped `seconds` in.
  def opacity_at(seconds)
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll(".tv-arrival")].map(o => {
        const fade = o.getAnimations()[0]
        fade.pause()
        fade.currentTime = #{seconds * 1000} + fade.effect.getTiming().delay
        return Number(getComputedStyle(o).opacity)
      })
    JS
  end

  def opacities = page.evaluate_script("[...document.querySelectorAll('.tv-arrival')].map(o => Number(getComputedStyle(o).opacity))")

  it "is on the cards just dealt, holds to 1.5 s and is gone at 3 s" do
    deal(0)
    outlined = page.evaluate_script("[...document.querySelectorAll('.tv-arrival')].map(o => o.closest('[data-card-id]').dataset.cardId)")
    expect(outlined).to eq(%w[0 4 8])
    expect(css(".tv-arrival", "stroke")).to eq("rgb(103, 232, 249)")
    [0, 0.8, 1.4].each { |seconds| expect(opacity_at(seconds)).to all(eq(1)) }
    expect(opacity_at(2)).to all(be_between(0.05, 0.95))
    [3, 3.5].each { |seconds| expect(opacity_at(seconds)).to all(eq(0)) }
  end

  it "shows none on a page opened over 3 s after the deal, nor before the script starts a fade" do
    deal(3.5)
    expect(opacities).to eq([0, 0, 0])

    page.execute_script("document.querySelectorAll('.tv-arrival').forEach(o => o.removeAttribute('style'))")
    expect(opacities).to eq([0, 0, 0])
  end

  it "carries on through a swap, on a TV whose clock is an hour off" do
    travel 1.hour
    deal(0)
    before = began
    # Within the seconds the page took to open: an hour's error would show here.
    expect(page.evaluate_script("performance.now()") - before.first).to be_between(0, 60_000)

    page.execute_script("document.querySelector('.tv-room').kept = true")
    game.reload.try_claim!(people.first).pick!([4])
    expect(page).to have_css("[data-claim-border=pick]", wait: 5)
    expect(page.evaluate_script("document.querySelector('.tv-room').kept")).to be_nil
    expect_fades_running
    began.zip(before).each { |now, was| expect(now).to be_within(50).of(was) }
  end
end
