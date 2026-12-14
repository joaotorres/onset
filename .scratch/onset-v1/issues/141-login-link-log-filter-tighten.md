# 141: Login link log filter tightened

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 137. tighten the login link log redaction and its specs. `LoginLinkPathFilter::TOKEN_PATH` (`config/initializers/login_link_path_filter.rb`) matches only `/login/link/TOKEN` with single slashes, while routing squeezes repeated slashes, so `//login/link/TOKEN` or `/login/link//TOKEN` still reach the link and print the token in the "Started" line: allow repeated slashes in each gap and add a spec. In `spec/requests/login_link_logging_spec.rb`, the "other paths unchanged" example checks `/games/:code` too, as criterion 3 names it, and the query string example asserts `other=1` is still there after the redacted path. The log capture (`Rails.logger.broadcast_to` a `StringIO` logger, then `stop_broadcasting_to`) is written in both `spec/requests/login_link_logging_spec.rb` (`capture`) and `spec/requests/login_codes_spec.rb` (inline, around line 186): one helper in `spec/support/` that both use.

## Comments

Closed 2026-12-14: merged into 226.
