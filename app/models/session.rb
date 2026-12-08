# One login of one browser (SPEC, Accounts, Login), from Rails' authentication generator. It lasts a year from
# its last use, which `updated_at` marks: each page a logged-in browser loads touches it (Authentication).
class Session < ApplicationRecord
  LIFETIME = 1.year

  belongs_to :user

  scope :active, -> { where(updated_at: LIFETIME.ago..) }
  scope :unused, -> { where(updated_at: ...LIFETIME.ago) }
end
