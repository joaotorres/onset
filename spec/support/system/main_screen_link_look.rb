# Shared by spec/system/main_screen_link_look/: the Back to the main screen link's computed colors and hover look
# (DESIGN v15, Components > Back to the main screen link).
RSpec.shared_context "main screen link look" do
  include_context "theme"
  include_context "resizable window"

  # The link's color and underline thickness as computed.
  def link_look
    page.evaluate_script("(() => { const s = getComputedStyle(document.querySelector('#main_screen_link')); return [s.color, s.textDecorationThickness]; })()")
  end

  # One call sets both features: each setEmulatedMedia replaces the features the last one set.
  def emulate(scheme, hover)
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", media: "", features: [
      {name: "prefers-color-scheme", value: scheme}, {name: "hover", value: hover}, {name: "any-hover", value: hover}
    ])
  end

  def point_at_link = page.driver.browser.action.move_to(find("#main_screen_link").native).perform

  def point_away = page.driver.browser.action.move_to(find("body").native, 1, 1).perform

  # Every hover rule of the link sits inside @media (hover: hover) rules, plus min-width 64rem for the player screen.
  def hover_rule_media(selector_part)
    page.evaluate_script(<<~JS)
      (() => {
        const found = []
        const walk = (rules, media) => {
          for (const rule of rules) {
            if (rule.selectorText && rule.selectorText.includes(#{selector_part.to_json})) found.push(media)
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
