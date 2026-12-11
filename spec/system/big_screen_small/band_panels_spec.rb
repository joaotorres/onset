require "rails_helper"

# SPEC §8 Big screen, Announcement band and Small windows; DESIGN v22, Shared: Rules added in v22: the Claiming,
# No Set and Refused panels at their compact sizes inside the 144px, 112px and 80px band, a 20-character name cut
# with an ellipsis on the headline's first line.
RSpec.describe "Big screen on small windows, band panels", type: :system do
  include_context "small band panels"

  before { play_long_names }

  {"Claiming" => :claiming!, "No Set" => :no_set!, "Refused" => :refused!}.each do |panel, state|
    it "fits the #{panel} panel inside the band at every small window, dark and light" do
      send(state)
      visit_big_screen
      expect_panel_fits
    end
  end

  # On P1 the 20-character name is wider than the headline and is cut; on L1 the play column is wide enough for it.
  it "cuts the caller's 20-character name with an ellipsis where it does not fit" do
    claiming!
    visit_big_screen
    {[375, 667] => true, [390, 844] => true, [667, 375] => false}.each do |(width, height), cut|
      at(width, height)
      name = page.evaluate_script("(() => { const e = document.querySelector('[data-band-name]'); return e.scrollWidth > e.clientWidth })()")
      expect(name).to be(cut), "at #{width}x#{height}"
      expect(page).to have_css("#announcement [data-band-headline]", text: "is calling SET!")
    end
  end

  it "keeps a bot caller's bot mark inside the band beside the verb phrase" do
    band_caller.update!(bot_level: :easy)
    claiming!
    visit_big_screen
    [[375, 667], [667, 375]].each do |width, height|
      at(width, height)
      expect(page).to have_css("#announcement [data-band-headline] [data-bot-mark]")
      expect(band_misfits).to eq([]), "at #{width}x#{height}"
    end
  end

  it "sizes the band at 144px and 80px as DESIGN v22 draws them" do
    claiming!
    visit_big_screen
    at(375, 667)
    expect(rect("#announcement [data-band-ring]")["width"]).to eq(80)
    expect(font_px("#announcement [data-band-headline]")).to eq("22px")
    at(667, 375)
    expect(rect("#announcement [data-band-ring]")["width"]).to eq(56)
    expect(font_px("#announcement [data-band-headline]")).to eq("17px")
  end

  def count_place
    page.evaluate_script(<<~JS)
      (() => {
        const box = s => document.querySelector(s).getBoundingClientRect()
        const count = box("[data-band-count]"), text = box("[data-band-text]"), sub = box("[data-band-subline]")
        return {right: count.left >= text.right - 0.5, under: count.top >= sub.bottom - 0.5, text: document.querySelector("[data-band-count]").textContent.replace(/\\s+/g, " ").trim()}
      })()
    JS
  end

  it "puts the No Set count at the right on L1 and under the subline in portrait" do
    no_set!
    visit_big_screen
    at(667, 375)
    expect(count_place).to eq("right" => true, "under" => false, "text" => "3/8 agreed")
    at(375, 667)
    expect(count_place).to eq("right" => false, "under" => true, "text" => "3/8 agreed")
  end
end
