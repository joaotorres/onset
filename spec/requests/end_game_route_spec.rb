require "rails_helper"

RSpec.describe "The retired End game vote" do
  let(:game) {
    Game.create!.tap { |g| g.update!(status: :playing, board: (0..11).to_a, deck: [], discard: []) }
  }

  it "is no route: POST /games/:code/end_game answers 404" do
    sign_in_player
    post "/games/#{game.code}/end_game"
    expect(response).to have_http_status(:not_found)
  end
end
