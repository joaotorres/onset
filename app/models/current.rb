# The request's login (Rails' authentication generator): nil for a guest.
class Current < ActiveSupport::CurrentAttributes
  attribute :session
  delegate :user, to: :session, allow_nil: true
end
