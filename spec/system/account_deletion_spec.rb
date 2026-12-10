require "rails_helper"

# SPEC, Accounts, Deleting an account; DESIGN v17, Screens > Delete account, Landing notice.
RSpec.describe "Account deletion", type: :system do
  include_context "telemetry"
  include_context "resizable window"

  def css(selector, property)
    page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json})")
  end

  it "goes stats, Delete account, the confirm page, Delete account, the landing notice, gone on reload" do
    record_events
    resize(375, 667)
    log_in_as("ada@example.com")
    visit stats_path
    click_link "Delete account"
    expect(page).to have_current_path(delete_account_path)
    expect(page).to have_css("h1", text: "Delete your account?")
    expect(page).to have_content("This deletes the account for ada@example.com and your stats for good.")
    scroll_height, inner_height, = page_scroll
    expect(scroll_height).to be <= inner_height

    button = "form[action='/account'] button"
    expect(css(button, "background-color")).to match(/\Aoklch\(0\.577|\Argb\(220, 38, 38\)/)
    expect(rect(button)).to include("height" => be_within(0.5).of(56))
    expect(css(button, "font-size")).to eq("22px")
    expect(css(button, "font-weight")).to eq("700")
    expect(css(button, "color")).to eq("rgb(255, 255, 255)")

    click_button "Delete account"
    expect(page).to have_current_path(root_path)
    expect(page).to have_css("[role=status]", text: "Your account and your stats are deleted.")
    expect(page).to have_link("Log in")
    expect(tracked_names).to include("account_deleted")
    expect(tracked.last).to eq(["account_deleted", {}])
    expect(User.count).to eq(0)

    visit root_path
    expect(page).to have_no_css("[role=status]")
  end

  it "has Keep my account lead back to the stats" do
    log_in_as("ada@example.com")
    visit delete_account_path
    click_link "Keep my account"
    expect(page).to have_css("h1", text: "Your stats")
    expect(User.count).to eq(1)
  end

  it "keeps the notice clear of the window's top on the 1280x800 landing" do
    resize(1280, 800)
    log_in_as("ada@example.com")
    visit delete_account_path
    click_button "Delete account"
    expect(page).to have_css("[role=status]")
    notice = rect("[role=status]")
    card = rect("main section")
    expect(notice["top"]).to be >= 0
    # DESIGN v18, Open questions: the notice clears the 72px top row, the links and the settings button
    expect(notice["top"]).to be >= rect("#account_links")["bottom"]
    expect(notice["width"]).to be_within(1).of(448)
    # Under the card, 16px below it, since above it the notice ran under the 72px top row (DESIGN v18, Open questions)
    expect(notice["top"] - card["bottom"]).to be_within(1).of(16)
    expect(notice["top"] + notice["height"]).to be <= 800
  end
end
