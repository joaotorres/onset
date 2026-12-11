require "rails_helper"
require "base64"
require_relative "contact_sheet"

# The screens run bin/screens starts (ticket 204). Outside spec/, so bin/test-all never runs it. One
# example per row of Screens::ROWS: it builds the row's state once, with the system specs' helpers,
# then photographs it at every viewport, writing tmp/screens/<row>-<size>.png. tmp/screens/index.html,
# the contact sheet, is written after the last row, failed shots and all.
OUTPUT = Rails.root.join("tmp/screens")

# Each row's scene, run inside the example: `setup` builds the state and returns the path to photograph,
# `ready` waits for the page to show it, `open` (optional) opens the settings menu.
module ScreenScenes
  NAMES = %w[Alice Bob Carol Dan].freeze

  # Phones get a coarse pointer and Web Share, as on a real phone, so the invite reads Share link.
  SHARE_ON_TOUCH_JS = <<~JS.freeze
    if (!navigator.share && matchMedia("(pointer: coarse)").matches) navigator.share = () => Promise.resolve();
  JS

  # A room of 4 on the host's player screen (Alice), playing, the block given run on the started game.
  def self.playing(&state)
    proc do
      self.game = host_joins("Alice")
      NAMES.drop(1).each { |name| create_player(game, name: name, last_seen_at: Time.current) }
      game.start!
      instance_exec(&state) if state
      game_controller_path(game.code)
    end
  end

  # A room of 4 on the big screen, playing, the block given run on the started game.
  def self.big_playing(&state)
    proc do
      self.game = host_big_screen
      NAMES.each { |name| create_player(game, name: name, last_seen_at: Time.current) }
      game.start!
      instance_exec(&state) if state
      game_path(game.code)
    end
  end

  def self.page_titled(text) = proc { expect(page).to have_css("h1", text: text) }

  PLAYING = proc { expect(page).to have_css("[data-card-id]", count: 12) }
  BIG_PLAYING = proc { expect(page).to have_css("[data-board-card]", count: 12) }
  ROSTER = proc { expect(page).to have_css("[data-roster] li", count: 4) }
  # visible: :all, since a phone-sized big screen may squeeze the code out of sight: that is for the sheet to show.
  BIG_WAITING = proc { expect(page).to have_css("[data-room-code]", visible: :all) }

  ALL = {
    "landing" => {setup: proc { root_path }, ready: proc { expect(page).to have_button("Start a game") }},
    "join" => {
      setup: proc {
        visit root_path
        click_button "Start a game"
        expect(page).to have_field("player[name]")
        current_path
      },
      ready: proc { expect(page).to have_field("player[name]") }
    },
    "how-to-play" => {setup: proc { how_to_play_path }, ready: proc { expect(page).to have_css("h1") }},
    "stats" => {
      setup: proc {
        log_in_as("ada@example.com")
        user = User.find_by!(email_address: "ada@example.com")
        [[true, 5, 2400], [false, 3, 3100], [true, 7, 1900], [false, 2, nil]].each_with_index do |(won, sets, fastest), i|
          GameResult.create!(user: user, mode: "standard", player_count: 4, finished_at: (i + 1).days.ago, won: won, sets_found: sets, fastest_claim_ms: fastest)
        end
        stats_path
      },
      ready: proc {
        expect(page).to have_css("h1", text: "Your stats")
        expect(page).to have_css("dl > div")
      }
    },
    "login-email" => {setup: proc { login_path }, ready: page_titled("Log in to Onset")},
    "login-code" => {
      setup: proc {
        request_login_code
        login_code_path
      },
      ready: page_titled("Check your email")
    },
    "login-link" => {
      setup: proc {
        request_login_code
        emailed_link_path
      },
      ready: proc {
        expect(page).to have_css("h1", text: "Log in to Onset")
        expect(page).to have_button("Log in")
      }
    },
    "name-and-colors" => {
      setup: proc {
        request_login_code
        fill_in "Login code", with: emailed_code
        click_button "Log in"
        expect(page).to have_css("h1", text: "Your name and colors")
        edit_account_path
      },
      ready: page_titled("Your name and colors")
    },
    "delete-account" => {
      setup: proc {
        log_in_as("ada@example.com")
        delete_account_path
      },
      ready: page_titled("Delete your account?")
    },
    "player-waiting" => {
      setup: proc {
        self.game = host_joins("Alice")
        NAMES.drop(1).each { |name| create_player(game, name: name, last_seen_at: Time.current) }
        game_controller_path(game.code)
      },
      ready: ROSTER
    },
    "player-waiting-bots-host" => {
      setup: proc {
        self.game = host_joins("Alice")
        create_player(game, name: "Bob", last_seen_at: Time.current)
        game.add_bot!("easy")
        game.add_bot!("hard")
        game_controller_path(game.code)
      },
      ready: proc {
        instance_exec(&ROSTER)
        expect(page).to have_css("[data-roster] li", text: "bot", count: 2)
        expect(page).to have_css("[role=group][aria-label='Add a bot']")
      }
    },
    "player-waiting-bots-other" => {
      setup: proc {
        self.game = host_joins("Alice")
        game.add_bot!("easy")
        game.add_bot!("hard")
        fresh_browser!
        join_as("Bob", code: game.code)
        game_controller_path(game.code)
      },
      ready: proc {
        instance_exec(&ROSTER)
        expect(page).to have_css("[data-roster] li", text: "bot", count: 2)
        expect(page).to have_no_css("[aria-label='Add a bot']")
      }
    },
    "player-idle" => {setup: playing, ready: PLAYING},
    "player-claiming-mine" => {
      setup: playing { pick_one(game.try_claim!(me)) },
      ready: proc {
        instance_exec(&PLAYING)
        expect(page).to have_button("Submit", disabled: :all)
        expect(page).to have_css("[data-card-id][aria-pressed=true]", count: 1)
      }
    },
    "player-claiming-other" => {
      setup: playing { game.try_claim!(other) },
      ready: proc {
        instance_exec(&PLAYING)
        expect(page).to have_text("is calling SET!")
      }
    },
    "player-no-set" => {
      setup: playing { game.call_no_set!(other) },
      ready: proc {
        instance_exec(&PLAYING)
        expect(page).to have_text("No Set called by Bob")
        expect(page).to have_css("[role=status].border-purple-500 svg")
      }
    },
    "player-game-over" => {
      setup: playing { end_game! },
      ready: proc { expect(page).to have_css("[data-standings] li", count: 4) }
    },
    "big-waiting" => {
      setup: proc {
        self.game = host_big_screen
        NAMES.each { |name| create_player(game, name: name, last_seen_at: Time.current) }
        game_path(game.code)
      },
      ready: BIG_WAITING
    },
    "big-waiting-bots" => {
      setup: proc {
        self.game = host_big_screen
        NAMES.first(2).each { |name| create_player(game, name: name, last_seen_at: Time.current) }
        game.add_bot!("easy")
        game.add_bot!("hard")
        game_path(game.code)
      },
      ready: proc {
        instance_exec(&BIG_WAITING)
        expect(game.players.count).to eq(4)
        expect(game.players.count(&:bot?)).to eq(2)
      }
    },
    "big-idle" => {setup: big_playing, ready: BIG_PLAYING},
    "big-claiming" => {
      setup: big_playing { pick_one(game.try_claim!(me)) },
      ready: proc {
        instance_exec(&BIG_PLAYING)
        expect(page).to have_css("[data-board-card][data-claim-border]", count: 1)
      }
    },
    "big-no-set" => {
      setup: big_playing { game.call_no_set!(other) },
      ready: proc {
        instance_exec(&BIG_PLAYING)
        expect(page).to have_text("Bob called No Set")
        expect(page).to have_css(".ring-purple-500 svg")
      }
    },
    "big-ended" => {
      setup: big_playing { end_game! },
      ready: proc { expect(page).to have_css("[data-podium-name]", minimum: 1) }
    },
    "settings-landing" => {
      setup: proc { root_path },
      ready: proc { expect(page).to have_button("Start a game") },
      open: true
    },
    "settings-player" => {setup: playing, ready: PLAYING, open: true},
    "settings-big" => {setup: big_playing, ready: BIG_PLAYING, open: true}
  }.freeze
end

RSpec.describe "Screens", type: :system do
  include_context "settings menu"
  include_context "resizable window"

  attr_accessor :game

  before(:all) { Screens.clear(OUTPUT) }

  after(:all) { File.write(OUTPUT.join("index.html"), Screens::ContactSheet.html(Screens.shots)) }

  before do
    page.driver.browser.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: ScreenScenes::SHARE_ON_TOUCH_JS)
    fresh_browser!
  end

  after { page.driver.browser.execute_cdp("Emulation.setTouchEmulationEnabled", enabled: false) }

  def me = game.players.find_by!(name: "Alice")

  def other = game.players.find_by!(name: "Bob")

  # A new browser session on the dark theme, by its cookie.
  def fresh_browser!
    Capybara.reset_session!
    visit "/up"
    theme_cookie!("dark")
  end

  def request_login_code
    visit login_path
    fill_in "Email", with: "ada@example.com"
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
  end

  def pick_one(claim) = claim.update!(card_ids: [game.board.first])

  def end_game!
    game.players.order(:id).zip([6, 4, 3, 1]).each { |player, score| player.update!(score: score) }
    game.update!(status: :ended, board: [], deck: [], discard: [])
  end

  # Keeps the state as it was built across the row's shots: people seen just now, a claim or a
  # No Set call that has just started, so no countdown runs out between viewports.
  def keep_fresh
    return unless game

    game.players.where(bot_level: nil).update_all(last_seen_at: Time.current)
    game.update_columns(claim_started_at: Time.current) if game.claim_started_at
    game.update_columns(no_set_started_at: Time.current) if game.no_set_started_at
  end

  def emulate(viewport)
    browser = page.driver.browser
    browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: viewport.width, height: viewport.height, deviceScaleFactor: 1, mobile: viewport.touch)
    browser.execute_cdp("Emulation.setTouchEmulationEnabled", enabled: viewport.touch, maxTouchPoints: 5)
  end

  # The whole page, beyond the viewport when it is taller.
  def capture(shot)
    viewport = shot.viewport
    height = [page.evaluate_script("document.documentElement.scrollHeight"), viewport.height].max
    data = page.driver.browser.execute_cdp("Page.captureScreenshot", format: "png", captureBeyondViewport: true,
      clip: {x: 0, y: 0, width: viewport.width, height: height, scale: 1})["data"]
    path = OUTPUT.join(shot.file)
    File.binwrite(path, Base64.decode64(data))
    width, png_height = Screens.png_size(path)
    expect(width).to eq(viewport.width)
    expect(png_height).to be >= viewport.height
  end

  def photograph(shot, scene, path)
    emulate(shot.viewport)
    keep_fresh
    visit path
    expect(page).to have_current_path(path)
    instance_exec(&scene[:ready])
    expect(page.evaluate_script("matchMedia('(pointer: coarse)').matches")).to be(shot.viewport.touch)
    open_settings if scene[:open]
    expect(html_data("theme")).to eq("dark")
    capture(shot)
  end

  Screens::ROWS.each do |row|
    it "#{row.screen}: #{row.state}" do
      scene = ScreenScenes::ALL.fetch(row.key)
      path = instance_exec(&scene[:setup])
      failures = Screens.shots.select { |shot| shot.row == row }.filter_map do |shot|
        photograph(shot, scene, path)
        nil
      rescue StandardError, RSpec::Expectations::ExpectationNotMetError => e
        "#{shot.label} (#{shot.file}): #{e.message.lines.first&.strip}"
      end
      raise "Shots failed:\n#{failures.join("\n")}" if failures.any?
    end
  end
end
