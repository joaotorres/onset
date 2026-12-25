require "rails_helper"

# SPEC, Deck levels: the level replaces "N cards left in the deck" on the big screen and the
# player screen, and no number of cards left reaches the page while the option is on.
RSpec.describe "Deck levels", type: :request do
  let(:game) { Game.create!(deck_levels: true) }
  let!(:alice) { sign_in_player }
  let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }

  level_cases = {69 => "beginning", 47 => "beginning", 46 => "middle", 24 => "middle", 23 => "end", 0 => "end"}
  lit = {"beginning" => 1, "middle" => 2, "end" => 3}

  def deck_line(node) = node.at_css("[data-deck-line]")

  def lit_steps(line) = line.css("[data-deck-marker] [data-step=lit]").size

  def set_deck(size)
    game.update!(deck: (12...(12 + size)).to_a)
  end

  describe "POST /games" do
    it "creates a Deck levels room with deck_levels=1" do
      post games_path, params: {deck_levels: "1"}
      expect(Game.last.deck_levels).to be true
    end

    it "creates a room with the option off for any other value or none" do
      post games_path
      expect(Game.last.deck_levels).to be false
      post games_path, params: {deck_levels: "0"}
      expect(Game.last.deck_levels).to be false
      post games_path, params: {deck_levels: "yes"}
      expect(Game.last.deck_levels).to be false
    end

    it "holds across mode and hide_scores in any mix" do
      post games_path, params: {deck_levels: "1", mode: "quick", hide_scores: "1"}
      expect(Game.last).to have_attributes(deck_levels: true, mode: "quick", hide_scores: true)
      post games_path, params: {deck_levels: "1"}
      expect(Game.last).to have_attributes(deck_levels: true, mode: "standard", hide_scores: false)
    end
  end

  level_cases.each do |size, level|
    context "playing with #{size} cards left" do
      before do
        game.start!
        set_deck(size)
      end

      it "shows Deck: #{level} with #{lit[level]} lit step(s) on the player screen" do
        line = deck_line(status)
        expect(line.text.gsub(/\s+/, " ").strip).to eq("Deck: #{level}")
        expect(lit_steps(line)).to eq(lit[level])
        expect(line.css("[data-deck-marker] [data-step]").size).to eq(3)
      end

      it "shows Deck: #{level} on the big screen" do
        line = deck_line(big_screen.at_css("#board"))
        expect(line.text.gsub(/\s+/, " ").strip).to eq("Deck: #{level}")
        expect(lit_steps(line)).to eq(lit[level])
      end

      it "has no number of cards left in either page, nor in a broadcast render" do
        get game_controller_path(game.code)
        controller_html = response.body
        get game_path(game.code)
        big_html = response.body
        broadcast = [
          ApplicationController.render(partial: "games/board", locals: {game: game}),
          ApplicationController.render(partial: "players/controller_status", locals: {player: alice, game: game})
        ]
        ([controller_html, big_html] + broadcast).each do |html|
          expect(html).not_to match(/cards? left/i)
          expect(html).not_to match(/\b#{size}\b\s*(cards|in the deck)/)
          expect(html).not_to include("deck-count", "data-deck-size", "deck_size")
        end
        [Nokogiri::HTML(big_html).at_css("[data-deck-line]"), deck_line(Nokogiri::HTML(controller_html))].each do |line|
          expect(line.text).not_to match(/\d/)
          expect(line.xpath(".//@*[not(name()='class')]").map(&:value).join).not_to match(/\d/)
        end
      end
    end
  end

  it "changes level with the broadcast that deals the cards crossing a cut-off" do
    game.start!
    set_deck(Game::DECK_BEGINNING_MIN)
    expect(deck_line(status).text).to include("beginning")
    set_deck(Game::DECK_BEGINNING_MIN - 1)
    expect(deck_line(status).text).to include("middle")
    html = ApplicationController.render(partial: "games/board", locals: {game: game})
    expect(Nokogiri::HTML(html).at_css("[data-deck-line]").text).to include("middle")
  end

  it "marks the marker aria-hidden, with no title, label or text" do
    game.start!
    [deck_line(status), deck_line(big_screen.at_css("#board"))].each do |line|
      marker = line.at_css("[data-deck-marker]")
      expect(marker["aria-hidden"]).to eq("true")
      expect(marker["title"]).to be_nil
      expect(marker["aria-label"]).to be_nil
      expect(marker.text.strip).to be_empty
      expect(marker.xpath(".//@title | .//@aria-label")).to be_empty
    end
  end

  it "uses one shared marker partial on both screens, the TV's own aside" do
    expect(File).to exist(Rails.root.join("app/views/games/_deck_marker.html.erb"))
    # The partial is drawn in Tailwind, which the TV screen does not load (SPEC, TV screen, How it is built and drawn).
    views = Dir[Rails.root.join("app/views/**/*.erb")].reject { |f| f.end_with?("_deck_marker.html.erb", "tvs/_deck_line.html.erb") }
    expect(views.count { |f| File.read(f).include?("data-deck-marker") }).to eq(0)
  end

  describe "waiting lines" do
    def waiting_texts
      [status.text, big_screen.at_css("[data-hero-text]").text]
    end

    it "says how the deck shows, in a Deck levels room" do
      waiting_texts.each { |t| expect(t).to include("The deck shows as beginning, middle or end") }
    end

    it "puts the Hide scores line first when both are on" do
      game.update!(hide_scores: true)
      waiting_texts.each do |t|
        expect(t.index("Scores are hidden until the game ends")).to be < t.index("The deck shows as beginning, middle or end")
      end
      expect(big_screen.at_css("[data-hero-text]")["data-option-lines"]).to eq("2")
    end

    it "says neither with no option, and only the Hide scores line with that alone" do
      game.update!(deck_levels: false)
      waiting_texts.each { |t| expect(t).not_to match(/The deck shows|Scores are hidden/) }
      expect(big_screen.at_css("[data-hero-text]")["data-option-lines"]).to be_nil
      game.update!(hide_scores: true)
      waiting_texts.each do |t|
        expect(t).to include("Scores are hidden until the game ends")
        expect(t).not_to include("The deck shows")
      end
      expect(big_screen.at_css("[data-hero-text]")["data-option-lines"]).to eq("1")
    end

    it "has no scale mark with a level lit" do
      marker = big_screen.at_css("[data-hero-text] [data-deck-marker]")
      expect(marker["aria-hidden"]).to eq("true")
      expect(marker.css("[data-step=lit]")).to be_empty
    end

    it "keeps Deck levels waiting lines off the waiting screens' deck line" do
      expect(big_screen.at_css("#board [data-deck-line]")).to be_nil
    end
  end

  describe "a room with the option off" do
    let(:game) { Game.create! }

    it "shows the count on both screens exactly as before" do
      game.start!
      expect(status.text.gsub(/\s+/, " ")).to include("#{game.deck.size} cards left in the deck")
      expect(big_screen.at_css("#board").text.gsub(/\s+/, " ")).to include("#{game.deck.size} cards left in the deck")
      expect(doc.at_css("[data-deck-line]")).to be_nil
    end
  end

  describe "Play again" do
    it "keeps the option" do
      game.start!
      game.update!(status: :ended)
      game.restart!
      expect(game.reload.deck_levels).to be true
    end
  end
end
