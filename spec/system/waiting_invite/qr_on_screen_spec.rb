require "rails_helper"

# SPEC §8 Player screen, state 1 Waiting, The QR on screen; DESIGN v23 (ticket 213): in the computer layout on a
# window 720px tall and up the QR shows above the room code and Show QR is gone; shorter windows keep Show QR and
# its sheet. A media query picks one, so a resize swaps them with no reload.
RSpec.describe "Player screen waiting QR on screen", type: :system do
  include_context "waiting invite"
  include_context "telemetry"

  let(:tile) { "[data-qr-on-screen]" }

  def shown?(selector) = page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).display !== 'none'")

  def expect_qr_on_screen(size)
    expect(shown?(tile)).to be(true), size
    expect(shown?("#show_qr_button")).to be(false), size
    box = rect(tile)
    expect([box["width"], box["height"]]).to eq([200, 200]), size
    expect(rect("#{tile} svg")["width"]).to eq(176)
    invite = rect("section[aria-label=Invite]")
    expect((box["left"] + box["right"]) / 2).to be_within(1).of((invite["left"] + invite["right"]) / 2)
    expect(rect("#invite_link_button")["width"]).to be_within(1).of(page.evaluate_script("document.querySelector('#invite_link_button').parentElement.clientWidth"))
    expect(style(tile, "background-color")).to eq("rgb(255, 255, 255)")
  end

  def expect_show_qr(size)
    expect(shown?(tile)).to be(false), size
    expect(shown?("#show_qr_button")).to be(true), size
    link = rect("#invite_link_button")
    show = rect("#show_qr_button")
    expect(show["top"]).to be_within(1).of(link["top"]), size
  end

  def style(selector, property)
    page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json})")
  end

  before do
    record_events
    join_as("Bartholomew Ashworth", code: game.code)
    add_players(1)
  end

  it "shows the tile and no Show QR at 1024x720, 1280x800 and 1920x1080, and sends no invite_shared" do
    [[1024, 720], [1280, 800], [1920, 1080]].each do |width, height|
      resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-roster] li", count: 2)
      expect_qr_on_screen("#{width}x#{height}")
    end
    expect(page).to have_css("#{tile}[role=img][aria-label='QR code to join room #{game.code}']")
    expect(tracked_names).not_to include("invite_shared")
  end

  it "keeps Show QR and its sheet at 1024x640, 1024x719, 375x667 and 667x375" do
    [[1024, 640], [1024, 719], [375, 667], [667, 375]].each do |width, height|
      resize(width, height)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-roster] li", count: 2)
      expect_show_qr("#{width}x#{height}")
    end
    click_button "Show QR"
    expect(sheet_open?).to be(true)
    expect(tracked).to include(["invite_shared", {"method" => "qr"}])
  end

  it "swaps the tile and Show QR when the window crosses 720px tall, with no reload" do
    resize(1024, 640)
    visit game_controller_path(game.code)
    page.execute_script("window.__same_page = true")
    expect_show_qr("1024x640")
    resize(1024, 720)
    expect_qr_on_screen("1024x720")
    resize(1024, 640)
    expect_show_qr("1024x640 again")
    expect(page.evaluate_script("window.__same_page")).to be(true)
  end
end
