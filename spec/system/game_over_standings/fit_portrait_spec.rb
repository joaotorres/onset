require "rails_helper"

RSpec.describe "Player screen game over standings, portrait", type: :system do
  include_context "game over standings"

  include_examples "game over standings fit", 375, 667

  # SPEC §8 Player screen, state 8: in portrait the 12px gap above the Play again block gives first, then the list scrolls inside itself.
  [[false, "Play again"], [true, "the voted line"]].each do |voted, block_name|
    context "with #{block_name}" do
      let(:block) { voted ? "#controller_status p.border-green-700" : "#play_again_button" }

      before { game.update!(start_voters: [game.players.order(:id).first.id]) if voted }

      def open_at(height)
        resize(375, height)
        visit game_controller_path(game.code)
        expect(page).to have_css("[data-standings] li", count: 8)
        expect(page).to have_css("#main_screen_link")
      end

      def list_scroll = page.evaluate_script("(() => { const l = document.querySelector('[data-standings]'); return [l.scrollHeight, l.clientHeight, getComputedStyle(l).overflowY]; })()")

      def gap = (rect(block)["top"] - rect("[data-standings]")["bottom"]).round(1)

      def expect_link_whole
        expect_no_page_scroll
        link = rect("#main_screen_link")
        expect(link["height"]).to eq(44)
        expect(link["bottom"]).to be <= page.evaluate_script("window.innerHeight")
      end

      it "shows all 8 rows with the 12px gap at 375x667" do
        open_at(667)
        scroll, client = list_scroll
        expect(scroll).to be <= client
        list = rect("[data-standings]")
        8.times do |i|
          row = rect("[data-standings] li:nth-child(#{i + 1})")
          expect(row["top"]).to be >= list["top"]
          expect(row["bottom"]).to be <= list["bottom"]
        end
        expect(gap).to eq(12)
        expect_link_whole
      end

      it "spends the gap before the list scrolls at 375x650" do
        open_at(650)
        scroll, client = list_scroll
        expect(scroll).to be <= client
        expect(gap).to be < 12
        expect(gap).to be >= 0
        expect_link_whole
      end

      it "scrolls the list inside itself with no gap at 375x640" do
        open_at(640)
        scroll, client, overflow = list_scroll
        expect(scroll).to be > client
        expect(overflow).to eq("auto")
        expect(gap).to eq(0)
        expect_link_whole
      end
    end
  end
end
