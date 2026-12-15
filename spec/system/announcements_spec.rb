require "rails_helper"

# SPEC Shared: 8. Views & UX, Announcements: each game screen's live region takes its state's sentence on
# each redraw, only when it differs from the last one taken, and starts empty.
RSpec.describe "Announcements", type: :system do
  before do
    driven_by :selenium, using: :headless_chrome
  end

  let(:region) { "main > [role=status]" }

  def region_text = page.evaluate_script("document.querySelector('#{region}').textContent")

  # Counts every change to the region's text from now on.
  def watch_region
    page.execute_script(<<~JS)
      window.__writes = 0
      new MutationObserver(() => window.__writes++)
        .observe(document.querySelector("#{region}"), {childList: true, characterData: true, subtree: true})
    JS
  end

  def writes = page.evaluate_script("window.__writes")

  def expect_region(text)
    expect(page).to have_css(region, exact_text: text, visible: :all)
  end

  def connected
    expect(page).to have_css("turbo-cable-stream-source[connected]", minimum: 1, visible: :all)
  end

  describe "a state change" do
    let!(:room) { host_joins("Alice") }
    let!(:bob) { create_player(room, name: "Bob", last_seen_at: Time.current) }
    let!(:cat) { create_player(room, name: "Cat", last_seen_at: Time.current) }

    before do
      room.start!
      visit game_controller_path(room.code)
      connected
      on("big") do
        visit game_path(room.code)
        connected
      end
    end

    it "puts the sentence in both regions, keeps it on a same-sentence redraw and writes it again when it returns" do
      expect(region_text).to eq("")
      on("big") { expect(region_text).to eq("") }

      room.try_claim!(bob)
      expect_region("Bob is calling SET!")
      on("big") { expect_region("Bob is calling SET!") }

      room.release_claim!
      expect(page).to have_no_css("[data-status-slot] [data-panel]")
      expect_region("")
      watch_region
      room.try_claim!(bob)
      expect_region("Bob is calling SET!")
      expect(writes).to be > 0

      room.release_claim!
      room.call_no_set!(bob)
      expect_region("No Set called by Bob")
      watch_region
      room.join_no_set!(cat)
      expect(page).to have_css("[data-status-slot]", text: "2/3 agreed")
      expect(writes).to eq(0)
      expect(region_text).to eq("No Set called by Bob")
    end

    it "opens empty on a page loaded mid-claim" do
      room.try_claim!(bob)
      visit game_controller_path(room.code)
      expect(page).to have_css("[data-status-slot]", text: "is calling SET!")
      expect(region_text).to eq("")
      on("big") do
        visit game_path(room.code)
        expect(page).to have_css("#announcement", text: "is calling SET!")
        expect(region_text).to eq("")
      end
    end
  end

  describe "Copy link" do
    include_context "waiting invite"
    include_context "waiting invite with a pointer and no Web Share"

    it "writes Link copied to the region, the button still reading Copied ✓" do
      page.execute_script("navigator.clipboard.writeText = () => Promise.resolve()")
      click_button "Copy link"
      expect(page).to have_button("Copied ✓")
      expect_region("Link copied")
      expect(page).to have_button("Copy link", wait: 3)

      page.execute_script("navigator.clipboard.writeText = () => Promise.reject(new Error('denied'))")
      click_button "Copy link"
      expect_region("Couldn't copy the link")
    end
  end
end
