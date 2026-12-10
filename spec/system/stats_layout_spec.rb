require "rails_helper"

# DESIGN v17, v18: Components > Content page nav row, Stats block, Account links; Screens > Stats.
RSpec.describe "Stats layout", type: :system do
  include_context "resizable window"

  let(:ada) { User.find_by!(email_address: "ada@example.com") }

  def inner_height = page.evaluate_script("window.innerHeight")

  def css(selector, property)
    page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json})")
  end

  def theme!(theme) = page.execute_script("document.documentElement.dataset.theme = #{theme.to_json}")

  def open_stats(width, height, games: true)
    resize(width, height)
    log_in_as("ada@example.com")
    GameResult.create!(user: ada, mode: "standard", player_count: 2, finished_at: Time.current, sets_found: 3, won: true, fastest_claim_ms: 2400) if games
    visit stats_path
    expect(page).to have_css("h1", text: "Your stats")
  end

  [[375, 667, 16, 40], [1280, 800, 28, 64]].each do |width, height, top, gap|
    %w[dark light].each do |theme|
      it "lays the page out in the content box at #{width}x#{height}, #{theme} theme" do
        open_stats(width, height)
        theme!(theme)
        box = [944, page.evaluate_script("window.innerWidth") - 40].min
        nav = rect("main nav")
        expect(nav).to include("width" => be_within(0.5).of(box), "height" => be_within(0.5).of(44), "top" => be_within(0.5).of(top))
        back = rect("main nav a")
        expect(page).to have_css("main nav a", text: "← Back", match: :first)
        expect(back).to include("left" => be_within(0.5).of(nav["left"]), "height" => be_within(0.5).of(44))
        expect(css("main nav a", "font-size")).to eq("14px")
        expect(css("main nav a", "font-weight")).to eq("600")
        expect(css("main nav a", "text-decoration-line")).to eq("none")
        expect(css("main nav a", "color")).to eq((theme == "dark") ? "oklch(0.872 0.01 258.338)" : "oklch(0.373 0.034 259.733)")
        wordmark = rect("main nav div a")
        settings = rect("main nav button[aria-label=Settings]")
        logout = rect("#account_links button")
        expect(settings).to include("width" => be_within(0.5).of(44), "height" => be_within(0.5).of(44), "right" => be_within(0.5).of(nav["right"]))
        # DESIGN v18: the wordmark, Log out (alone on stats), then the settings button, 12px between each
        expect(logout["left"] - wordmark["right"]).to be_within(0.5).of(12)
        expect(settings["left"] - logout["right"]).to be_within(0.5).of(12)
        expect(logout["height"]).to be_within(0.5).of(44)
        expect(css("#account_links button", "font-size")).to eq("14px")
        expect(css("main nav div a", "font-size")).to eq("20px")
        expect(css("main nav div a", "font-weight")).to eq("800")

        h1 = rect("h1")
        expect(h1["left"]).to be_within(0.5).of(nav["left"])
        expect(h1["top"] - nav["bottom"]).to be_within(0.5).of(gap)
        expect(css("h1", "font-size")).to eq("36px")

        email = rect("h1 + p")
        tiles = page.evaluate_script("[...document.querySelectorAll('dl > div')].map(d => { const r = d.getBoundingClientRect(); return [r.left, r.top, r.width] })")
        # DESIGN v17, Components > Name line: 24px under the email, the link right under it, the block 32px under that.
        name_line = rect("[data-name-line]")
        link = rect("a[href='/account/edit']")
        expect(name_line["top"] - email["bottom"]).to be_within(0.5).of(24)
        expect(name_line["height"]).to be >= 28
        expect(css("[data-name-line] p", "font-size")).to eq("20px")
        expect(css("[data-name-line] p", "font-weight")).to eq("700")
        expect(link["top"] - name_line["bottom"]).to be_within(0.5).of(0)
        expect(link["height"]).to be_within(0.5).of(44)
        expect(link["left"]).to be_within(0.5).of(nav["left"])
        expect(rect("dl")["top"] - link["bottom"]).to be_within(0.5).of(32)
        if width == 1280
          expect(tiles.map { |t| t[1] }.uniq.size).to eq(1)
          expect(tiles.map { |t| t[2] }).to all(be_within(0.5).of(227))
          expect(tiles[1][0] - (tiles[0][0] + tiles[0][2])).to be_within(0.5).of(12)
          expect(rect("dl")["width"]).to be_within(0.5).of(box)
        else
          expect(tiles.map { |t| t[1] }.uniq.size).to eq(2)
        end

        # Delete account is the foot's one control, 32px under the block, left-aligned (DESIGN v18)
        expect(page).to have_no_css("main form[action='/logout']:not(nav form)")
        delete = rect("a[href='/account/delete']")
        expect(delete["left"]).to be_within(0.5).of(nav["left"])
        expect(delete["height"]).to be_within(0.5).of(44)
        expect(css("a[href='/account/delete']", "font-size")).to eq("14px")
        expect(delete["top"] - rect("dl")["bottom"]).to be_within(0.5).of(32)

        if width == 1280
          expect_no_page_scroll
          expect(rect("footer.byline-footer")["bottom"]).to be_within(0.5).of(inner_height)
        else
          # With the name line the phone page's content fits 667 and the footer follows under it (DESIGN v17,
          # Screens > Stats, Fit): the page scrolls to it, never sideways.
          expect(rect("a[href='/account/delete']")["bottom"]).to be <= inner_height
          scroll_height, _, scroll_width, inner_width = page_scroll
          expect(scroll_width).to eq(inner_width)
          expect(rect("footer.byline-footer")["top"]).to be >= rect("a[href='/account/delete']")["bottom"]
          expect(scroll_height).to be > inner_height
        end
        expect(rect("footer.byline-footer div.max-w-\\[944px\\]")["width"]).to be_within(0.5).of(box)
      end
    end
  end

  it "keeps the four tiles on one row at 640px wide" do
    open_stats(640, 800)
    expect(page.evaluate_script("window.innerWidth")).to eq(640)
    tops = page.evaluate_script("[...document.querySelectorAll('dl > div')].map(d => d.getBoundingClientRect().top)")
    expect(tops.uniq.size).to eq(1)
  end

  it "spans the empty panel across the box, 32px under the Change name and colors link" do
    open_stats(1280, 800, games: false)
    panel = rect("h1 ~ p:not(:first-of-type)")
    expect(panel["width"]).to be_within(0.5).of(944)
    expect(panel["top"] - rect("a[href='/account/edit']")["bottom"]).to be_within(0.5).of(32)
  end

  it "goes back to the landing from Back" do
    open_stats(1280, 800)
    click_link "← Back"
    expect(page).to have_current_path(root_path)
  end
end
