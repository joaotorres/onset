require "rails_helper"

# SPEC Shared: 8. Views & UX, Language: every page the application layout
# renders declares lang="en" on its <html> (WCAG 3.1.1, ticket 230).
RSpec.describe "The page language" do
  let(:game) { Game.create! }

  def html = doc.at_css("html")

  {
    "landing" => -> { root_path },
    "How to play" => -> { how_to_play_path },
    "big screen" => -> { game_path(game.code) },
    "join page" => -> { join_game_players_path(game.code) },
    "TV code form" => -> { tv_path },
    "TV screen" => -> { tv_room_path(game.code) }
  }.each do |name, path|
    it "sets lang=en on the #{name}" do
      get instance_exec(&path)
      expect(html["lang"]).to eq("en")
    end
  end

  it "sets lang=en on the player screen" do
    sign_in_player
    get game_controller_path(game.code)
    expect(html["lang"]).to eq("en")
  end

  it "keeps the theme and card colours on the same <html>" do
    cookies[:theme] = "light"
    cookies[:card_colors] = "colorblind"
    get root_path
    expect(html["lang"]).to eq("en")
    expect(html["data-theme"]).to eq("light")
    expect(html["data-card-colors"]).to eq("colorblind")
  end

  it "sets lang=en on the mail layout" do
    expect(Rails.root.join("app/views/layouts/mailer.html.erb").read).to include('<html lang="en">')
  end
end
