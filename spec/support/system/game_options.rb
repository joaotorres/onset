# Shared by spec/system/game_options/: the host's Game options sheet (SPEC Options while waiting; DESIGN v31).
RSpec.shared_context "game options" do
  include_context "settings menu"
  include_context "keyboard focus"

  let(:sheet) { "#game_options_sheet" }

  def open_options
    find("#game_options_button").click
    expect(page).to have_css("#{sheet}[open]")
  end

  # The option's control: standard, quick, win_by_two, hide_scores or deck_levels.
  def option(name) = "#game_options_#{name}"

  def expect_on(name) = expect(page).to(have_css("#{option(name)}:is([aria-pressed=true], [aria-checked=true])"))

  def expect_off(name) = expect(page).to(have_css("#{option(name)}:is([aria-pressed=false], [aria-checked=false])"))

  # Marks the status area, so a later check proves a broadcast replaced it.
  def mark_status = page.execute_script("document.getElementById('controller_status').dataset.beforeRedraw = 'yes'")

  def expect_redrawn = expect(page).to(have_no_css("#controller_status[data-before-redraw]"))
end
