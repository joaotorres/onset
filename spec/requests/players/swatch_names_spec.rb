require "rails_helper"

# SPEC.md §8 Join page, first paragraph: the swatches' screen reader names.
RSpec.describe "The join page's color swatch names" do
  let(:game) { Game.create! }
  let(:presets) { Player::PRESET_COLORS }

  def page = Nokogiri::HTML(response.body)

  def radios = page.css("input[type=radio][name='player[color]']")

  it "names a fresh room's swatches Color 1 to Color 8 in preset order, the selected one too" do
    get new_game_player_path(game.code)
    expect(radios.map { |r| r["aria-label"] }).to eq((1..8).map { |n| "Color #{n}" })
    expect(radios.count { |r| r["checked"] }).to eq(1)
    expect(radios.map { |r| r["name"] }.uniq).to eq(["player[color]"])
  end

  it "names a taken swatch with its taker, a bot included, and keeps it disabled" do
    game.players.create!(name: "Alex", color: presets[2])
    game.players.create!(name: "Easy bot", color: presets[4], bot_level: :easy)
    get new_game_player_path(game.code)
    names = radios.map { |r| r["aria-label"] }
    expect(names[2]).to eq("Color 3, taken by Alex")
    expect(names[4]).to eq("Color 5, taken by Easy bot")
    expect(names.values_at(0, 1, 3, 5, 6, 7)).to eq(["Color 1", "Color 2", "Color 4", "Color 6", "Color 7", "Color 8"])
    expect(radios.select { |r| r["disabled"] }.map { |r| r["id"] }).to eq(%w[color_2 color_4])
  end

  it "names the swatches the same way in a full room" do
    presets.each_with_index { |hex, i| game.players.create!(name: "P#{i + 1}", color: hex) }
    get new_game_player_path(game.code)
    expect(radios.map { |r| r["aria-label"] }).to eq((1..8).map { |n| "Color #{n}, taken by P#{n}" })
  end

  it "names them the same way when a lost color race re-renders the page" do
    game.players.create!(name: "Alex", color: presets[0])
    post game_players_path(game.code), params: {player: {name: "Bea", color: presets[0]}}
    expect(radios.map { |r| r["aria-label"] }.first(2)).to eq(["Color 1, taken by Alex", "Color 2"])
  end

  it "escapes HTML characters in the taker's name" do
    game.players.create!(name: "<b>x</b>", color: presets[0])
    get new_game_player_path(game.code)
    expect(response.body).not_to include('aria-label="Color 1, taken by <b>')
    expect(radios.first["aria-label"]).to eq("Color 1, taken by <b>x</b>")
  end
end
