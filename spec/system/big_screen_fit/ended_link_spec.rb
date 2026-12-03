require "rails_helper"

# SPEC §8 Big screen, Ended and Fit: the Back to the main screen link under Play again, and a long podium name cut with an ellipsis.
RSpec.describe "Big screen ended link and long names", type: :system do
  include_context "ended fit"

  def link_box = page.evaluate_script("(() => { const s = getComputedStyle(document.querySelector('#main_screen_link')); return [s.fontSize, s.textDecorationLine, s.backgroundColor, s.borderTopWidth]; })()")

  it "steps the link with the window's height: 24px text on a 40px box from 1010px tall, 20px on 24px under it" do
    resize(1920, 1080)
    visit_big_screen
    expect(link_box).to eq(["24px", "underline", "rgba(0, 0, 0, 0)", "0px"])
    expect(rect("#main_screen_link")["height"]).to eq(40)
    expect(rect("#main_screen_link")["top"] - rect("#board form")["bottom"]).to eq(24)
    resize(1280, 720)
    expect(link_box).to eq(["20px", "underline", "rgba(0, 0, 0, 0)", "0px"])
    expect(rect("#main_screen_link")["height"]).to eq(24)
    expect(rect("#main_screen_link")["top"] - rect("#board form")["bottom"]).to eq(8)
  end

  it "fits with a 20-character winner whose headline wraps at 1920x1080 and 1280x720" do
    name_winner(wrapping_winner)
    [[1920, 1080], [1280, 720]].each do |w, h|
      resize(w, h)
      visit_big_screen
      expect(page).to have_css("#main_screen_link")
      expect(ended_misfits).to eq([]), "at #{w}x#{h}"
      expect_ended_fits(wrapping_winner)
    end
    expect(rect("#board h2")["height"]).to eq(96)
  end

  it "keeps a mixed-case 20-character winner's headline on one line at 1280x720" do
    name_winner("Maximilian Fairweath")
    resize(1280, 720)
    visit_big_screen
    expect(rect("#board h2")["height"]).to eq(48)
    expect(ended_misfits).to eq([])
  end

  it "cuts a podium name wider than its column with an ellipsis, on one line, for 1st, 2nd and 3rd" do
    players = game.players.order(:id).first(3)
    players.each_with_index { |p, i| p.update!(name: "WILLIAM WOODWARD MM#{i}") }
    [[1920, 1080], [1280, 720]].each do |w, h|
      resize(w, h)
      visit_big_screen
      names = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("#board [data-podium-name]")].map(e => {
          const s = getComputedStyle(e)
          return [s.textOverflow, s.whiteSpace, e.scrollWidth > e.clientWidth, e.parentElement.getBoundingClientRect().width <= 224.5, e.getBoundingClientRect().height]
        })
      JS
      expect(names.size).to eq(3)
      names.each do |overflow, space, cut, inside, height|
        expect([overflow, space, cut, inside]).to eq(["ellipsis", "nowrap", true, true])
        expect(height).to be < 50
      end
      expect(ended_misfits).to eq([])
    end
    expect(find("#board h2").text).to include("WILLIAM WOODWARD MM0")
  end

  it "leaves a short name and a bot's mark whole" do
    game.players.order(:id).first.update!(name: "Easy bot", bot_level: :easy)
    resize(1280, 800)
    visit_big_screen
    first = page.evaluate_script("(() => { const e = [...document.querySelectorAll('#board [data-podium-name]')].find(n => n.textContent === 'Easy bot'); return [e.scrollWidth > e.clientWidth, !!e.parentElement.querySelector('[data-bot-mark]')]; })()")
    expect(first).to eq([false, true])
    expect(page).to have_css("#board .w-56", text: "pts", count: 3)
  end
end
