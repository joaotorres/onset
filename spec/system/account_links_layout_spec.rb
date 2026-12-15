require "rails_helper"

# DESIGN v18: Components > Account links, Content page nav row, Form page shell; Screens > Landing, Join page,
# How to play, Stats; Shared: Rules added in v18. The widths in the fit arithmetic are estimates: these measure.
RSpec.describe "Account links layout", type: :system do
  include_context "resizable window"

  # Every item of the top row, as boxes: the links, the settings button, and the wordmark and Back where shown.
  def row_script = <<~JS
    (() => {
      const box = (el) => { const b = el.getBoundingClientRect(); return {left: b.left, right: b.right, top: b.top, bottom: b.bottom, width: b.width, height: b.height} }
      const out = {}
      out.links = [...document.querySelectorAll("#account_links a, #account_links button")].map((el) => ({text: el.textContent.trim(), ...box(el)}))
      out.settings = box(document.querySelector("button[aria-label=Settings]"))
      const nav = document.querySelector("main nav")
      if (nav) {
        const back = [...nav.querySelectorAll("a")].find((a) => a.textContent.includes("Back"))
        if (back) out.back = box(back)
        const mark = [...nav.querySelectorAll("a")].find((a) => a.textContent.trim() === "Onset")
        if (mark && getComputedStyle(mark).display !== "none") out.wordmark = box(mark)
      } else if (document.querySelector("h1")) {
        const range = document.createRange()
        range.selectNodeContents(document.querySelector("h1"))
        out.wordmark = box(range)
      }
      return out
    })()
  JS

  def row = page.evaluate_script(row_script)

  def css(selector, property)
    page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json})")
  end

  def overlap?(a, b)
    a["left"] < b["right"] - 0.5 && b["left"] < a["right"] - 0.5 && a["top"] < b["bottom"] - 0.5 && b["top"] < a["bottom"] - 0.5
  end

  # No two of the row's items overlap, every link and the button are 44px tall, and the links and the button
  # that share a line are 12px apart.
  def expect_clear_row(label, expected_links)
    items = row
    expect(items["links"].map { |l| l["text"] }).to eq(expected_links), label
    boxes = [items["back"], items["wordmark"], *items["links"], items["settings"]].compact
    boxes.combination(2).each { |a, b| expect(overlap?(a, b)).to be(false), "#{label}: #{a.inspect} over #{b.inspect}" }
    [*items["links"], items["settings"]].each { |item| expect(item["height"]).to be_within(0.5).of(44), label }
    expect(items["settings"]["width"]).to be_within(0.5).of(44)
    chain = [*items["links"], items["settings"]]
    chain.each_cons(2) { |a, b| expect(b["left"] - a["right"]).to be_within(0.5).of(12), label }
    expect(items["settings"]["top"]).to be_within(0.5).of(chain.first["top"]) unless label.start_with?("landing") && label.include?("375")
    # Not the page's scroll width: How to play's example cards already run past a 320px window (not this ticket's).
    expect(items["settings"]["right"]).to be <= page.evaluate_script("window.innerWidth"), label
    expect(boxes.map { |b| b["left"] }.min).to be >= 0, label
    items
  end

  def open_game = Game.create!

  let(:pages) do
    {
      "landing" => -> { root_path },
      "join" => -> { join_game_players_path(open_game.code) },
      "how to play" => -> { how_to_play_path },
      "how to play in a room" => -> { how_to_play_path(game: open_game.code) },
      "name and colors" => -> { edit_account_path },
      "delete account" => -> { delete_account_path }
    }
  end

  [375, 360, 320, 1280].each do |width|
    it "keeps a guest's Log in, the settings button and the wordmark clear at #{width}px wide" do
      emulate_viewport(width, 667)
      pages.slice("landing", "join", "how to play", "how to play in a room").each do |name, path|
        visit instance_exec(&path)
        expect(page).to have_css("#account_links a", text: "Log in")
        expect_clear_row("#{name} #{width}", ["Log in"])
      end
    end

    it "keeps a logged-in browser's links, the settings button and the wordmark clear at #{width}px wide" do
      emulate_viewport(width, 667)
      log_in_as("ada@example.com")
      pages.each do |name, path|
        visit instance_exec(&path)
        expect(page).to have_css("#account_links button", text: "Log out")
        expect_clear_row("#{name} #{width}", ["Your stats", "Log out"])
      end
      GameResult.create!(user: User.sole, mode: "standard", player_count: 2, finished_at: Time.current, sets_found: 3, won: true, fastest_claim_ms: 2400)
      visit stats_path
      expect(page).to have_css("h1", text: "Your stats")
      items = expect_clear_row("stats #{width}", ["Log out"])
      expect(items["wordmark"]).to be_present
    end
  end

  it "shows How to play's wordmark from 360px wide and drops it at 359px and under, the links staying" do
    [[360, true], [359, false], [320, false]].each do |width, shown|
      emulate_viewport(width, 667)
      visit how_to_play_path
      expect(page).to have_css("#account_links a", text: "Log in")
      items = expect_clear_row("how to play #{width}", ["Log in"])
      expect(items["wordmark"].present?).to be(shown), width.to_s
    end
  end

  # DESIGN's "about 15px free" is an estimate in SF: the system font stack measures 14.5px on Linux CI.
  # The bar is the row's own 12px spacing, which holds in either font.
  it "keeps Back 12px or more clear of the wordmark on How to play at 360px logged in" do
    emulate_viewport(360, 667)
    log_in_as("ada@example.com")
    visit how_to_play_path
    items = expect_clear_row("how to play 360", ["Your stats", "Log out"])
    expect(items["wordmark"]["left"] - items["back"]["right"]).to be >= 12
    expect(items["links"].first["left"] - items["wordmark"]["right"]).to be_within(0.5).of(12)
  end

  # The landing's wordmark is the h1's text: its column ends at the text, so the links clear it by what is left.
  it "keeps the logged-in landing's links 12px or more clear of the wordmark at 375px wide" do
    emulate_viewport(375, 667)
    log_in_as("ada@example.com")
    visit root_path
    items = row
    expect(items["links"].first["left"] - items["wordmark"]["right"]).to be >= 12
    expect(rect("h1")["top"]).to be_within(0.5).of(28)
  end

  it "moves the logged-in landing's wordmark column 44px lower below 375px wide, the links on their own row" do
    log_in_as("ada@example.com")
    [375, 374, 320].each do |width|
      emulate_viewport(width, 667)
      visit root_path
      items = expect_clear_row("landing #{width}", ["Your stats", "Log out"])
      expect(rect("h1")["top"]).to be_within(0.5).of((width < 375) ? 72 : 28)
      expect(items["wordmark"]["top"]).to be >= ((width < 375) ? items["links"].first["bottom"] : 0)
    end
  end

  it "leaves a guest's landing where it was below 375px wide" do
    emulate_viewport(320, 667)
    visit root_path
    expect(rect("h1")["top"]).to be_within(0.5).of(28)
  end

  it "takes no height from the landing's content, guest and logged in alike" do
    emulate_viewport(375, 667)
    visit root_path
    guest = rect("main div.max-w-sm")
    expect(page).to have_no_css("#account_line")
    log_in_as("ada@example.com")
    visit root_path
    expect(rect("main div.max-w-sm")).to eq(guest)
  end

  it "steps the form pages' wordmark from 28px to 24px below 360px wide" do
    {359 => "24px", 360 => "28px", 375 => "28px"}.each do |width, size|
      emulate_viewport(width, 667)
      visit login_path
      expect(css("main nav a", "font-size")).to eq(size), width.to_s
    end
  end

  it "carries no account links on the login steps" do
    emulate_viewport(375, 667)
    visit login_path
    expect(page).to have_no_css("#account_links")
    fill_in "Email", with: "ada@example.com"
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    expect(page).to have_no_css("#account_links")
  end

  it "puts the landing's links 20px from the top and 72px from the right on a phone, 28px and 88px on a desktop" do
    emulate_viewport(375, 667)
    visit root_path
    links = rect("#account_links")
    expect(links["top"]).to be_within(0.5).of(20)
    expect(375 - links["right"]).to be_within(0.5).of(72)
    expect(rect("button[aria-label=Settings]")).to include("top" => be_within(0.5).of(20), "right" => be_within(0.5).of(375 - 16))
    emulate_viewport(1280, 800)
    visit root_path
    links = rect("#account_links")
    expect(links["top"]).to be_within(0.5).of(28)
    expect(1280 - links["right"]).to be_within(0.5).of(88)
    expect(rect("button[aria-label=Settings]")).to include("top" => be_within(0.5).of(28), "right" => be_within(0.5).of(1280 - 32))
  end

  it "styles each link 14px, weight 600, with the focus outline, and tabs links before the settings button" do
    emulate_viewport(375, 667)
    log_in_as("ada@example.com")
    visit how_to_play_path
    expect(css("#account_links a", "font-size")).to eq("14px")
    expect(css("#account_links a", "font-weight")).to eq("600")
    expect(css("#account_links button", "font-size")).to eq("14px")
    page.execute_script("document.querySelector('#account_links a').focus()")
    page.send_keys(:tab)
    expect(page.evaluate_script("document.activeElement.textContent.trim()")).to eq("Log out")
    expect(css(":focus", "outline-width")).to eq("2px")
    expect(css(":focus", "outline-style")).to eq("solid")
    page.send_keys(:tab)
    expect(page.evaluate_script("document.activeElement.getAttribute('aria-label')")).to eq("Settings")
  end

  it "puts the join page's heading 68px under the top, clear of the 44px row, with the account line kept under Join" do
    emulate_viewport(375, 667)
    visit join_game_players_path(open_game.code)
    expect(rect("main > div > h1")["top"]).to be >= rect("#account_links")["bottom"]
    expect(page).to have_css("#join_account_line a", text: "Log in to count this game in your stats")
    expect(rect("#account_links")["top"]).to be_within(0.5).of(16)
  end
end
