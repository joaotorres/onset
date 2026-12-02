# Shared by spec/system/keyboard_focus/: which element has the focus, and
# putting it somewhere (SPEC Shared: 7 > Hooks that must survive any markup change).
RSpec.shared_context "keyboard focus" do
  include_context "resizable window"

  def focused_label = page.evaluate_script("(e => e === document.body ? 'body' : e.getAttribute('aria-label') || e.textContent.trim())(document.activeElement)")

  def focus(selector) = page.execute_script("document.querySelector(arguments[0]).focus()", selector)
end
