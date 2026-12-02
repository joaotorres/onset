# Shared by spec/requests/games/playing*_spec.rb: the player screen during play, as HTML.
RSpec.shared_context "games while playing" do
  let(:game) { Game.create! }

  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
  let!(:cleo) { create_player(game, name: "Cleo", last_seen_at: Time.current) }

  before { game.start! }

  def entries(s) = s.css("[data-scoreboard] li")
  def entry(s, name) = entries(s).find { |li| li.at_css("[data-name]").text.strip == name }
  def buttons(s, text) = s.css("button").select { |b| b.text.strip.start_with?(text) }
end
