require "rails_helper"

# SPEC, TV screen > How it is built and drawn: the board is one <svg>, each card in a <g>, drawn with the shared
# card partial's shapes and named in the card colors shown (DESIGN v30, Screens > TV screen, The board).
RSpec.describe "tvs/_board", type: :view do
  let(:people) { Array.new(2) { create_player(game) } }
  let(:game) { Game.create! }

  def deal(ids, **attrs)
    people
    game.update!(status: :playing, board: ids, deck: (0..80).to_a - ids, **attrs)
  end

  def board
    fragment = Nokogiri::HTML5.fragment(render(partial: "tvs/board", locals: {game: game.reload}))
    expect(fragment.element_children.map(&:name)).to eq(["svg"])
    fragment.at_css("svg")
  end

  def cards(svg = board) = svg.css("> g")

  # The rect a border or the outline is drawn with: its edges out from the 200x280 card, inner then outer.
  def reach(rect)
    out = -rect["x"].to_f
    expect([rect["y"].to_f, rect["width"].to_f, rect["height"].to_f]).to eq([-out, 200 + 2 * out, 280 + 2 * out])
    half = rect["stroke-width"].to_f / 2
    [out - half, out + half]
  end

  {12 => "0 0 944 948", 15 => "0 0 1180 948", 18 => "0 0 1416 948"}.each do |count, view_box|
    it "lays #{count} cards out in 3 rows flowing into columns, in the board's order" do
      ids = (0..80).to_a.sample(count, random: Random.new(count))
      deal(ids)
      svg = board
      expect(svg["viewBox"]).to eq(view_box)
      expect(cards(svg).map { |g| g["data-card-id"].to_i }).to eq(ids)
      expect(cards(svg).map { |g| g["transform"] }).to eq(
        ids.each_index.map { |i| "translate(#{18 + 236 * (i / 3)} #{18 + 316 * (i % 3)})" }
      )
    end
  end

  it "draws each of the 81 cards as the shared card does, but for its pattern id" do
    (0..80).each_slice(18) do |ids|
      deal(ids)
      cards.zip(ids).each do |g, id|
        shared = Nokogiri::HTML5.fragment(render(partial: "cards/card", locals: {card: Card.new(id)})).at_css("svg")
        drawn = [shared, g].map { |el| el.inner_html.gsub(/stripes-[\w-]+/, "stripes").squish }
        expect(drawn.last).to eq(drawn.first), "card #{id}"
        expect(g["class"]).to eq("card-c#{Card.new(id).color}")
      end
    end
  end

  it "repeats no id, and each striped shape is filled from its own card's pattern" do
    deal((1..80).step(3).first(18))
    ids = board.css("[id]").map { |el| el["id"] }
    expect(ids.uniq).to eq(ids)
    cards.each do |g|
      expect(g.css("[fill^=url]").map { |el| el["fill"] }.uniq).to eq(["url(##{g.at_css("pattern")["id"]})"])
    end
  end

  it "names every card once, in Classic's words and in Color-blind's" do
    {nil => %w[red green purple], "colorblind" => %w[blue orange magenta]}.each do |colors, words|
      allow(view).to receive(:chosen_card_colors).and_return(colors)
      (0..80).each_slice(18) do |ids|
        deal(ids)
        svg = board
        expect(svg.text.strip).to eq("")
        expect(cards(svg).map { |g| g["role"] }.uniq).to eq(["img"])
        cards(svg).zip(ids).each do |g, id|
          card = Card.new(id)
          shape = %w[oval squiggle diamond][card.shape] + ((card.number > 0) ? "s" : "")
          name = [%w[one two three][card.number], words[card.color], %w[solid striped outline][card.shading], shape].join(" ")
          expect(g["aria-label"]).to eq(name)
        end
      end
    end
  end

  it "reads two green striped squiggles in Classic and two orange ones in Color-blind" do
    deal([40, *0..10])
    expect(cards.first["aria-label"]).to eq("two green striped squiggles")
    allow(view).to receive(:chosen_card_colors).and_return("colorblind")
    expect(cards.first["aria-label"]).to eq("two orange striped squiggles")
  end

  describe "borders" do
    def borders = cards.to_h { |g| [g["data-card-id"].to_i, g.at_css("[data-claim-border]")] }.compact

    it "are on the claim's picks alone: 7 wide past a gap of 4" do
      deal((0..11).to_a)
      expect(borders).to be_empty
      game.try_claim!(people.first).pick!([0, 4])
      expect(borders.transform_values { |rect| rect["data-claim-border"] }).to eq(0 => "pick", 4 => "pick")
      expect(borders.values.map { |rect| reach(rect) }).to all(eq([4, 11]))
    end

    it "go outside the arrival outline of a card just dealt: 6 of outline, 4 of page, 7 of border" do
      deal((0..11).to_a, last_dealt: [4, 5], last_dealt_at: Time.current)
      game.try_claim!(people.first).pick!([0, 4])
      expect(borders.transform_values { |rect| reach(rect) }).to eq(0 => [4, 11], 4 => [10, 17])
      outlines = cards.to_h { |g| [g["data-card-id"].to_i, g.at_css(".tv-arrival")] }.compact
      expect(outlines.transform_values { |rect| reach(rect) }).to eq(4 => [0, 6], 5 => [0, 6])
    end
  end

  it "gives the arrival outline the deal's moment and its length, never the time gone by" do
    dealt = Time.current.floor(3) - 2.seconds
    deal((0..11).to_a, last_dealt: [5], last_dealt_at: dealt)
    outline = board.at_css(".tv-arrival")
    expect(outline["data-fade-from"]).to eq((dealt.to_r * 1000).to_i.to_s)
    expect(outline["data-fade-for"]).to eq("3000")
  end
end
