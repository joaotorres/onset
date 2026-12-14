# 140: Login spec helpers in one home

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 133. spec helpers copied between spec files, against CLAUDE.md Testing ("A helper two spec files use lives in `spec/support/` ... never as a second copy"): `log_in_as(email)`, the same in `spec/system/claim_profile_spec.rb` and `spec/system/login_layout_spec.rb`; the cookie expiry parser, `cookie_expiry` in `spec/requests/known_browsers_spec.rb` and `session_cookie_expiry` in `spec/requests/sessions_spec.rb`, which differ only in the cookie name; and `lock_email` in `spec/requests/known_browsers_spec.rb`, whose opening lines `spec/requests/login_links_spec.rb` repeats. Each moves to `spec/support/` (`LoginSteps` or a shared context its callers include) and both callers use it; assertions stay as they are.

## Comments

Closed 2026-12-14: dropped, mostly done already; lock_email is still defined twice, not worth a build.
