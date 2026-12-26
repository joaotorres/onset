# Shared by spec/system/main_screen_link_look/: the Back to the main screen link's computed colors and hover look
# (DESIGN v15, Components > Back to the main screen link).
RSpec.shared_context "main screen link look" do
  include_context "theme"
  include_context "resizable window"

  # The game over screens' link; the big screen's own is #leave_room_link.
  let(:link_selector) { "#main_screen_link" }

  # The link's color and underline thickness as computed.
  def link_look
    page.evaluate_script("(() => { const s = getComputedStyle(document.querySelector('#{link_selector}')); return [s.color, s.textDecorationThickness]; })()")
  end

  def point_at_link = page.driver.browser.action.move_to(find(link_selector).native).perform

  def point_away = page.driver.browser.action.move_to(find("body").native, 1, 1).perform

  # The @media conditions around the hover rules of one class the link carries (hover:text-blue-300): a rule whose
  # selector starts with exactly that class and has :hover, so another element's rule or a longer class
  # (lg:hover:...) never counts. Every hover rule of the link sits inside @media (hover: hover) rules, plus
  # min-width 64rem for the player screen.
  def hover_rule_media(css_class)
    expect(page.evaluate_script("[...document.querySelector('#{link_selector}').classList]")).to include(css_class)
    own = "." + css_class.gsub(/[^A-Za-z0-9_-]/) { |c| "\\#{c}" }
    page.evaluate_script(<<~JS)
      (() => {
        const found = []
        const own = #{own.to_json}
        const ownRule = text => text.startsWith(own) && !/^[\\w\\\\-]/.test(text.slice(own.length)) && text.includes(":hover")
        const walk = (rules, media) => {
          for (const rule of rules) {
            if (rule.selectorText && ownRule(rule.selectorText)) found.push(media)
            if (rule.cssRules) walk(rule.cssRules, rule.media ? media.concat(rule.media.mediaText) : media)
          }
        }
        for (const sheet of document.styleSheets) {
          let rules
          try { rules = sheet.cssRules } catch { continue }
          walk(rules, [])
        }
        return found
      })()
    JS
  end
end
