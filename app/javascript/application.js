// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import { Turbo } from "@hotwired/turbo-rails"
import "controllers"
import "stream_versions"

// A submitting button is marked aria-disabled, its clicks cancelled, rather than disabled: a disabled
// button loses the keyboard focus, so the redraw its action causes could not hand it back (SPEC §7, Hooks).
Turbo.config.forms.submitter = "aria-disabled"
