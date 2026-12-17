require "rails_helper"

# SPEC Forfeit, Player screen: the control, the Forfeited state, the live region's sentence.
RSpec.describe "The player screen and Forfeit" do
  include_context "players"

  let(:me) { sign_in_player(name: "Alice") }
  let!(:bob) { create_player(game, name: "Bob", color: "#2ECC71", last_seen_at: Time.current) }
  let!(:carol) { create_player(game, name: "Carol", color: "#F1C40F", last_seen_at: Time.current) }

  def screen = status

  def play!
    me
    game.start!
  end

  it "shows the control during play, its confirm posting to the forfeit path" do
    play!
    expect(screen.at_css("#forfeit_button").text).to include("Forfeit")
    expect(screen.at_css("#forfeit_sheet form[action='#{forfeit_game_path(game.code)}']")).to be_present
    expect(screen.at_css("#forfeit_sheet").text).to include("Forfeit this game?", "Your score stays at 0.")
  end

  it "has no control while waiting or after the game ended" do
    me
    expect(screen.at_css("#forfeit_button")).to be_nil
    game.start!
    game.update!(status: :ended)
    expect(screen.at_css("#forfeit_button")).to be_nil
  end

  it "has no control for a forfeiter, who gets the Forfeited state, no SET!, no pill and a read-only board" do
    play!
    game.forfeit!(me)
    node = screen
    expect(node.at_css("#forfeit_button")).to be_nil
    expect(node.at_css("[data-forfeited]").text).to include("You forfeited", "Your score stays at 0")
    expect(node.at_css("#set_button")).to be_nil
    expect(node.at_css("[data-pill-slot]")).to be_nil
    expect(node.css("form[action='#{game_claims_path(game.code)}']")).to be_empty
  end

  it "names the sentence once: the Forfeited state, never an empty data-announce, not a panel's" do
    play!
    game.call_no_set!(bob)
    game.forfeit!(me)
    node = screen
    expect(node.css("[data-announce]").map { |n| n["data-announce"] }).to eq(["You forfeited"])
    expect(node.at_css("[data-status-slot]").text).to include("No Set")
  end

  it "never shows the number in a Hide scores room, the confirm included" do
    game.update!(hide_scores: true)
    play!
    me.update!(score: 3)
    expect(screen.at_css("#forfeit_sheet").text).to include("Your score stays as it is.")
    expect(screen.at_css("#forfeit_sheet").text).not_to match(/stays at/)
    game.forfeit!(me.reload)
    expect(screen.at_css("[data-forfeited] p:last-child").text.strip).to eq("Your score stays as it is")
    expect(screen.at_css("[data-forfeited]").text).not_to match(/stays at/)
  end

  it "counts only players in play in the No Set agreed total on the player screen" do
    play!
    game.call_no_set!(bob)
    expect(screen.text).to include("1/3 agreed")
    game.forfeit!(carol)
    expect(screen.text).to include("1/2 agreed")
  end
end
