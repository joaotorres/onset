require "rails_helper"

# DESIGN v26 Shared: Rules added in v26: the dark selected segment is gray-500 (3:1 or more against its track) with a
# white label. The landing's Standard and A bot choice, the settings menu's Theme and Card colors.
RSpec.describe "The selected segment in dark", type: :system do
  include_context "settings menu"
  include_context "resizable window"
  include_context "dark contrast"

  let(:white) { "rgb(255, 255, 255)" }

  # The label around the checked radio of a group.
  def checked_label(name) = find("input[name='#{name}']:checked", visible: :all).find(:xpath, "..", visible: :all)

  def fill_and_text(name)
    label = checked_label(name)
    [style_of(label, "background-color"), style_of(label, "color")]
  end

  def dark_page(width, height)
    resize(width, height)
    visit root_path
    theme_cookie!("dark")
    visit root_path
  end

  [[1280, 800], [375, 667]].each do |width, height|
    it "fills the landing's checked Standard and A bot segments gray-500 with white text at #{width}px" do
      dark_page(width, height)
      expect(fill_and_text("mode")).to eq([color("gray-500"), white])
      expect(fill_and_text("bot_level")).to eq([color("gray-500"), white])
      find("label", text: "Medium").click
      expect(checked_label("bot_level").text.strip).to eq("Medium")
      expect(fill_and_text("bot_level")).to eq([color("gray-500"), white])
    end
  end

  it "fills the settings menu's checked Theme and Card colors segments gray-500 with white text" do
    dark_page(1280, 800)
    open_settings
    expect(fill_and_text("theme")).to eq([color("gray-500"), white])
    expect(fill_and_text("card_colors")).to eq([color("gray-500"), white])
  end

  it "keeps the same segments gray-800 with white text in light" do
    resize(1280, 800)
    visit root_path
    light!
    visit root_path
    expect(fill_and_text("mode")).to eq([color("gray-800"), white])
    expect(fill_and_text("bot_level")).to eq([color("gray-800"), white])
    open_settings
    expect(fill_and_text("theme")).to eq([color("gray-800"), white])
    expect(fill_and_text("card_colors")).to eq([color("gray-800"), white])
  end

  it "keeps a checked First to 5 violet-600 in both themes" do
    dark_page(1280, 800)
    find("label", text: "First to 5").click
    expect(fill_and_text("mode")).to eq([color("violet-600"), white])
    visit root_path
    light!
    visit root_path
    find("label", text: "First to 5").click
    expect(fill_and_text("mode")).to eq([color("violet-600"), white])
  end

  it "leaves no view with has-checked:bg-gray-700" do
    offenders = Dir["app/views/**/*"].select { |f| File.file?(f) && File.read(f).include?("has-checked:bg-gray-700") }
    expect(offenders).to be_empty
  end
end
