# Shared by the spec files in spec/system/realtime_sync/.
RSpec.shared_context "realtime sync" do
  before do
    driven_by :selenium, using: :headless_chrome
  end

  before do
    @code = host_big_screen.code

    on("phone1") { join_as("Alice", swatch: 0, code: @code) }
    on("phone2") { join_as("Bob", swatch: 1, code: @code) }

    # Both phones vote to start; the board follows via broadcast.
    on("phone1") { click_button "I'm ready" }
    on("phone2") { click_button "I'm ready" }
    on("phone1") { expect(page).to have_button("SET!") }
    on("phone2") { expect(page).to have_button("SET!") }
  end
end
