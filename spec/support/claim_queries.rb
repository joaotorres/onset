# Counts the statements that read `claims` while the block runs.
module ClaimQueries
  def claim_queries(only: /FROM "claims"/i, &block)
    count = 0
    counter = ->(*, payload) { count += 1 if payload[:sql].match?(only) && payload[:name] != "SCHEMA" }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    count
  end
end

RSpec.configure { |config| config.include ClaimQueries }
