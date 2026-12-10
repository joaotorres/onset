require "rails_helper"

# DESIGN v17, Screens > Name and colors (Fit): Save stays on the first screen at 375x667.
RSpec.describe "Name and colors, fit", type: :system do
  include_context "name and colors page"

  it "keeps Save on the first screen at 375x667, in both themes" do
    resize(375, 667)
    first_login
    %w[dark light].each do |theme|
      page.execute_script("document.documentElement.dataset.theme = #{theme.to_json}")
      expect(rect("form[action='/account'] button[type=submit]")["bottom"]).to be <= 667
    end
    expect(rect("form[action='/account'] button[type=submit]")).to include("height" => be_within(0.5).of(56))
    expect(rect("form fieldset label")).to include("height" => be_within(0.5).of(56))
  end
end
