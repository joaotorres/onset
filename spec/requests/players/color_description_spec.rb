require "rails_helper"

# SPEC.md §8 Join page, first paragraph: the color hint or error is the group's description, invalid on each free swatch.
RSpec.describe "The join page's color group description" do
  let(:game) { Game.create! }
  let(:hint) { "Faded colors are taken; each one's letter shows who has it." }

  def page = Nokogiri::HTML(response.body)

  def fieldset = page.at_css("form[action$='/players'] fieldset")

  def radios = page.css("input[type=radio][name='player[color]']")

  it "describes the group by the hint when a color is taken, with no radio invalid" do
    game.players.create!(name: "Alex", color: presets[0])
    get new_game_player_path(game.code)
    expect(fieldset["aria-describedby"]).to eq("player_color_hint")
    expect(page.at_css("#player_color_hint").text).to eq(hint)
    expect(radios.map { |r| r["aria-invalid"] }.compact).to be_empty
  end

  it "has no description and no invalid radio in a fresh room" do
    get new_game_player_path(game.code)
    expect(fieldset["aria-describedby"]).to be_nil
    expect(radios.map { |r| r["aria-invalid"] }.compact).to be_empty
  end

  it "describes the group by the error and marks each enabled radio invalid after a lost color race" do
    game.players.create!(name: "a", color: presets[0])
    allow_any_instance_of(Player).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)
    post game_players_path(game.code), params: {player: {name: "Bob", color: presets[0]}}
    expect(fieldset["aria-describedby"]).to eq("player_color_error")
    expect(page.at_css("#player_color_error").text).to include("has already been taken in this game")
    enabled, disabled = radios.partition { |r| r["disabled"].nil? }
    expect(enabled).not_to be_empty
    expect(enabled.map { |r| r["aria-invalid"] }.uniq).to eq(["true"])
    expect(disabled.map { |r| r["aria-invalid"] }.compact).to be_empty
  end

  it "leaves the radios valid on a name error and keeps the name field's own attributes" do
    game.players.create!(name: "Alex", color: presets[0])
    post game_players_path(game.code), params: {player: {name: "ALEX", color: presets[1]}}
    expect(radios.map { |r| r["aria-invalid"] }.compact).to be_empty
    name = page.at_css("input#player_name")
    expect(name["aria-invalid"]).to eq("true")
    expect(name["aria-describedby"]).to eq("player_name_error")
  end

  it "describes the group by the hint in a full room, with the base error box" do
    presets.each_with_index { |hex, i| game.players.create!(name: "P#{i + 1}", color: hex) }
    get new_game_player_path(game.code)
    expect(fieldset["aria-describedby"]).to eq("player_color_hint")
    expect(radios.map { |r| r["aria-invalid"] }.compact).to be_empty
    expect(page.at_css("[role=alert]").text).to include("This room is full")
  end
end
