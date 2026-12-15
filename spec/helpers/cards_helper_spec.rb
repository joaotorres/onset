require "rails_helper"

# SPEC §10 Component, Text alternative (ticket 229): count, color, shading,
# shape, the color word in both palettes, one shown by CSS.
RSpec.describe CardsHelper, type: :helper do
  def name_under(card, palette)
    fragment = Nokogiri::HTML5.fragment(helper.card_name(card))
    hidden = (palette == :classic) ? ".cc-colorblind" : ".cc-classic"
    fragment.css(hidden).each(&:remove)
    fragment.text
  end

  it "names all 81 cards by count, color, shading and shape, the shape plural from two" do
    classic = %w[red green purple]
    colorblind = %w[blue orange magenta]
    Card.deck.each do |card|
      count = %w[one two three][card.number]
      shading = %w[solid striped outline][card.shading]
      shape = %w[oval squiggle diamond][card.shape]
      shape += "s" if card.number > 0
      expect(name_under(card, :classic)).to eq("#{count} #{classic[card.color]} #{shading} #{shape}"), "card #{card.id}"
      expect(name_under(card, :colorblind)).to eq("#{count} #{colorblind[card.color]} #{shading} #{shape}"), "card #{card.id}"
    end
  end

  it "reads the examples the spec gives" do
    expect(name_under(Card.new(0), :classic)).to eq("one red solid oval")
    expect(name_under(Card.new(0), :colorblind)).to eq("one blue solid oval")
    expect(name_under(Card.new(27 + 9 + 3 + 1), :classic)).to eq("two green striped squiggles")
    expect(name_under(Card.new(54 + 18 + 6 + 2), :classic)).to eq("three purple outline diamonds")
  end

  it "holds both color words in their cc-classic and cc-colorblind spans" do
    fragment = Nokogiri::HTML5.fragment(helper.card_name(Card.new(9)))
    expect(fragment.at_css("span.cc-classic").text).to eq("green")
    expect(fragment.at_css("span.cc-colorblind").text).to eq("orange")
  end

  it "names an example card the same way" do
    card = LobbiesHelper::ExampleCard.new(number: 1, shape: 1, shading: 1, color: 0)
    expect(name_under(card, :classic)).to eq("two red striped squiggles")
  end
end
