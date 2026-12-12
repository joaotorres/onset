# Shared by the spec files in spec/system/waiting_invite/.
RSpec.shared_context "waiting invite" do
  include_context "resizable window"

  let(:game) { Game.create! }
  let(:join_path) { "/games/#{game.code}/players/join" }

  def expect_join_url(url)
    expect(url).to start_with("http")
    expect(URI(url).path).to eq(join_path)
  end

  def add_players(count)
    names = ["Alexandria Pemberton", "Samuel Wainwright", "Priya Ramanathan", "Jonas Oppenheimer",
      "Mei Lin Takahashi", "Tomás Villanueva", "Leopold Fairweather"]
    (names - game.players.pluck(:name)).first(count).each { |name| create_player(game, name: name) }
  end

  def sheet_open?
    page.evaluate_script("document.querySelector('dialog[data-invite-target=sheet]')?.open === true")
  end
end

RSpec.shared_context "waiting invite with a pointer and no Web Share" do
  # A computer window under 720px tall, where Show QR and its sheet show (SPEC §8, The QR on screen; DESIGN v23).
  before do
    resize(1400, 700)
    join_as("Bartholomew Ashworth", code: game.code)
    add_players(1)
    expect(page).to have_css("[data-roster] li", count: 2)
  end
end
