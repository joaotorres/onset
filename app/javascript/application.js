// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import { Turbo } from "@hotwired/turbo-rails"
import "controllers"
import "stream_versions"
import "catch_up"
import "pending_look"

// A submitting button is marked aria-disabled, its clicks cancelled, rather than disabled: a disabled
// button loses the keyboard focus, so the redraw its action causes could not hand it back (SPEC §7, Hooks).
// After 100 ms that state wears the pending look (pending_look.js; SPEC §8 Tap feedback).
Turbo.config.forms.submitter = "aria-disabled"

// iOS Safari applies :active, and so the pressed look, only with a touchstart listener on the page (SPEC §8 Tap feedback).
document.addEventListener("touchstart", () => {}, {passive: true})
