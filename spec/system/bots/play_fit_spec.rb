require "rails_helper"

# SPEC.md, §8 Player screen (no page scroll with 8 players and 18 cards); DESIGN v8, Screens > Player screen,
# during play (A bot claiming) and Game over (A bot wins): the bot mark keeps every layout in its box.
RSpec.describe "Player screen with bots in play", type: :system do
  include_context "player screen"

  before do
    start_with(PlayerScreenStates::EIGHT_NAMES.first(5), cards: 0)
    game.update!(status: :waiting)
    %w[hard medium easy].each { |level| game.add_bot!(level) }
    game.update!(status: :playing, board: (0...18).to_a, deck: (18..80).to_a)
  end

  let(:hard_bot) { game.players.find_by!(name: "Hard bot") }

  [[375, 667], [667, 375], [1024, 640]].each do |width, height|
    it "keeps no page scroll at #{width}x#{height} while a bot claims, after its Set and at game over" do
      resize(width, height)

      BotMoveJob.perform_now(hard_bot, hard_bot.reload.bot_timer)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-scoreboard] li", count: 8)
      expect(page).to have_css("[data-card-id]", count: 18)
      expect(page).to have_css("[data-scoreboard] svg[aria-label=bot]", count: 3)
      expect(find("[role=status]", text: "is calling SET!")).to have_css("svg[aria-label=bot]")
      expect(overflow).to eq([0, 0, 0])

      BotSubmitJob.perform_now(game.reload.current_claim)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-found-banner] svg[aria-label=bot]")
      expect(overflow).to eq([0, 0, 0])

      hard_bot.update_column(:score, 9)
      game.update!(status: :ended)
      visit game_controller_path(game.code)
      expect(page).to have_css("[data-standings] li", count: 8)
      expect(find("[data-winner-line]")).to have_text("Hard bot wins with 9")
      scroll_height, inner_height, scroll_width, inner_width = page_scroll
      expect([scroll_height, scroll_width]).to eq([inner_height, inner_width])
    end
  end
end
