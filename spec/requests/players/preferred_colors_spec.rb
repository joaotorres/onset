require "rails_helper"

# SPEC §8 Join page (the second paragraph) and Accounts, Name and colors, Claim profile.
RSpec.describe "Join page with preferred colors", type: :request do
  include_context "players"

  let!(:ada) { User.create!(email_address: "ada@example.com", last_player_name: "Ada", preferred_colors: [presets[2], presets[0]]) }

  def take(*hexes) = hexes.each_with_index { |hex, i| game.players.create!(name: "Other #{hex}#{i}", color: hex) }

  before { log_in("ada@example.com") }

  # A User with a name and preferred colors sees the form only when the straight-in join is refused (SPEC,
  # Accounts, Joining straight in): here the name is already in the room.
  describe "the color the form selects" do
    before { game.players.create!(name: "ada", color: presets[7]) }

    it "is the first preferred color when it is free" do
      join_page
      expect(checked_colors).to eq([presets[2]])
    end

    it "is the second when only the first is taken" do
      take(presets[2])
      join_page
      expect(checked_colors).to eq([presets[0]])
    end

    it "is the first free preset when every preferred color is taken" do
      take(presets[2], presets[0])
      join_page
      expect(checked_colors).to eq([presets[1]])
    end

    it "is the first free preset for a User with no preferred colors" do
      ada.update!(preferred_colors: [])
      join_page
      expect(checked_colors).to eq([presets[0]])
    end

    it "keeps the prefilled name" do
      join_page
      expect(doc.at_css("input[name='player[name]']")["value"]).to eq("Ada")
    end
  end

  describe "a join whose posted color was taken meanwhile" do
    def post_join(color) = post(game_players_path(game.code), params: {player: {name: "Ada", color: color}})

    it "comes back with the first preferred color still free selected" do
      take(presets[4])
      post_join(presets[4])
      expect(response).to have_http_status(:unprocessable_entity)
      expect(checked_colors).to eq([presets[2]])

      take(presets[2])
      post_join(presets[4])
      expect(checked_colors).to eq([presets[0]])
    end

    it "falls back to the next free color after the posted one when no preferred color is free" do
      take(presets[2], presets[0], presets[4])
      post_join(presets[4])
      expect(checked_colors).to eq([presets[5]])
    end

    it "keeps a posted color that is still free" do
      post_join(presets[6])
      expect(response).to redirect_to(game_controller_path(game.code))
      expect(game.players.sole.color).to eq(presets[6])
    end

    it "keeps a free choice on a re-render for another reason" do
      post(game_players_path(game.code), params: {player: {name: "", color: presets[6]}})
      expect(response).to have_http_status(:unprocessable_entity)
      expect(checked_colors).to eq([presets[6]])
    end
  end

  it "leaves preferred_colors alone on a join and writes the name back" do
    post game_players_path(game.code), params: {player: {name: "Ada B", color: presets[7]}}
    ada.reload
    expect(ada.preferred_colors).to eq([presets[2], presets[0]])
    expect(ada.last_player_name).to eq("Ada B")
  end

  it "does not change a guest's join page" do
    reset!
    join_page
    expect(checked_colors).to eq([presets[0]])
  end
end
