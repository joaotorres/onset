require "rails_helper"

# SPEC, TV screen: the code form at /tv and the room at /tv/:code, for browsers the big screen turns away.
RSpec.describe "TV screen", type: :request do
  let(:game) { Game.create! }

  def code_field = doc.at_css("input[name=code]")
  def error_line = doc.at_css("#room_code_error").text.strip
  def marked_colors = doc.css("input[name=card_colors][checked]").map { |input| input["value"] }

  def expect_room_not_found
    expect(response).to have_http_status(:ok)
    expect(error_line).to eq("Room not found")
    expect(code_field["value"].to_s).to eq("")
    expect(code_field["aria-invalid"]).to eq("true")
    expect(code_field["aria-describedby"]).to eq("room_code_error")
  end

  describe "the browser gate" do
    old_browsers = {
      "a Samsung TV (Tizen 5.5, Chrome 69)" => "Mozilla/5.0 (SMART-TV; LINUX; Tizen 5.5) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/3.0 Chrome/69.0.3497.106 TV Safari/537.36",
      "an old desktop Chrome" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/69.0.3497.100 Safari/537.36"
    }
    current = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36"

    old_browsers.merge("a current Chrome" => current).each do |name, agent|
      it "opens /tv, /tv/:code, its state and /clock to #{name}" do
        [tv_path, tv_room_path(game.code), "/clock", tv_state_path(game.code)].each do |path|
          get path, headers: {"User-Agent" => agent}
          expect(response).to have_http_status(:ok), path
        end
        expect(response.body.strip).to start_with("<main").and end_with("</main>")
      end
    end

    old_browsers.each do |name, agent|
      it "still turns #{name} away from every other page" do
        [root_path, game_path(game.code)].each do |path|
          get path, headers: {"User-Agent" => agent}
          expect(response).to have_http_status(:not_acceptable), path
        end
      end
    end

    it "lets a current Chrome into the other pages" do
      [root_path, game_path(game.code)].each do |path|
        get path, headers: {"User-Agent" => current}
        expect(response).to have_http_status(:ok), path
      end
    end
  end

  describe "the code form" do
    it "is a plain GET form with its copy, no error and Classic marked" do
      get tv_path
      expect(doc.css("h1").map(&:text)).to eq(["TV screen"])
      expect(doc.text).to include("Enter the code of a room. Create one on a phone or computer first.")
      form = doc.at_css("form")
      expect([form["method"], form["action"]]).to eq(["get", "/tv"])
      expect(doc.at_css("label[for=#{code_field["id"]}]").text.strip).to eq("Room code")
      expect(code_field["autofocus"]).not_to be_nil
      expect(doc.at_css("form button").text.strip).to eq("Show the room")
      expect(marked_colors).to eq(["classic"])
      expect(error_line).to eq("")
      expect(code_field["aria-invalid"]).to be_nil
    end

    it "names the two card colors and puts the tick on the options, for the marked one to show" do
      get tv_path
      names = doc.css("input[name=card_colors]").to_h { |input| [input["value"], input.parent.text.strip] }
      expect(names).to eq("classic" => "Classic", "colorblind" => "Color-blind")
      expect(doc.at_css("[role=radiogroup]")["aria-labelledby"]).to eq("card_colors_label")
      expect(doc.at_css("#card_colors_label").text).to eq("Card colors")
    end

    it "marks Color-blind when the cookie holds it" do
      cookies[:card_colors] = "colorblind"
      get tv_path
      expect(marked_colors).to eq(["colorblind"])
    end

    it "takes the code in lower case with spaces around it" do
      get tv_path(code: "  #{game.code.downcase} ")
      expect(response).to redirect_to("/tv/#{game.code}")
    end

    ["", "   ", "NOPE99"].each do |code|
      it "comes back with Room not found for #{code.inspect}, the colors kept" do
        get tv_path(code: code, card_colors: "colorblind")
        expect_room_not_found
        expect(code_field["autofocus"]).not_to be_nil
        expect(marked_colors).to eq(["colorblind"])

        get tv_path(code: code, card_colors: "classic")
        expect_room_not_found
        expect(marked_colors).to eq(["classic"])
      end
    end
  end

  describe "the card colors cookie" do
    it "is written for a year by Color-blind, room found or not" do
      [game.code, "NOPE99"].each do |code|
        get tv_path(code: code, card_colors: "colorblind")
        expect_year_long_cookie("card_colors", "colorblind")
      end
    end

    it "is deleted by Classic, room found or not" do
      [game.code, "NOPE99"].each do |code|
        cookies[:card_colors] = "colorblind"
        get tv_path(code: code, card_colors: "classic")
        expect(cookie_line("card_colors")).to start_with("card_colors=;")
        expect(cookie_expiry("card_colors")).to be < Time.current
        expect(cookies[:card_colors]).to be_blank
      end
    end

    it "is left alone with no code, with no choice and with a choice it does not know" do
      get tv_path
      expect(cookie_line("card_colors")).to be_nil
      get tv_path(card_colors: "colorblind")
      expect(cookie_line("card_colors")).to be_nil
      get tv_path(code: game.code)
      expect(cookie_line("card_colors")).to be_nil
      get tv_path(code: game.code, card_colors: "sepia")
      expect(cookie_line("card_colors")).to be_nil
      get tv_path(code: game.code, card_colors: ["colorblind"])
      expect(cookie_line("card_colors")).to be_nil
    end
  end

  describe "a room that is not there" do
    it "goes to the form, which says so once" do
      get "/tv/NOPE"
      expect(response).to redirect_to("/tv")
      follow_redirect!
      expect_room_not_found

      get tv_path
      expect(error_line).to eq("")
    end
  end

  describe "the pages' head" do
    it "loads the TV's stylesheet and the display font, and no app script, style or telemetry" do
      scripts = {tv_path => [], tv_room_path(game.code) => [a_string_matching(%r{\A/assets/tv-\h+\.js\z})]}
      scripts.each do |path, expected|
        get path
        sheets = doc.css("link[rel=stylesheet]").map { |link| link["href"] }
        expect(sheets.size).to eq(2)
        expect(sheets.first).to include("fonts.googleapis.com", "Bricolage+Grotesque")
        expect(sheets.last).to match(%r{\A/assets/tv-\h+\.css\z})
        expect(doc.css("style")).to be_empty
        expect(doc.css("script").map { |script| script["src"] }).to match(expected)
        expect(doc.css("meta[name=viewport]").size).to eq(1)
        expect(doc.css("link[rel=icon], link[rel='apple-touch-icon']").size).to eq(3)
        expect(response.body).not_to match(/importmap|turbo|stimulus|tailwind|data-controller|jtTrack|posthog/i)
      end
    end

    it "has no link and no control on the room" do
      players = Array.new(2) { create_player(game, last_seen_at: Time.current) }
      expect_nothing_to_press = lambda do
        get tv_room_path(game.code)
        expect(doc.css("a, button, input, form, select, [tabindex]")).to be_empty
      end
      expect_nothing_to_press.call
      game.start!
      expect_nothing_to_press.call
      players.each { |player| player.update!(score: 1) }
      game.update!(status: :ended, board: [], deck: [], discard: [])
      expect_nothing_to_press.call
    end
  end

  describe "the scoreboard" do
    let(:game) { Game.create!(hide_scores: hide_scores) }
    let(:hide_scores) { false }
    let!(:alice) { create_player(game, name: "Alice", last_seen_at: Time.current) }
    let!(:bob) { create_player(game, name: "Bob", last_seen_at: Time.current) }
    let!(:bot) { create_player(game, name: "Easy bot", bot_level: :easy) }

    before do
      game.start!
      alice.update!(score: 1)
      bob.update!(score: 4)
    end

    # What one row says on either screen, in the same words.
    def row_facts(row)
      {
        name: row.at_css("[data-score-name]").text.strip,
        score: row.at_css("[data-score-value]")&.text,
        hidden: row.at_css("[aria-label='Score hidden']").present?,
        bot: row.at_css("[aria-label=bot]").present?,
        locked: row.at_css("[data-locked-tag]")&.text&.strip,
        forfeited: row.at_css("[data-forfeited-tag]")&.text&.strip,
        color: row.at_css("[data-score-dot]")["style"][/#\h{6}/]
      }
    end

    def tv_rows
      get tv_room_path(game.code)
      doc.css("[data-score-row]")
    end

    def tv_row(name) = tv_rows.find { |row| row.at_css("[data-score-name]").text.strip == name }

    def expect_same_as_the_big_screen
      tv = tv_rows.map { |row| row_facts(row) }
      expect(tv.size).to eq(3)
      expect(tv).to eq(big_screen.css("#scoreboard [data-score-row]").map { |row| row_facts(row) })
    end

    def end_game = game.update!(status: :ended, board: [], deck: [], discard: [])

    it "lists the players by score, with the room tile" do
      expect_same_as_the_big_screen
      expect(tv_rows.map { |row| row_facts(row)[:score] }).to eq(%w[4 1 0])
      expect(doc.at_css("[data-room-tile-code]").text).to eq(game.code)
      expect(doc.at_css("[data-room-host]").text).to eq("www.example.com")
      expect(doc.at_css("h2").text).to eq("Players")
      expect(doc.text).not_to include("Scores hidden")
    end

    it "marks the bot, the Locked and the Forfeited rows, greyed" do
      alice.update!(locked_until: 10.seconds.from_now)
      bob.update!(forfeited_at: Time.current, locked_until: 10.seconds.from_now)
      expect_same_as_the_big_screen
      expect(row_facts(tv_row("Alice"))).to include(locked: "Locked", forfeited: nil)
      expect(row_facts(tv_row("Bob"))).to include(locked: nil, forfeited: "Forfeited")
      expect(row_facts(tv_row("Easy bot"))).to include(bot: true)
      expect(tv_rows.map { |row| row["class"].split.include?("tv-row-greyed") }).to eq([true, true, false])
    end

    it "gives the claiming row its own look, and no Locked tag" do
      alice.update!(locked_until: 1.second.ago)
      game.try_claim!(alice)
      alice.update!(locked_until: 10.seconds.from_now)
      expect_same_as_the_big_screen
      expect(tv_row("Alice")["class"].split).to include("tv-row-claiming")
      expect(tv_rows.count { |row| row["class"].include?("tv-row-claiming") }).to eq(1)
    end

    context "with Hide scores" do
      let(:hide_scores) { true }

      it "hides them while playing, in join order, and shows them once ended" do
        expect_same_as_the_big_screen
        expect(tv_rows.map { |row| row_facts(row).values_at(:name, :score, :hidden) })
          .to eq([["Alice", nil, true], ["Bob", nil, true], ["Easy bot", nil, true]])
        expect(doc.at_css("[data-scores-note]").text.strip).to eq("Scores hidden")
        expect(doc.at_css(".tv-players").text).not_to match(/\d/)

        end_game
        expect_same_as_the_big_screen
        expect(tv_rows.map { |row| row_facts(row)[:score] }).to eq(%w[4 1 0])
        expect(doc.at_css("[data-scores-note]")).to be_nil
      end
    end

    it "keeps the room tile once ended and has none while waiting" do
      end_game
      get tv_room_path(game.code)
      expect(doc.at_css("[data-room-tile-code]").text).to eq(game.code)

      get tv_room_path(Game.create!.code)
      expect(doc.at_css("[data-room-tile-code]")).to be_nil
      expect(doc.at_css(".tv-players").text.squish).to eq("Players No one yet")
    end

    it "is the same body twice while nothing changes" do
      bodies = Array.new(2) do
        get tv_room_path(game.code)
        response.body
      end
      expect(bodies.uniq.size).to eq(1)
    end
  end
end
