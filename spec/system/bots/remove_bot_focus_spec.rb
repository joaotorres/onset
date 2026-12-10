require "rails_helper"

# SPEC.md, AI opponent > Removing a bot (Keyboard focus), the branches of remove_bot_controller.js. The big screen here
# has no host cookie, so the press is refused (403) and leaves the control in place: the spec then removes the bot
# itself, as the broadcast of a removal from another screen would.
RSpec.describe "The remove control's focus move", type: :system do
  include_context "big screen theme"
  include_context "keyboard focus"

  def press(bot)
    find("#remove_bot_#{bot.id}").send_keys(:enter)
    expect(page).to have_css("#remove_bot_#{bot.id}")
    # Every element the focus lands on from here, so a move that a later redraw undoes still shows.
    page.execute_script("window.focusLog = []; document.addEventListener('focusin', (e) => window.focusLog.push(e.target.id))")
  end

  def focus_log = page.evaluate_script("window.focusLog")

  def removed(bot)
    game.remove_bot!(bot.id)
    expect(page).not_to have_css("#remove_bot_#{bot.id}")
  end

  before { resize(1440, 900) }

  let!(:first) { game.add_bot!("easy") }
  let!(:second) { game.add_bot!("medium") }

  it "moves nothing when the bot goes more than 3 seconds after the press" do
    visit_big_screen
    press(first)
    page.execute_script("const now = Date.now; Date.now = () => now() + 4000")

    removed(first)

    expect(page).to have_css("#remove_bot_#{second.id}")
    expect(page.evaluate_script("document.activeElement === document.body")).to be(true)
    expect(focus_log).to eq([])
  end

  it "moves nothing when the bot goes within 3 seconds, to confirm the lapse is what held it back" do
    visit_big_screen
    press(first)

    removed(first)

    expect(page).to have_css("#remove_bot_#{second.id}")
    expect(focused_id).to eq("remove_bot_#{second.id}")
  end

  it "leaves the focus on a control the user moved it to after the press" do
    visit_big_screen
    press(first)
    focus("#add_bot_hard")
    expect(focused_id).to eq("add_bot_hard")

    removed(first)

    expect(page).to have_css("#remove_bot_#{second.id}")
    expect(focused_id).to eq("add_bot_hard")
    expect(focus_log).not_to include("remove_bot_#{second.id}")
  end

  context "with the room full of 7 people and the one bot" do
    before do
      game.remove_bot!(first.id)
      7.times { create_player(game) }
      expect(game.reload).to be_full
    end

    it "leaves the focus on the page when a concurrent join takes the color, Easy staying disabled, with no console error" do
      visit_big_screen
      expect(page).to have_css("#add_bot_easy[disabled]")
      page.driver.browser.logs.get(:browser)
      press(second)
      # A browser ignores focus() on a disabled button, so only a spy on the call shows the controller's guard held.
      page.execute_script("window.focusCalls = []; const focus = HTMLElement.prototype.focus; HTMLElement.prototype.focus = function (...args) { window.focusCalls.push(this.id); return focus.apply(this, args) }")

      Game.transaction do
        game.remove_bot!(second.id)
        create_player(game, name: "Late")
      end
      expect(page).not_to have_css("#remove_bot_#{second.id}")

      expect(page).to have_css("#add_bot_easy[disabled]")
      expect(page.evaluate_script("document.activeElement === document.body")).to be(true)
      expect(focus_log).to eq([])
      expect(page.evaluate_script("window.focusCalls")).to eq([])
      errors = page.driver.browser.logs.get(:browser).select { |entry| entry.level == "SEVERE" && entry.message.exclude?("403") }
      expect(errors).to be_empty
    end
  end
end
