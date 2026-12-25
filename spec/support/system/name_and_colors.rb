# Shared by spec/system/name_and_colors/: the page's swatches and a first login by code (SPEC, Accounts,
# Name and colors; DESIGN v17, Components > Preference swatch grid).
RSpec.shared_context "name and colors page" do
  include_context "telemetry"
  include_context "resizable window"

  # Swatch N, by its place in the preset order (1 to 8): the label around its visually hidden checkbox.
  def swatch(number) = find("fieldset input[type=checkbox][aria-label^='Color #{number}']", visible: :all).find(:xpath, "..")

  def tap_swatch(number) = swatch(number).click

  def names = all("fieldset input[type=checkbox]", visible: :all).map { |box| box["aria-label"] }

  def hidden = all("input[type=hidden][name='preferred_colors[]']", visible: :all).map(&:value)

  # Each swatch's visible badge number, nil for an unmarked one. No waiting: a tap marks at once, and
  # `all` would wait 2 s for each unmarked swatch's badge.
  def badges = all("form fieldset label", visible: :all).map { |label| label.all("[data-badge]", visible: :visible, wait: 0).map(&:text).first }

  # Logs in by code from the login page, ending on the page after Log in.
  def log_in_by_code(email = "ada@example.com", return_to: nil)
    visit login_path(return_to: return_to)
    fill_in "Email", with: email
    click_button "Send code"
    expect(page).to have_css("h1", text: "Check your email")
    fill_in "Login code", with: emailed_code
    click_button "Log in"
  end

  def first_login(email = "ada@example.com", return_to: nil)
    log_in_by_code(email, return_to: return_to)
    expect(page).to have_css("h1", text: "Your name and colors")
  end

  before { record_events }
end
