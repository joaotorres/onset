require "rails_helper"

# DESIGN v31, Game options button and Game options sheet: rest, open and pressed colors in both themes.
RSpec.describe "The Game options button's and sheet's looks", type: :system do
  include_context "game options"
  include_context "tap feedback"

  looks = {
    dark: {button: "gray-800", held: "gray-700", surface: "gray-900", standard: "gray-500", standard_held: "gray-600",
           other: "gray-800", other_words: "gray-400", words: "gray-50"},
    light: {button: "gray-100", held: "gray-200", surface: "white", standard: "gray-800", standard_held: "gray-700",
            other: "gray-200", other_words: "gray-600", words: "gray-900"}
  }

  looks.each do |theme, look|
    it "wears the #{theme} theme's fills" do
      in_theme(theme)
      host_joins
      pointer_away
      expect(style("#game_options_button", "background-color")).to eq(color(look[:button]))
      expect_pressed(find("#game_options_button"), TAP_FEEDBACK_LOOKS.fetch(theme).then { |t| {"background-color" => color(t[:gray]), "border-top-color" => color(t[:gray_border])} })

      open_options
      pointer_away
      expect(style("#game_options_button", "background-color")).to eq(color(look[:held]))
      expect(style(sheet, "background-color")).to eq(color(look[:surface]))
      expect(style(option("standard"), "background-color")).to eq(color(look[:standard]))
      expect(style(option("standard"), "color")).to eq(color("white"))
      expect(style(option("quick"), "color")).to eq(color(look[:other_words]))
      expect_pressed(find(option("standard")), color(look[:standard_held]))
      expect_pressed(find(option("quick")), color(look[:other]))
      expect_pressed(find("#game_options_done"), color("blue-700"))
      row = find("label", text: "Hide scores until the end")
      expect_pressed(row, color(look[:other]), target: find(option("hide_scores")))

      find(option("quick")).click
      expect_on("quick")
      expect(style(option("quick"), "color")).to eq(color("white"))
      pointer_away
      expect(style(option("quick"), "background-color")).to eq(color("violet-600"))
      expect(style(option("standard"), "color")).to eq(color(look[:other_words]))
      expect_pressed(find(option("quick")), color("violet-700"))
      row.click
      expect_on("hide_scores")
      pointer_away
      expect(style(option("hide_scores"), "background-color")).to eq(color("blue-600"))
      expect_pressed(row, {"background-color" => color("blue-700"), "border-top-color" => color("blue-700")}, target: find(option("hide_scores")))
      find(option("standard")).hover
      expect(style(option("standard"), "color")).to eq(color(look[:words]))
    end
  end
end
