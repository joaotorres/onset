# 119: One shared Set-Cookie parsing helper for request specs

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 116. Behind the scenes: `spec/requests/display_preferences_spec.rb` defines `set_cookie_lines` and `cookie_line(name)`, copies of `set_cookie_lines` and `renewed(name)` in `spec/requests/display_cookie_renewal_spec.rb` (same bodies), against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy". Move the Set-Cookie parsing to one module in `spec/support/` included for request specs, use it from both files, delete both copies, and check no other spec parses `Set-Cookie` the same way. No behaviour change.

## Comments
