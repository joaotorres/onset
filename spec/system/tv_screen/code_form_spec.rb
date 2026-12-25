require "rails_helper"

# SPEC, TV screen > The code form: focus, a remote's keys alone, the focus and marked looks, and the fit
# (DESIGN v30, Components > TV code form).
RSpec.describe "TV code form", type: :system do
  include_context "tv screen"

  let(:game) { Game.create! }

  # The option's own box, beside the radio that covers it.
  def option(value) = "input[value=#{value}] + .tv-option"

  # The two spreads of a control's focus ring: [gap color, gap px, ring color, ring px], or nil without one.
  def ring(selector)
    shadow = css(selector, "box-shadow")
    parts = shadow.scan(/(rgb\([^)]*\)) 0px 0px 0px ([\d.]+)px/)
    parts.flat_map { |color, spread| [color, spread.to_f] } if parts.size == 2
  end

  def expect_ring(selector, ground)
    gap_color, gap, ring_color, reach = ring(selector)
    expect([gap_color, ring_color]).to eq([ground, "rgb(147, 197, 253)"])
    expect(gap).to be_within(0.1).of(vh(0.5))
    expect(reach).to be_within(0.1).of(vh(1.1))
  end

  def keys(*list) = page.driver.browser.action.send_keys(*list).perform

  # The address changes first: a key press never waits for the page it loads.
  def submit_unknown_code
    keys("NOPE99", :enter)
    expect(page).to have_current_path(/code=NOPE99/)
  end

  it "opens on Room code, also after Room not found" do
    visit tv_path
    expect(focused_id).to eq("room_code")

    submit_unknown_code
    expect(page).to have_text("Room not found")
    expect(focused_id).to eq("room_code")
    expect(page).to have_field("Room code", with: "")
  end

  it "fills in, changes the card colors and submits by the keyboard alone" do
    visit tv_path
    keys(game.code.downcase, :tab, :arrow_right)
    expect(page).to have_checked_field("Color-blind", visible: :all)
    keys(:tab, :enter)
    expect(page).to have_current_path("/tv/#{game.code}")

    visit tv_path
    expect(page).to have_checked_field("Color-blind", visible: :all)
  end

  it "rings the focused control only, apart from the marked look" do
    gray900 = "rgb(17, 24, 39)"
    gray950 = "rgb(3, 7, 18)"
    visit tv_path
    border = css("#room_code", "border-top-color")
    expect_ring("#room_code", gray900)
    expect(css("#room_code", "outline-style")).to eq("none")
    expect(ring(option("classic"))).to be_nil
    expect(css(option("classic"), "background-color")).to eq("rgb(107, 114, 128)")
    expect(css(option("colorblind"), "background-color")).to eq("rgba(0, 0, 0, 0)")
    expect([css("#{option("classic")} .tv-tick", "display"), css("#{option("colorblind")} .tv-tick", "display")]).to eq(%w[block none])

    keys(:tab)
    expect(ring("#room_code")).to be_nil
    expect(css("#room_code", "border-top-color")).to eq(border)
    expect_ring(option("classic"), gray950)

    keys(:arrow_right)
    expect_ring(option("colorblind"), gray950)
    expect(css(option("colorblind"), "background-color")).to eq("rgb(107, 114, 128)")
    expect(ring(option("classic"))).to be_nil
    expect([css("#{option("classic")} .tv-tick", "display"), css("#{option("colorblind")} .tv-tick", "display")]).to eq(%w[none block])

    keys(:tab)
    expect_ring(".tv-button", gray900)
  end

  it "keeps the error line's room, so nothing moves when it shows" do
    resize(1280, 720)
    visit tv_path
    parts = ["#room_code", ".tv-track", ".tv-button", ".tv-card"]
    before = parts.map { |part| rect(part) }
    submit_unknown_code
    expect(page).to have_text("Room not found")
    expect(parts.map { |part| rect(part) }).to eq(before)
    expect(css("#room_code", "border-top-color")).to eq("rgb(239, 68, 68)")
    expect(rect("#room_code_error")["bottom"]).to be_within(1).of(vh(38.2))
  end

  it "fits the four TV windows, inside the margin, with nothing overlapping" do
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_path(code: "NOPE99")
      expect(page).to have_text("Room not found")
      expect_no_page_scroll
      expect(tv_misfits(["h1", ".tv-lead", ".tv-card"])).to eq([]), "#{width}x#{height}"
      expect(tv_misfits(["label[for=room_code]", "#room_code", "#room_code_error", "#card_colors_label", ".tv-track", ".tv-button"])).to eq([]), "#{width}x#{height}"
      # The heading and the options' names stay on one line, in their own boxes.
      expect(rect("h1")["height"]).to be_within(1).of(vh(12))
      cut = page.evaluate_script("[...document.querySelectorAll('.tv-option, .tv-button, #room_code_error, .tv-card')].filter(e => e.scrollWidth > e.clientWidth || e.scrollHeight > e.clientHeight).map(e => e.className)")
      expect(cut).to eq([]), "#{width}x#{height}"
      card = rect(".tv-card")
      expect(card["top"]).to be_within(1).of(vh(14))
      expect(card["width"]).to be_within(1).of(width * 0.44)
    end
  end
end
