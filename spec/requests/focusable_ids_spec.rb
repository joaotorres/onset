require "rails_helper"

# SPEC.md, Shared: 7 > Hooks that must survive any markup change (Keyboard focus survives a redraw):
# every button, link and form field inside a hook root carries an id, unique on the page and the same on
# every render, so Turbo hands the focus back after a stream replace. Holds every control a later ticket adds.
RSpec.describe "Ids on the controls inside every hook root", type: :request do
  let(:hooks) { %w[board scoreboard announcement start_button room_tile controller_status] }
  let(:focusable) { "a[href], button, input:not([type=hidden]), select, textarea" }

  let!(:game) { host_room }
  let!(:me) do
    post game_players_path(game.code), params: {player: {name: "Ada", color: Player::PRESET_COLORS.first}}
    game.players.find_by!(name: "Ada")
  end

  def controls(html)
    doc = Nokogiri::HTML(html)
    nodes = hooks.filter_map { |id| doc.at_css("##{id}") }.flat_map { |root| root.css(focusable) }.uniq
    [doc, nodes]
  end

  # Renders the page twice in the same state and checks each control's id.
  def expect_ids_on(path, at_least: 1)
    get path
    doc, nodes = controls(response.body)
    ids = nodes.map { |node| node["id"] }
    expect(nodes.size).to be >= at_least
    expect(ids).to all(be_present), "controls without an id: #{nodes.reject { |n| n["id"].present? }.map(&:to_html).join("\n")}"
    page_ids = doc.css("[id]").map { |node| node["id"] }
    ids.each { |id| expect(page_ids.count(id)).to eq(1), "#{id} is not unique on the page" }
    expect(ids & hooks).to be_empty

    get path
    expect(controls(response.body).last.map { |node| node["id"] }).to eq(ids)
    ids
  end

  def big_screen_ids = expect_ids_on(game_path(game.code))

  def player_screen_ids = expect_ids_on(game_controller_path(game.code))

  context "while waiting" do
    it "covers the big screen alone, with Start game, and full" do
      expect(big_screen_ids).to include("add_bot_easy", "add_bot_medium", "add_bot_hard", "start_game_button")
      create_player(game, name: "Alex")
      expect(big_screen_ids).to include("start_game_button")
      6.times { |i| create_player(game, name: "P#{i}") }
      expect(big_screen_ids).to include("add_bot_easy")
    end

    it "covers each bot's remove control, on the big screen and the host's player screen" do
      bots = Array.new(2) { game.add_bot!("easy") }
      expected = bots.map { |b| "remove_bot_#{b.id}" }
      expect(big_screen_ids).to include(*expected)
      expect(player_screen_ids).to include(*expected)
    end

    it "covers the player screen alone, before and after the ready vote" do
      expect(player_screen_ids).to include("how_to_play_link", "invite_link_button", "show_qr_button", "big_screen_link", "qr_sheet_done_button")
      create_player(game, name: "Alex")
      expect(player_screen_ids).to include("ready_button")
      game.vote_start!(me)
      expect(player_screen_ids).not_to include("ready_button")
    end
  end

  context "while playing" do
    let!(:other) { create_player(game, name: "Alex", last_seen_at: Time.current) }
    let!(:third) { create_player(game, name: "Sam", last_seen_at: Time.current) }

    before do
      me.update!(last_seen_at: Time.current)
      game.start!
    end

    def lock(player) = player.update!(locked_until: 5.seconds.from_now)

    it "covers the big screen" do
      get game_path(game.code)
      expect(controls(response.body).last).to be_empty
    end

    it "covers idle, with SET!, No Set and the cards" do
      ids = player_screen_ids
      expect(ids).to include("set_button", "no_set_button", "board_card_#{game.board.first}")
    end

    it "covers someone else claiming" do
      game.try_claim!(other)
      expect(player_screen_ids).to include("set_button", "no_set_button")
    end

    it "covers claiming (mine)" do
      game.try_claim!(me)
      expect(player_screen_ids).to include("submit_button", "board_card_#{game.board.first}")
    end

    it "covers the No Set countdown, refusable, agreed and locked out" do
      game.call_no_set!(other)
      expect(player_screen_ids).to include("set_button", "refuse_no_set_button", "agree_no_set_button")
      lock(me)
      expect(player_screen_ids).to include("set_button")
      game.join_no_set!(me)
      expect(player_screen_ids).to include("set_button")
    end

    it "covers No Set blocked after a refusal" do
      game.call_no_set!(other)
      game.refuse_no_set!(third)
      expect(player_screen_ids).to include("set_button", "no_set_button")
    end

    it "covers locked out" do
      lock(me)
      expect(player_screen_ids).to include("set_button", "no_set_button")
    end

    it "covers ended, on both screens" do
      game.update!(status: :ended)
      expect(big_screen_ids).to eq(["play_again_button", "main_screen_link"])
      expect(player_screen_ids).to eq(["play_again_button", "main_screen_link"])
    end
  end
end
