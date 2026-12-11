require "rails_helper"

# SPEC §8 Big screen, Small windows (Ended), Fit and Leaving after the game; DESIGN v22, Shared: Rules added in v22 (the
# ended headline's size by width) and Screens > Big screen, Small windows, the parts (Ended).
RSpec.describe "Big screen on small windows, ended sizes", type: :system do
  include_context "small ended"

  before { end_long_names }

  def px(selector, property) = style(selector, property).to_f

  def bars = rects_of("[data-podium-bar]").map { |b| (b["bottom"] - b["top"]).round }

  def podium_names
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("[data-podium-name]")].map(e => {
        const s = getComputedStyle(e)
        return [e.scrollWidth > e.clientWidth, s.textOverflow, s.whiteSpace]
      })
    JS
  end

  it "draws portrait at v22's sizes: the headline by width on two lines, the podium names cut, Play again full width" do
    at(375, 667)
    visit_big_screen
    expect([px("#board > p", "font-size"), px("#board > p", "line-height")]).to eq([12, 16])
    expect(px("#board h2", "font-size")).to be_within(0.05).of(351.0 / 18)
    expect(style("#board h2", "font-weight")).to eq("800")
    head = rect("#board h2")["height"]
    line = px("#board h2", "line-height")
    expect(head).to be_within(1).of(2 * line)
    expect(rect("[data-ended-name-text]")["height"]).to be <= line + 1
    expect(find("#board h2").text.squish).to eq("#{winner_name} wins")
    expect(bars).to eq([72, 96, 56])
    expect(px("[data-podium-bar]", "font-size")).to eq(22)
    expect(px("[data-podium-star]", "font-size")).to eq(18)
    expect(px("[data-podium-name]", "font-size")).to eq(16)
    expect(px("[data-podium-points]", "font-size")).to eq(13)
    expect(podium_names).to all(eq([true, "ellipsis", "nowrap"]))
    expect(rect("#play_again_button")["height"]).to eq(44)
    expect(rect("#play_again_button")["width"]).to be_within(0.5).of(rect("#board")["width"])
    expect(px("#main_screen_link", "font-size")).to eq(15)
    expect(rect("#main_screen_link")["height"]).to eq(24)
    expect(rect("#main_screen_link")["top"] - rect("#board form")["bottom"]).to eq(4)
  end

  it "draws L1 at v22's sizes, and the room tile and the scoreboard in score order in the right column" do
    at(667, 375)
    visit_big_screen
    expect(px("#board h2", "font-size")).to be_within(0.05).of([32, rect("#board")["width"].fdiv(18)].min)
    expect(bars).to eq([48, 64, 36])
    expect(px("[data-podium-star]", "font-size")).to eq(16)
    expect([px("[data-podium-name]", "font-size"), px("[data-podium-name]", "line-height")]).to eq([14, 18])
    expect([px("[data-podium-points]", "font-size"), px("[data-podium-points]", "line-height")]).to eq([12, 16])
    expect(rect("#play_again_button")["height"]).to eq(40)
    expect(rect("#main_screen_link")["height"]).to eq(24)
    aside = rect("aside")
    expect(rect("#room_tile")["left"]).to be >= aside["left"]
    expect(rect("#scoreboard")["left"]).to be >= aside["left"]
    expect(rect("#room_tile")["bottom"]).to be <= rect("#scoreboard")["top"]
    expect(all("#scoreboard [data-score-name]").map(&:text)).to eq([winner_name] + LONG_NAMES.drop(1))
  end

  it "takes the P2 sizes on L2 and L3" do
    [[1280, 600], [1024, 768]].each do |width, height|
      at(width, height)
      visit_big_screen
      expect(bars).to eq([72, 96, 56]), "at #{width}x#{height}"
      expect(rect("#play_again_button")["height"]).to eq(44)
    end
  end

  context "on the host's big screen" do
    let(:game) { host_big_screen }

    it "restarts the room with Play again" do
      at(375, 667)
      visit_big_screen
      click_button "Play again"
      expect(page).to have_css("#board [data-board-card]", count: 12)
      expect(game.reload).to be_playing
    end
  end

  it "goes to the main screen with Back to the main screen" do
    at(667, 375)
    visit_big_screen
    click_link "Back to the main screen"
    expect(page).to have_current_path("/")
  end
end
