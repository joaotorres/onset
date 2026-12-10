require "rails_helper"

# SPEC, Accounts, Name and colors (The page); DESIGN v17, Components > Preference swatch grid.
RSpec.describe "Name and colors swatches", type: :system do
  include_context "name and colors page"

  it "marks swatches 1, 2, 3 in tap order, takes one out and moves the later ones up" do
    first_login
    tap_swatch(4)
    tap_swatch(1)
    tap_swatch(6)
    expect(badges).to eq(["2", nil, nil, "1", nil, "3", nil, nil])
    expect(hidden).to eq([presets[3], presets[0], presets[5]])
    expect(names).to eq(["Color 1, preference 2", "Color 2", "Color 3", "Color 4, preference 1", "Color 5", "Color 6, preference 3", "Color 7", "Color 8"])

    # Three marked: an unmarked tap does nothing, and the unmarked ones are announced as unavailable.
    unmarked = all("fieldset input[type=checkbox]:not(:checked)", visible: :all)
    expect(unmarked.map { |box| box["aria-disabled"] }).to all(eq("true"))
    tap_swatch(7)
    expect(hidden).to eq([presets[3], presets[0], presets[5]])
    expect(names[6]).to eq("Color 7")

    # Taking the first out moves the others up and frees the rest.
    tap_swatch(4)
    expect(badges).to eq(["1", nil, nil, nil, nil, "2", nil, nil])
    expect(hidden).to eq([presets[0], presets[5]])
    expect(names).to eq(["Color 1, preference 1", "Color 2", "Color 3", "Color 4", "Color 5", "Color 6, preference 2", "Color 7", "Color 8"])
    expect(all("fieldset input[type=checkbox]", visible: :all).map { |box| box["aria-disabled"] }.compact).to be_empty
    tap_swatch(7)
    expect(hidden).to eq([presets[0], presets[5], presets[6]])
  end
end
