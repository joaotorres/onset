require "rails_helper"

# SPEC.md, Leaving after the game: a plain link to the landing under Play again on both game over screens.
RSpec.describe "Back to the main screen link" do
  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob") }

  before { game.update!(status: :ended, board: [], deck: [], discard: []) }

  def link_in(node) = node.at_css("a#main_screen_link")

  def expect_plain_link(link)
    expect(link).to be_present
    expect(link.text.squish).to eq("Back to the main screen")
    expect(link[:href]).to eq("/")
    expect(link[:target]).to be_nil
    expect(link[:"data-controller"]).to eq("main-screen-link")
    expect(link[:"data-main-screen-link-screen-param"]).to be_in(%w[big_screen player])
  end

  describe "on the big screen" do
    it "follows Play again, with the screen's name for telemetry" do
      doc = big_screen
      link = link_in(doc)
      expect_plain_link(link)
      expect(link[:"data-main-screen-link-screen-param"]).to eq("big_screen")
      html = doc.at_css("#board").to_html
      expect(html.index("play_again_button")).to be < html.index("main_screen_link")
    end

    it "shows without the host cookie too" do
      expect(cookies["host_game"]).to be_blank
      expect_plain_link(link_in(big_screen))
    end

    it "is not shown while waiting" do
      game.update!(status: :waiting)
      expect(link_in(big_screen)).to be_nil
    end
  end

  describe "on the player screen" do
    it "sits under Play again, outside the standings" do
      node = status
      link = link_in(node)
      expect_plain_link(link)
      expect(link[:"data-main-screen-link-screen-param"]).to eq("player")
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
    end
  end

  it "changes nothing in the room when followed" do
    expect { get root_path }.not_to change { [game.reload.status, game.players.pluck(:id, :score)] }
  end
end
