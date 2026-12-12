require "rails_helper"

RSpec.describe "Player screen game over standings, portrait", type: :system do
  include_context "game over standings"

  include_examples "game over standings fit", 375, 667

  # SPEC §8 Player screen, state 8: in portrait the 12px gap above the Play again block gives first, then the list scrolls inside itself.
  [[false, "Play again"], [true, "the voted line"]].each do |voted, block_name|
    context "with #{block_name}" do
      let(:block) { voted ? "#controller_status p.border-green-700" : "#play_again_button" }

      before { game.update!(start_voters: [game.players.order(:id).first.id]) if voted }

      it "shows all 8 rows with the 12px gap at 375x667" do
        open_portrait_at(667)
        scroll, client = list_scroll
        expect(scroll).to be <= client
        list = rect("[data-standings]")
        8.times do |i|
          row = rect("[data-standings] li:nth-child(#{i + 1})")
          expect(row["top"]).to be >= list["top"]
          expect(row["bottom"]).to be <= list["bottom"]
        end
        expect(gap_above(block)).to eq(12)
        expect_link_whole
      end

      # The heights below moved 32px down with ticket 214: the footer gone and the header on the top row's line.
      it "spends the gap before the list scrolls at 375x618" do
        open_portrait_at(618)
        scroll, client = list_scroll
        expect(scroll).to be <= client
        expect(gap_above(block)).to be < 12
        expect(gap_above(block)).to be >= 0
        expect_link_whole
      end

      it "scrolls the list inside itself with no gap at 375x608" do
        open_portrait_at(608)
        scroll, client, overflow = list_scroll
        expect(scroll).to be > client
        expect(overflow).to eq("auto")
        expect(gap_above(block)).to eq(0)
        expect_link_whole
      end
    end
  end
end
