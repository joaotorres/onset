# Shared by the spec files in spec/system/stimulus_polish/. The claim state
# they start from is setup_claim_state (claim_state.rb).
RSpec.shared_context "stimulus polish" do
  before { driven_by :selenium, using: :headless_chrome }
end
