require "rails_helper"

# DESIGN v16: Components > Form page shell, Email field, Login code field, Account line; Screens > Landing.
RSpec.describe "Login layout", type: :system do
  include_context "resizable window"

  def inner_height = page.evaluate_script("window.innerHeight")

  def css(selector, property)
    page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json})")
  end

  def log_in_as(email)
    visit login_path
    fill_in "Email", with: email
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    fill_in "Login code", with: emailed_code
    click_button "Log in"
    expect(page).to have_content("Logged in as")
  end

  # Headless Chrome opens no window under 500px wide, so the phone's box is measured against the window it got.
  [[375, 667, 16, 40], [1280, 800, 28, 96]].each do |width, height, top, gap|
    it "fits both login steps in the first screen at #{width}x#{height}, in the 448px box less the gutters" do
      resize(width, height)
      visit login_path
      expect(page).to have_css("h1", text: "Log in to Onset")
      box = [448, page.evaluate_script("window.innerWidth") - 40].min
      nav = rect("main nav")
      expect(nav).to include("width" => be_within(0.5).of(box), "height" => be_within(0.5).of(44), "top" => be_within(0.5).of(top))
      expect(rect("main nav button[aria-label=Settings]")["right"]).to be_within(0.5).of(nav["right"])
      expect(rect("main nav a")["left"]).to be_within(0.5).of(nav["left"])
      expect(rect("h1")["top"] - nav["bottom"]).to be_within(0.5).of(gap)
      expect(css("h1", "font-size")).to eq("36px")
      expect(rect("input[name=email]")).to include("height" => be_within(0.5).of(56), "width" => be_within(0.5).of(box))
      expect(rect("main form button")).to include("height" => be_within(0.5).of(56), "width" => be_within(0.5).of(box))
      expect(rect("main form button")["top"] - rect("input[name=email]")["bottom"]).to be_within(0.5).of(24)
      expect_no_page_scroll
      expect(rect("footer.byline-footer")["bottom"]).to be_within(0.5).of(inner_height)

      fill_in "Email", with: "ada.augusta.king.lovelace@correspondence.example.co.uk"
      click_button "Send code"
      expect(page).to have_css("h1", text: "Check your email")
      expect(rect("input[name=login_code]")).to include("height" => be_within(0.5).of(56), "width" => be_within(0.5).of(box))
      expect(css("input[name=login_code]", "font-size")).to eq("24px")
      expect(rect("main form + a")).to include("height" => be_within(0.5).of(44), "width" => be_within(0.5).of(box))
      expect(rect("main form + a")["top"]).to be_within(0.5).of(rect("main form button")["bottom"])
      expect_no_page_scroll
      expect(rect("footer.byline-footer")["bottom"]).to be_within(0.5).of(inner_height)
    end
  end

  it "keeps the heading and the sub-line in place when an error shows, the message 8px under the field" do
    resize(375, 667)
    visit login_path
    heading = rect("h1")["top"]
    button = rect("main form button")["top"]
    click_button "Send code"
    expect(page).to have_css("#email_error", text: "Enter your email.")
    expect(rect("h1")["top"]).to eq(heading)
    expect(rect("#email_error")["top"] - rect("input[name=email]")["bottom"]).to be_within(0.5).of(8)
    expect(rect("#email_error")["height"]).to be_within(0.5).of(20)
    expect(rect("main form button")["top"]).to be_within(0.5).of(button + 28)
  end

  describe "the landing's account line" do
    it "hangs 16px under the actions card on a desktop, the card where it was, a long email cut on one line" do
      resize(1280, 800)
      visit root_path
      card = rect("section")
      line = rect("#account_line")
      expect(line["top"] - card["bottom"]).to be_within(0.5).of(16)
      expect(line).to include("width" => be_within(0.5).of(448), "left" => be_within(0.5).of(card["left"]), "height" => be_within(0.5).of(44))
      expect(css("#account_line a", "font-size")).to eq("15px")

      log_in_as("#{"ada.augusta.king.lovelace." * 4}notes@correspondence.example.co.uk")
      expect(rect("section")).to eq(card)
      expect(rect("#account_line")["height"]).to be_within(0.5).of(64)
      expect(rect("#account_line p")["height"]).to be_within(0.5).of(20)
      expect(rect("#account_line p")["width"]).to be <= 448
      expect(page.evaluate_script("(() => { const p = document.querySelector('#account_line p'); return p.scrollWidth > p.clientWidth })()")).to be(true)
      expect(rect("#account_line button")["height"]).to be_within(0.5).of(44)
      expect_no_page_scroll
    end

    it "is a row of its own on a phone, after Start a game's sub-line and before the fanned cards" do
      resize(375, 667)
      visit root_path
      line = rect("#account_line")
      expect(line["top"]).to be >= rect("form[action='#{games_path}']")["bottom"]
      expect(rect("figure")["top"]).to be >= line["bottom"]
      expect(line["height"]).to be_within(0.5).of(44)
      expect(page.evaluate_script("document.documentElement.scrollWidth - window.innerWidth")).to eq(0)
    end
  end
end
