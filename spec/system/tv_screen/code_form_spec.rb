require "rails_helper"

# SPEC, TV screen > Getting there, the start page: focus, a remote's keys alone, the focus and marked looks, and the
# fit (DESIGN v31, Components > TV code form).
RSpec.describe "TV start page", type: :system do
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

  def shift_tab = page.driver.browser.action.key_down(:shift).send_keys(:tab).key_up(:shift).perform

  # The address changes first: a key press never waits for the page it loads.
  def submit_unknown_code
    keys(:tab, "NOPE99", :enter)
    expect(page).to have_current_path(/code=NOPE99/)
  end

  # Every create counts as the eleventh of its minute: the test environment's store never counts.
  def over_the_limit
    allow(ActionController::Base.cache_store).to receive(:increment).and_return(11)
  end

  it "creates a room with one Enter on the opened page" do
    visit tv_path
    expect(focused_id).to eq("create_room")
    keys(:enter)
    expect(page).to have_text("The first to join picks the game options")
    expect(page).to have_current_path("/tv/#{Game.sole.code}")
  end

  it "shows a room by Enter in Room code, and creates none, found or not" do
    visit tv_path
    submit_unknown_code
    expect(page).to have_text("Room not found")
    expect(focused_id).to eq("room_code")
    expect(page).to have_field("Room code", with: "")
    expect(Game.count).to eq(0)

    keys(game.code.downcase, :enter)
    expect(page).to have_current_path("/tv/#{game.code}")
    expect(Game.count).to eq(1)
  end

  it "goes down the page by the keyboard alone, and the card colors go with either button" do
    visit tv_path
    keys(:tab, "NOPE99", :tab, :tab, :arrow_right)
    expect(page).to have_checked_field("Color-blind", visible: :all)
    shift_tab
    keys(:enter)
    expect(page).to have_text("Room not found")
    expect(page).to have_checked_field("Color-blind", visible: :all)
    expect(URI(current_url).query.split("&")).to contain_exactly("code=NOPE99", "card_colors=colorblind")

    keys(:tab, :tab, :arrow_left)
    expect(page).to have_checked_field("Classic", visible: :all)
    3.times { shift_tab }
    expect(focused_id).to eq("create_room")
    keys(:enter)
    expect(page).to have_css(".tv-code-big")
    visit tv_path
    expect(page).to have_checked_field("Classic", visible: :all)
  end

  it "comes back from a refused create on Create a room, its message under it" do
    visit tv_path
    over_the_limit
    keys(:enter)
    expect(page).to have_text("Too many new games. Try again in a minute.")
    expect(focused_id).to eq("create_room")
    expect(Game.count).to eq(0)
  end

  it "rings the focused control only, apart from the marked look" do
    gray900 = "rgb(17, 24, 39)"
    gray950 = "rgb(3, 7, 18)"
    visit tv_path
    expect_ring("#create_room", gray950)
    expect(css("#create_room", "outline-style")).to eq("none")
    border = css("#room_code", "border-top-color")

    keys(:tab)
    expect(ring("#create_room")).to be_nil
    expect_ring("#room_code", gray900)
    expect(css("#room_code", "outline-style")).to eq("none")
    expect(css("#room_code", "border-top-color")).to eq(border)

    keys(:tab)
    expect(ring("#room_code")).to be_nil
    expect_ring(".tv-show", gray900)
    expect(ring(option("classic"))).to be_nil
    expect(css(option("classic"), "background-color")).to eq("rgb(107, 114, 128)")
    expect(css(option("colorblind"), "background-color")).to eq("rgba(0, 0, 0, 0)")
    expect([css("#{option("classic")} .tv-tick", "display"), css("#{option("colorblind")} .tv-tick", "display")]).to eq(%w[block none])

    keys(:tab)
    expect_ring(option("classic"), gray900)
    keys(:arrow_right)
    expect_ring(option("colorblind"), gray900)
    expect(css(option("colorblind"), "background-color")).to eq("rgb(107, 114, 128)")
    expect(ring(option("classic"))).to be_nil
    expect([css("#{option("classic")} .tv-tick", "display"), css("#{option("colorblind")} .tv-tick", "display")]).to eq(%w[none block])
  end

  it "keeps each message's room, so nothing moves when either shows" do
    resize(1280, 720)
    visit tv_path
    parts = ["#create_room", "#room_code", ".tv-show", ".tv-card", "#card_colors_label", ".tv-track"]
    before = parts.map { |part| rect(part) }
    submit_unknown_code
    expect(page).to have_text("Room not found")
    expect(parts.map { |part| rect(part) }).to eq(before)
    expect(css("#room_code", "border-top-color")).to eq("rgb(239, 68, 68)")

    over_the_limit
    click_button "Create a room"
    expect(page).to have_text("Too many new games. Try again in a minute.")
    expect(parts.map { |part| rect(part) }).to eq(before)
    expect(css("#create_room_error", "color")).to eq("rgb(248, 113, 113)")
  end

  it "fits the four TV windows, inside the margin, with nothing overlapping" do
    over_the_limit
    TV_SIZES.each do |width, height|
      resize(width, height)
      visit tv_path
      click_button "Create a room"
      expect(page).to have_text("Too many new games.")
      expect_no_page_scroll
      expect(tv_misfits(["h1", ".tv-lead", "#create_room", "#create_room_error", ".tv-card", "#card_colors_label", ".tv-track"])).to eq([]), "#{width}x#{height}"
      expect(tv_misfits(["label[for=room_code]", "#room_code", "#room_code_error", ".tv-show"])).to eq([]), "#{width}x#{height}"
      # The heading and the options' names stay on one line, in their own boxes.
      expect(rect("h1")["height"]).to be_within(1).of(vh(12))
      cut = page.evaluate_script("[...document.querySelectorAll('.tv-option, .tv-button, .tv-error, .tv-card')].filter(e => e.scrollWidth > e.clientWidth || e.scrollHeight > e.clientHeight).map(e => e.className)")
      expect(cut).to eq([]), "#{width}x#{height}"

      expect([rect("h1")["top"], rect("#create_room")["top"]]).to all(be_within(1).of(vh(6.2)))
      card = rect(".tv-card")
      expect([card["top"], card["height"]]).to match([be_within(1).of(vh(20.8)), be_within(1).of(vh(35.2))])
      expect(card["width"]).to be_within(1).of(width * 0.44)
      expect(rect("#room_code_error")["bottom"]).to be_within(1).of(vh(43.6))
      expect(rect(".tv-track")["bottom"]).to be_within(1).of(vh(74.4))
    end
  end
end
