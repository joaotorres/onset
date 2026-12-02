# 117: One shared expect_no_page_scroll system spec helper

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 70. Behind the scenes: `spec/system/bots/host_player_screen_spec.rb` defines `expect_no_page_scroll`, a second copy of the helper in `spec/support/system/waiting_invite.rb` (same body), against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, never as a second copy". Move the helper to one module in `spec/support/system/` that both specs use (the page-scroll helpers beside `page_scroll` in `spec/support/system/window.rb` are the natural home), delete both copies, and check no other system spec defines it again. No behaviour change.

## Comments
