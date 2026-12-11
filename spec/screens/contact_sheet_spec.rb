require "spec_helper"
require "nokogiri"
require_relative "../../script/screens/contact_sheet"

# Ticket 204: the contact sheet bin/screens writes, a row per state and a column per viewport.
RSpec.describe Screens::ContactSheet do
  let(:viewports) { [Screens::Viewport.new("Phone portrait", 375, 667, true), Screens::Viewport.new("Desktop", 1280, 720, false)] }
  let(:rows) { [Screens::Row.new("landing", "Content page", "landing"), Screens::Row.new("big-ended", "Big screen", "ended")] }
  let(:shots) { rows.flat_map { |row| viewports.map { |viewport| Screens::Shot.new(row, viewport) } } }
  let(:doc) { Nokogiri::HTML(described_class.html(shots)) }

  def text(node) = node.text.split.join(" ")

  it "heads a column per viewport, in order, with its name and size" do
    expect(doc.css("thead th").map { |th| text(th) }.drop(1)).to eq(["Phone portrait 375x667", "Desktop 1280x720"])
  end

  it "lays a row per state, in order, labelled with the screen and state" do
    expect(doc.css("tbody tr th").map { |th| text(th) }).to eq(["Content page: landing", "Big screen: ended"])
  end

  it "fills each cell with the shot, its label and a relative link to its PNG" do
    cells = doc.css("tbody tr").map { |tr| tr.css("td") }
    expect(cells.map(&:size)).to eq([2, 2])
    cell = cells[1][0]
    expect(cell.at_css("a")["href"]).to eq("big-ended-375x667.png")
    expect(cell.at_css("a img")["src"]).to eq("big-ended-375x667.png")
    expect(cell.at_css("a img")["alt"]).to eq("Big screen, ended, 375x667")
    expect(text(cell)).to eq("Big screen, ended, 375x667")
  end

  it "is self-contained: inline CSS, no script, no outside asset" do
    html = described_class.html(shots)
    expect(doc.at_css("head style")).not_to be_nil
    expect(doc.css("script, link[rel=stylesheet]")).to be_empty
    expect(html).not_to include("http")
  end

  it "escapes labels" do
    row = Screens::Row.new("x", "A & B", "<state>")
    html = described_class.html([Screens::Shot.new(row, viewports.first)])
    expect(html).to include("A &amp; B: &lt;state&gt;")
  end
end
