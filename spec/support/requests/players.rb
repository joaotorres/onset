# Shared by the spec files in spec/requests/players/.
RSpec.shared_context "players" do
  let(:game) { Game.create! }
  # The player screen's status area of the response already fetched (no GET,
  # unlike Screens#status). A memoized let: one parse, so nodes compare by identity.
  let(:shown_status) { doc.at_css("#controller_status") }

  def show
    get game_controller_path(game.code)
    expect(response).to have_http_status(:ok)
  end

  def join_page(code = game.code) = get(join_game_players_path(code))

  def agree_button = shown_status.css("button").find { |b| b.text.strip == "I agree, no Set" }

  def color_radios = Nokogiri::HTML(response.body).css("input[type=radio][name='player[color]']")
  def checked_colors = color_radios.select { |r| r["checked"] }.map { |r| r["value"] }
  def radio_for(hex) = color_radios.find { |r| r["value"] == hex }
end
