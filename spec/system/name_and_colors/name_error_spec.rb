require "rails_helper"

# SPEC, Accounts, Name and colors (The page: the name's errors); DESIGN v17, Screens > Name and colors.
RSpec.describe "Name and colors, a name error", type: :system do
  include_context "name and colors page"

  it "shows a blank name's message under the field and keeps the marks" do
    first_login
    tap_swatch(2)
    click_button "Save"
    expect(page).to have_css("#name_error", text: "Name can't be blank")
    expect(hidden).to eq([presets[1]])
    expect(badges).to eq([nil, "1", nil, nil, nil, nil, nil, nil])
  end
end
