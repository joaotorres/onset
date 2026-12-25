require "rails_helper"

# SPEC, TV screen > How it updates, Lost connection and Scripts off. The page's timers run 20 times faster.
RSpec.describe "TV screen lost connection", type: :system do
  include_context "tv polls"

  let(:tv_speed) { 20 }
  let(:game) { Game.create! }

  # Each state request waits here for its answer, so the page stands still between two of them.
  let(:answers) { Queue.new }

  before do
    2.times { create_player(game, last_seen_at: Time.current) }
    queue = answers
    allow_any_instance_of(TvsController).to receive(:state).and_wrap_original do |original, *|
      answer = queue.pop
      controller = original.receiver
      (answer == 200) ? original.call : controller.head(answer)
    end
  end

  # Lets a request still waiting go, whatever the example did.
  after { 50.times { answers << 200 } }

  def answer(status)
    wait_for_polls(1) { answers << status }
  end

  # Where everything on the screen stands, but the line itself.
  def places
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll(".tv-room, .tv-room *")].map(e => {
        const r = e.getBoundingClientRect()
        return [r.left, r.top, r.width, r.height].join()
      })
    JS
  end

  def expect_reconnecting_line
    expect(page).to have_css(".tv-line", text: "Reconnecting…", count: 1)
    line = rect(".tv-line")
    row = rect(".tv-status")
    expect(line.values_at("left", "top", "bottom")).to eq(row.values_at("left", "top", "bottom"))
    expect(css(".tv-line", "color")).to eq("rgb(209, 213, 219)")
    expect(css(".tv-line", "font-size").to_f).to be_within(0.1).of(vh(2.7))
  end

  [500, 429].each do |status|
    it "says Reconnecting… after 3 answers of #{status} in a row, until a 200, moving nothing" do
      visit tv_room_path(game.code)
      before = places
      2.times { answer(status) }
      expect(page).to have_no_text("Reconnecting…")
      answer(200)
      2.times { answer(status) }
      expect(page).to have_no_text("Reconnecting…")

      answer(status)
      expect_reconnecting_line
      expect(places).to eq(before)

      answer(200)
      expect(page).to have_no_text("Reconnecting…")
      expect(places).to eq(before)
    end
  end

  describe "with no answer" do
    let(:tv_timeout_speed) { 20 }

    it "gives up on a request after 5 seconds, and keeps the room" do
      visit tv_room_path(game.code)
      wait_for_polls(3)
      expect(page.evaluate_script("window.timeoutAsked")).to eq(5000)
      expect_reconnecting_line
      expect(page).to have_text("0 of 2 ready")

      50.times { answers << 200 }
      expect(page).to have_no_text("Reconnecting…")
    end
  end

  it "says the screen needs JavaScript with scripts off" do
    bridge = page.driver.browser
    bridge.execute_cdp("Emulation.setScriptExecutionDisabled", value: true)
    visit tv_room_path(game.code)
    expect(page).to have_css(".tv-line", text: "This screen needs JavaScript to update.", count: 1)
    expect(page).to have_text("0 of 2 ready")
    expect(page).to have_no_text("Reconnecting…")
  ensure
    bridge.execute_cdp("Emulation.setScriptExecutionDisabled", value: false)
  end
end
