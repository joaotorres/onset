require "rails_helper"

# SPEC.md, AI opponent > Adding a bot (Who, Accessible names); §8 Player screen (1. Waiting).
# The add-bot row is rendered inside #controller_status from host_player_id.
RSpec.describe "The add-bot row on the player screen" do
  let!(:game) { host_room }

  def join(name, color: presets.first, session: self)
    session.post game_players_path(game.code), params: {player: {name: name, color: color}}
  end

  def row(session = self)
    Nokogiri::HTML(session.response.body).at_css("#controller_status [role=group][aria-label='Add a bot']")
  end

  it "shows the host's waiting screen a three-level group under the roster, before the invite" do
    join("Alice")
    get game_controller_path(game.code)
    group = row
    expect(group).to be_present
    expect(group.css("button").map { |b| b["aria-label"] }).to eq(["Add Easy bot", "Add Medium bot", "Add Hard bot"])
    expect(group.css("button").map { |b| b["disabled"] }).to all(be_nil)
    expect(group.css("button").map { |b| b["id"] }.uniq.size).to eq(3)
    expect(group.at_css("#add_bot_full")).to be_nil
    expect(group.at_css("form")["action"]).to eq(game_bots_path(game.code))
    page = Nokogiri::HTML(response.body)
    order = page.css("#controller_status [data-roster], #controller_status [role=group][aria-label='Add a bot'], #controller_status section[aria-label=Invite]")
    expect(order.map { |n|
      if n.name == "ul"
        :roster
      else
        ((n["aria-label"] == "Invite") ? :invite : :add_bot)
      end
    }).to eq([:roster, :add_bot, :invite])
  end

  it "shows no other player's screen the row" do
    join("Alice")
    open_session do |other|
      join("Bob", color: presets.second, session: other)
      other.get game_controller_path(game.code)
      expect(row(other)).to be_nil
      expect(other.response.body).to include("Bob")
    end
  end

  it "shows no row to a player in a room made without a host browser" do
    plain = Game.create!
    post game_players_path(plain.code), params: {player: {name: "Alice", color: presets.first}}
    get game_controller_path(plain.code)
    expect(row).to be_nil
  end

  it "disables the three buttons with Room full described by aria-describedby at 8 players" do
    join("Alice")
    7.times { game.add_bot!("easy") }
    get game_controller_path(game.code)
    group = row
    expect(group.css("button").map { |b| b["disabled"] }).to all(be_present)
    full = group.at_css("#add_bot_full")
    expect(full.text).to include("Room full")
    expect(group.css("button").map { |b| b["aria-describedby"] }).to all(eq("add_bot_full"))
  end

  it "is gone once play starts" do
    join("Alice")
    game.add_bot!("easy")
    game.start!
    get game_controller_path(game.code)
    expect(row).to be_nil
  end

  # The cookie is the check, not the column.
  it "still answers 403 to a browser with no host cookie, even as the player host_player_id names" do
    join("Alice")
    host_id = game.reload.host_player_id
    expect(host_id).to be_present

    open_session do |other|
      other.cookies[:player_token] = cookies[:player_token]
      other.post game_bots_path(game.code), params: {level: "easy"}
      expect(other.response).to have_http_status(:forbidden)
    end
    expect(game.players.count).to eq(1)
  end
end
