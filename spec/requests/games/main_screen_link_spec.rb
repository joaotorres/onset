require "rails_helper"

# SPEC.md, Leaving after the game: a plain link to the landing under Play again on both game over screens.
# Leaving a shared screen: the big screen's own link while the room waits and plays.
RSpec.describe "Back to the main screen link" do
  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob") }

  before { game.update!(status: :ended, board: [], deck: [], discard: []) }

  def link_in(node) = node.at_css("a#main_screen_link")

  def expect_plain_link(link, screen:, status:)
    expect(link).to be_present
    expect(link.text.squish).to eq("Back to the main screen")
    expect(link[:href]).to eq("/")
    expect(link[:target]).to be_nil
    expect(link[:"data-turbo-confirm"]).to be_nil
    expect(link[:"data-controller"]).to eq("main-screen-link")
    expect(link[:"data-main-screen-link-screen-param"]).to eq(screen)
    expect(link[:"data-main-screen-link-status-param"]).to eq(status)
  end

  describe "on the big screen" do
    it "follows Play again, with the screen's name and the state for telemetry" do
      doc = big_screen
      expect_plain_link(link_in(doc), screen: "big_screen", status: "ended")
      html = doc.at_css("#board").to_html
      expect(html.index("play_again_button")).to be < html.index("main_screen_link")
    end

    it "shows without the host cookie too" do
      expect(cookies["host_game"]).to be_blank
      expect_plain_link(link_in(big_screen), screen: "big_screen", status: "ended")
    end

    # The room's updates replace each hook root and never this link; the stylesheet hides it once the game ends.
    it "has one of its own outside every hook root, the only one while waiting and playing, host or not" do
      hooks = "#board, #scoreboard, #announcement, #start_button, #room_tile"
      expect(cookies["host_game"]).to be_blank
      [game, host_room].each do |room|
        2.times { create_player(room) } if room != game
        %i[waiting playing].each do |state|
          (state == :playing) ? room.start! : room.update!(status: state)
          get game_path(room.code)
          links = doc.css("a[href='/']")
          expect(links.map { |link| link["id"] }).to eq(["leave_room_link"])
          expect_plain_link(links.first, screen: "big_screen", status: nil)
          expect(links.first.ancestors(hooks)).to be_empty
        end
      end
    end
  end

  describe "on the player screen" do
    it "sits under Play again, outside the standings" do
      node = status
      link = link_in(node)
      expect_plain_link(link, screen: "player", status: "ended")
      html = node.to_html
      expect(html.index("play_again_button")).to be < html.index("main_screen_link")
      expect(html.index("data-standings")).to be < html.index("main_screen_link")
      expect(link.ancestors.map { |a| a[:"data-standings"] }.compact).to be_empty
    end

    it "sits under the voted line once the player has voted" do
      game.update!(start_voters: [alice.id])
      node = status
      expect(node.at_css("#play_again_button")).to be_nil
      html = node.to_html
      expect(html.index("Ready ✓")).to be < html.index("main_screen_link")
    end

    it "is not shown while waiting" do
      game.update!(status: :waiting)
      expect(link_in(status)).to be_nil
      expect(doc.css("a[href='/']")).to be_empty
    end
  end

  it "changes nothing in the room when followed" do
    expect { get root_path }.not_to change { [game.reload.status, game.players.pluck(:id, :score)] }
  end
end
