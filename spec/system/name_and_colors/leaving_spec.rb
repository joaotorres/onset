require "rails_helper"

# SPEC, Accounts, Name and colors (When it is asked): nothing forces the page.
RSpec.describe "Name and colors, leaving the page", type: :system do
  include_context "name and colors page"

  it "leaves by the wordmark logged in with no name, and the next login opens the page again" do
    first_login
    click_link "Onset", match: :first
    expect(page).to have_current_path(root_path)
    expect(page).to have_content("Logged in as ada@example.com")
    click_button "Log out"
    expect(page).to have_link("Log in to keep your stats")

    first_login
  end
end
