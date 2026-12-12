require "rails_helper"

# Ticket 216: a room without Hide scores keeps the Waiting header's score, "Score" and 0 in portrait
# and the 0 in the landscape and computer top row.
RSpec.describe "Waiting header score", type: :request do
  let(:game) { Game.create! }
  let!(:alice) { sign_in_player }

  before { create_player(game, name: "Bob", last_seen_at: Time.current) }

  it "shows Score and 0 in the header and 0 in the top row" do
    s = status
    header = s.at_css("header")
    expect(header.text.squish).to eq("Alice Score 0 Room #{game.code}")
    top_row = s.at_css("[data-waiting-top-row]")
    expect(top_row.text.squish).to eq("Alice 0")
    expect(s.css("[data-hidden-score]")).to be_empty
  end
end
