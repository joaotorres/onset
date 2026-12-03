require "rails_helper"

# SPEC §7, Screens ignore broadcasts older than what they show: a pick writes the claim and
# not the game, so the claim's updated_at is in the board's and the status's versions.
RSpec.describe "Stale pick broadcasts", type: :system do
  include_context "pick ring"

  def page_version(id) = find("##{id}")["data-version"].to_i

  def render_board = ApplicationController.render(partial: "games/board", locals: {game: game.reload})

  it "drops an older pick's board delivered after a newer one" do
    resize(1920, 1080)
    claim = claim_on_big_screen(picks: [0])
    visit_big_screen
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    expect(page).to have_css(big_ring, count: 1)
    older = render_board

    claim.pick!([0, 5])
    expect(page).to have_css(big_ring, count: 2)
    newest = page_version("board")
    expect(newest).to be > older[/data-version="(\d+)"/, 1].to_i

    Turbo::StreamsChannel.broadcast_replace_to("game:#{game.code}", target: "board", html: older)
    Turbo::StreamsChannel.broadcast_replace_to("game:#{game.code}", target: "announcement",
      html: %(<div id="announcement" data-version="#{page_version("announcement") + 1}"><p>SENTINEL</p></div>))

    expect(page).to have_css("#announcement", text: "SENTINEL")
    expect(page).to have_css(big_ring, count: 2)
    expect(page_version("board")).to eq(newest)
  end

  it "drops an older pick's status delivered after a newer one on a player screen" do
    resize(375, 667)
    claim = watch_claim_as_alice(picks: [0])
    expect(page).to have_css(player_ring, count: 1)
    alice = claim.game.players.find_by!(name: "Alice")
    older = ApplicationController.render(partial: "players/controller_status", locals: {player: alice, game: claim.game.reload})

    claim.pick!([0, 5])
    expect(page).to have_css(player_ring, count: 2)
    newest = page_version("controller_status")

    Turbo::StreamsChannel.broadcast_replace_to("player:#{alice.id}", target: "controller_status", html: older)
    Turbo::StreamsChannel.broadcast_replace_to("player:#{alice.id}", target: "controller_status",
      html: %(<div id="controller_status" data-version="#{newest + 1}"><p>SENTINEL</p></div>))

    expect(page).to have_css("#controller_status", text: "SENTINEL")
    expect(older[/data-version="(\d+)"/, 1].to_i).to be < newest
  end
end
