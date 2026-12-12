require "rails_helper"

# DESIGN v25, Components > Pending look, Reduced motion: a still three-dot
# glyph of the spinner's size and color in its place.
RSpec.describe "The pending look under reduced motion", type: :system do
  include_context "pending look"

  before { resize(1280, 800) }
  after { allow_motion! }

  it "shows a still three-dot glyph of the spinner's size and color" do
    visit root_path
    reduce_motion!
    look = probe("form[action='/games'] button[type=submit]")
    pending = look["at150"]
    expect_pending(pending, look["rest"])
    expect(pending["animation"]).to eq("none")
    expect(pending["spinnerSize"]).to eq([pending["fontSize"], pending["fontSize"]])
    expect(pending["image"].scan("radial-gradient").size).to eq(3)
    expect(pending["mask"]).to eq("none")
  end
end
