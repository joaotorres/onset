require "rails_helper"

# SPEC §10, Palette and Text alternative, on the TV screen: the colors its own stylesheet gives the cards, and what a
# screen reader reads of them.
RSpec.describe "TV screen board look", type: :system do
  include_context "tv screen"

  let(:game) { Game.create! }

  before do
    2.times { create_player(game, last_seen_at: Time.current) }
    game.start!
  end

  def show_board(ids)
    game.update!(board: ids, deck: (0..80).to_a - ids)
    visit tv_room_path(game.code)
    expect(page).to have_css(".tv-board > g", count: ids.size)
  end

  describe "the card colors" do
    # Per color: the shapes' strokes, solid fills and hatch lines, then the marks shown.
    def paint
      page.evaluate_script(<<~JS)
        [0, 1, 2].map(n => {
          const cards = [...document.querySelectorAll(`.tv-board > .card-c${n}`)]
          const colors = cards.flatMap(g => [...g.querySelectorAll(".card-shape, .card-ink")].flatMap(e => {
            const style = getComputedStyle(e)
            return e.matches(".card-shape.card-ink") ? [style.stroke, style.fill] : [e.matches(".card-shape") ? style.stroke : style.fill]
          }))
          const marks = cards.flatMap(g => [...g.querySelectorAll(".color-mark")]).filter(m => getComputedStyle(m).display !== "none")
          return {colors: [...new Set(colors)], cards: cards.length, marks: marks.length}
        })
      JS
    end

    def rgb_of(hex) = "rgb(#{hex.scan(/\h\h/).map(&:hex).join(", ")})"

    def expect_paint(palette, marks:)
      # Solid, striped and outline cards of each color.
      show_board([0, 1, 2, 9, 10, 11, 18, 19, 20, 27, 28, 29])
      paint.zip(palette).each do |color, hex|
        expect(color["cards"]).to be > 0
        expect(color["colors"]).to eq([rgb_of(hex)])
        expect(color["marks"]).to eq(marks * color["cards"])
      end
      expect(css(".tv-board > g > rect", "fill")).to eq("rgb(250, 250, 250)")
    end

    it "are Classic with no mark, and Color-blind with the mark once its cookie is there" do
      expect_paint(%w[C1121F 198A1E 5E2CA5], marks: 0)
      page.driver.browser.manage.add_cookie(name: "card_colors", value: "colorblind")
      expect_paint(%w[4F7BF7 D96800 DC267F], marks: 2)
    end
  end

  it "is read by a screen reader as its cards' names, each once" do
    show_board((27..44).to_a)
    nodes = page.driver.browser.execute_cdp("Accessibility.getFullAXTree")["nodes"].reject { |node| node["ignored"] }
    images = nodes.select { |node| node.dig("role", "value") == "image" }.map { |node| node.dig("name", "value") }
    names = page.evaluate_script("[...document.querySelectorAll('.tv-board > g')].map(g => g.getAttribute('aria-label'))")
    expect(images).to eq(names)
    expect(names.first(3)).to eq(["two red solid ovals", "two red striped ovals", "two red outline ovals"])
  end
end
