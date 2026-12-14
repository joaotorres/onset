# 150: One home for the system specs' layout helpers

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 144. Move the system specs' copied layout helpers into spec/support, as CLAUDE.md's Testing rule asks: `css(selector, property)` is defined identically in spec/system/stats_layout_spec.rb, account_deletion_spec.rb and login_layout_spec.rb, and `inner_height` in stats_layout_spec.rb, login_layout_spec.rb and byline_footer_fit_spec.rb. Check the other system specs for further copies of the same getComputedStyle and window measurement helpers (page_rect and the like) and move those too, into one module included for system specs.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
