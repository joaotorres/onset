# A finished standard game for a user (SPEC, Accounts, Stats). Passed attributes win.
module GameResults
  def game_result(user, **attrs)
    GameResult.create!({user: user, mode: "standard", player_count: 2, finished_at: Time.current}.merge(attrs))
  end
end

RSpec.configure do |config|
  config.include GameResults, type: :model
  config.include GameResults, type: :request
end
