# Shared by spec/system/tap_feedback/: the pressed look (SPEC §8 Tap feedback,
# DESIGN v25 Components > Pressed look). The pointer goes down on a control and
# stays down; letting go away from it fires no click, so nothing submits,
# toggles or picks.
RSpec.shared_context "tap feedback" do
  include_context "theme"
  include_context "resizable window"

  # Pointer moves take no time: Selenium's default spends 250ms on each.
  def pointer = page.driver.browser.action(duration: 0)

  def pointer_away = pointer.move_to_location(1, 1).perform

  def press(element) = pointer.click_and_hold(element.native).perform

  def let_go = pointer.move_to_location(1, 1).release.perform

  # In one round trip: the named computed properties of `target`, then the
  # element's kept properties, scale, transform and box.
  def look_of(element, target, properties, keeps)
    page.evaluate_script(<<~JS, element, target, properties, keeps)
      (function(element, target, properties, keeps) {
        const s = getComputedStyle(element), t = getComputedStyle(target), r = element.getBoundingClientRect()
        return {
          target: properties.map(p => t.getPropertyValue(p)),
          still: [...keeps.map(p => s.getPropertyValue(p)), s.scale, s.transform, r.left, r.top, r.width, r.height]
        }
      }).apply(null, arguments)
    JS
  end

  # The look once `target` reads `expected`, or the last one after the wait:
  # a control's own transition may take a moment to arrive.
  def settled(element, target, properties, keeps, expected)
    deadline = Time.current + Capybara.default_max_wait_time
    look = look_of(element, target, properties, keeps)
    while look["target"] != expected && Time.current < deadline
      sleep 0.05
      look = look_of(element, target, properties, keeps)
    end
    look
  end

  # Down on `element`: each property of `target` (the element itself unless
  # given) reads its value in `pressed` (a color alone names background-color),
  # and nothing moves, resizes or changes scale, nor do the `keeps` properties;
  # let go, each reads its rest value again.
  def expect_pressed(element, pressed, target: element, keeps: [])
    pressed = {"background-color" => pressed} if pressed.is_a?(String)
    properties = pressed.keys
    page.execute_script("arguments[0].scrollIntoView({block: 'center'})", element)
    pointer_away
    rest = look_of(element, target, properties, keeps)
    expect(rest["still"][keeps.size, 2]).to eq(["none", "none"])
    press(element)
    held = settled(element, target, properties, keeps, pressed.values)
    expect(properties.zip(held["target"]).to_h).to eq(pressed)
    expect(held["still"]).to eq(rest["still"])
    let_go
    expect(settled(element, target, properties, keeps, rest["target"])["target"]).to eq(rest["target"])
  end

  # Down on a disabled control or a plain link: every property stays as under the pointer at rest.
  def expect_unpressed(element, properties: ["background-color", "box-shadow", "border-top-color"])
    pointer.move_to(element.native).perform
    sleep 0.1
    rest = look_of(element, element, properties, [])
    press(element)
    sleep 0.1
    expect(look_of(element, element, properties, [])).to eq(rest)
    let_go
  end

  # A ring `width` px wide, `offset` px out, in Tailwind's ring and offset shadows.
  # The shadow layers Tailwind leaves unset compute as transparent and zero.
  def ring(color, offset_color, width: 3, offset: 3)
    none = "rgba(0, 0, 0, 0) 0px 0px 0px 0px"
    "#{none}, #{none}, #{offset_color} 0px 0px 0px #{offset}px, #{color} 0px 0px 0px #{offset + width}px, #{none}"
  end

  # The page's own request for the room's state, sent once its streams are up, is answered (SPEC §7, A screen that
  # missed a broadcast catches up). A card picked before that makes the answer newer than the page, which redraws the
  # cards between being found and being clicked.
  def wait_for_catch_up
    answered = "performance.getEntriesByType('resource').some(entry => entry.name === location.href && entry.responseEnd > 0)"
    deadline = Time.current + 5
    sleep 0.02 until page.evaluate_script(answered) || Time.current > deadline
    expect(page.evaluate_script(answered)).to be(true)
  end

  def theme!(theme) = (theme == :light) ? light! : theme_cookie!("dark")

  # The gray buttons' pressed fill and border, and the swatch's pressed ring, in the theme's `look`.
  def gray_button = {"background-color" => color(look[:gray]), "border-top-color" => color(look[:gray_border])}

  def swatch_ring = {"box-shadow" => ring(color(look[:swatch_ring]), color(look[:ground]))}

  # Opens root first, so the theme cookie lands on the app's host.
  def in_theme(theme)
    resize(1280, 800)
    visit root_path
    theme!(theme)
  end
end

# The theme's pressed values (DESIGN v25, Pressed look), by family.
TAP_FEEDBACK_LOOKS = {
  dark: {text_only: "gray-800", hover_fill: "gray-700", gray: "gray-600", gray_border: "gray-500", selected: "gray-600",
         settings_bordered: "gray-800", settings_player: "gray-800", outlined_purple: ["purple-400", 15],
         swatch_ring: "gray-500", ground: "gray-950", how_to_play_join: "gray-600"},
  light: {text_only: "gray-200", hover_fill: "gray-300", gray: "gray-300", gray_border: "gray-400", selected: "gray-700",
          settings_bordered: "gray-100", settings_player: "gray-200", outlined_purple: "purple-100",
          swatch_ring: "gray-400", ground: "gray-50", how_to_play_join: "gray-400"}
}.freeze

# The landing, How to play, the join page and the account's form pages.
RSpec.shared_examples "pressed look on the pages around a game" do |theme|
  include_context "tap feedback"

  let(:look) { TAP_FEEDBACK_LOOKS.fetch(theme) }

  it "darkens the landing's controls while held" do
    in_theme(theme)
    visit root_path
    expect_pressed(find_button("Start a game"), color("blue-700"))
    expect_pressed(find("form[action='/join'] button[type=submit]"), gray_button)

    expect_pressed(find("label", text: "Standard"), color(look[:selected]))
    quick = find("label", text: "First to 5")
    expect_pressed(quick, color(look[:text_only]))
    quick.click
    expect_pressed(quick, color("violet-700"))
    expect_pressed(find("label", exact_text: "Easy"), color(look[:text_only]))

    row = find("label", text: "Hide scores until the end")
    box = find("#hide_scores")
    expect_pressed(row, color(look[:text_only]), target: box)
    box.click
    expect_pressed(row, {"background-color" => color("blue-700"), "border-top-color" => color("blue-700")}, target: box)

    settings = find('button[aria-label="Settings"]')
    expect_pressed(settings, color(look[:settings_bordered]))
    expect(settings["aria-expanded"]).to eq("false")
    settings.click
    expect_pressed(find('button[aria-label="Close settings"]'), color(look[:text_only]))
    expect_pressed(find("#settings_menu label", text: (theme == :light) ? "Light" : "Dark"), color(look[:selected]))
    expect_pressed(find("#settings_menu label", text: "Color-blind"), color(look[:text_only]))
  end

  it "darkens How to play's buttons and the join page's Join and swatches while held" do
    in_theme(theme)
    visit how_to_play_path
    expect_pressed(find_link("Join with a room code"), color(look[:how_to_play_join]))
    expect_pressed(find_button("Start a game"), color("blue-700"))

    visit join_game_players_path(Game.create!.code)
    expect_pressed(find_button("Join"), color("blue-700"))
    swatches = all("label.cursor-pointer")
    swatches.first.click
    expect_pressed(swatches.last, swatch_ring)
    expect_unpressed(swatches.first, properties: ["box-shadow"])
  end

  it "darkens Send code, Save, a swatch and Delete account while held" do
    in_theme(theme)
    visit login_path
    expect_pressed(find_button("Send code"), color("blue-700"))
    log_in_as("ada@example.com")

    visit edit_account_path
    expect_pressed(find_button("Save"), color("blue-700"))
    unmarked = all("label.cursor-pointer").find { |label| !label.find("input", visible: :all).checked? }
    expect_pressed(unmarked, swatch_ring)

    visit delete_account_path
    expect_pressed(find_button("Delete account"), color("red-700"))
  end
end

# The player screen, waiting and during play, and the big screen.
RSpec.shared_examples "pressed look on the game screens" do |theme|
  include_context "tap feedback"

  let(:look) { TAP_FEEDBACK_LOOKS.fetch(theme) }

  def outlined_purple
    value = look[:outlined_purple]
    value.is_a?(Array) ? mix(*value) : color(value)
  end

  it "darkens the host's waiting player screen controls while held" do
    in_theme(theme)
    game = host_joins
    bot = game.add_bot!("easy")
    visit game_controller_path(game.code)
    expect(page).to have_css("#remove_bot_#{bot.id}")

    expect_pressed(find("#ready_button"), color("green-800"))
    expect_pressed(find("#invite_link_button"), gray_button)
    expect_pressed(find("#add_bot_easy"), gray_button)
    expect_pressed(find("#bot-level-#{bot.id}"), gray_button)
    expect_pressed(find("#remove_bot_#{bot.id}"), color(look[:hover_fill]))
    expect_pressed(find('button[aria-label="Settings"]'), color(look[:settings_player]))
  end

  it "darkens SET!, No Set, the No Set vote and Submit while held" do
    in_theme(theme)
    game = Game.create!
    join_as("Ada", swatch: 0, code: game.code)
    me = game.players.first
    other = create_player(game, name: "Ben", last_seen_at: Time.current)
    create_player(game, name: "Cy", last_seen_at: Time.current)
    game.start!
    game.update!(board: (0...12).to_a, deck: (12..80).to_a)
    visit game_controller_path(game.code)

    expect_pressed(find("#set_button"), color("blue-700"), keeps: ["box-shadow"])
    expect_pressed(find("#no_set_button"), color("purple-800"))

    game.try_claim!(me)
    visit game_controller_path(game.code)
    wait_for_catch_up
    all("[data-card-id]", minimum: 3).first(3).each(&:click)
    expect_pressed(find("#submit_button[data-state=enabled]"), color("blue-700"), keeps: ["box-shadow"])

    game.release_claim!
    game.call_no_set!(other)
    visit game_controller_path(game.code)
    border = color((theme == :light) ? "purple-600" : "purple-400")
    expect_pressed(find("#refuse_no_set_button"), {"background-color" => outlined_purple, "border-top-color" => border})
    expect_pressed(find("#agree_no_set_button"), color("purple-800"))
  end

  it "darkens the big screen's Start game, add-bot, level and remove controls while held" do
    in_theme(theme)
    game = Game.create!
    2.times { create_player(game, last_seen_at: Time.current) }
    bot = game.add_bot!("easy")
    visit game_path(game.code)
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)

    expect_pressed(find("#start_game_button"), color("green-800"))
    expect_pressed(find("#room_tile button[aria-label='Add Easy bot']"), gray_button)
    expect_pressed(find("#bot-level-#{bot.id}"), color(look[:hover_fill]))
    expect_pressed(find("#remove_bot_#{bot.id}"), color(look[:hover_fill]))
    expect_pressed(find('button[aria-label="Settings"]'), color(look[:settings_bordered]))
  end
end
