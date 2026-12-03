# 121: One shared page_version helper for system specs

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Live sync
Model:
Effort:
Changelog: Behind the scenes: the two stale-broadcast system specs share one page_version helper.

## Request

Deferred from 104. Behind the scenes: the system specs' `page_version(id)` helper (`find("##{id}")["data-version"].to_i`) is defined in both `spec/system/stale_broadcasts_spec.rb` and `spec/system/pick_ring/stale_picks_spec.rb`; move it to one home under `spec/support/system/` that both include, and check every other system spec for a copy of the same helper.

## Spec references

No spec change: a test-support refactor. SPEC §7, "Screens ignore broadcasts older than what they show" is the behaviour both specs already cover and stays as it is.

## Scope

- Add `spec/support/system/page_version.rb`: a module `SystemPageVersion` with `def page_version(id) = find("##{id}")["data-version"].to_i`, and `RSpec.configure { |config| config.include SystemPageVersion, type: :system }`, the same shape as `spec/support/system/sessions.rb` (`SystemSessions`). A leading comment says what it reads.
- Delete the local `def page_version` from `spec/system/stale_broadcasts_spec.rb` and `spec/system/pick_ring/stale_picks_spec.rb`. Both are `type: :system`, so they get the helper with no `include` line.
- Searched every spec for another copy of the same helper (`grep page_version`, `data-version` in `spec/system`): only those two. Not copies, left alone: `version_of` in `spec/requests/stream_versions_spec.rb` (parses `response.body` with Nokogiri, a request spec), `version_of` in `spec/jobs/unlock_broadcast_job_spec.rb` and the `version` lambda in `spec/jobs/unblock_no_set_job_spec.rb` (parse broadcast HTML), `version(stream)` in `spec/support/stream_helpers.rb`.
- Touches only those two spec files and the new support file. No app code.

## Acceptance criteria

- `page_version` is defined once under `spec/` (`grep -rn "def page_version" spec` lists only `spec/support/system/page_version.rb`).
- Both stale-broadcast system specs still pass unchanged in behaviour, with no local definition.
- No spec file gets a second copy of the helper.

## Verification

`bin/test-all && bundle exec standardrb`. No new test to write first: the two existing system specs are the tests. Show them red before the move by removing the local definition and running `bundle exec rspec spec/system/stale_broadcasts_spec.rb spec/system/pick_ring/stale_picks_spec.rb` (NoMethodError), then add the module and see them pass.

## Out of scope

- Merging the request-spec and job-spec version readers listed above into this helper: they read HTML, not the live page.
- Any change to what the specs assert.

## Comments

Decided: a module included for `type: :system` in `spec/support/system/page_version.rb`, because `SystemSessions` already sets that pattern and the two callers share no shared context. Instead of: adding it to the "resizable window" or "pick ring" shared context, which `stale_broadcasts_spec.rb` does not use.

Decided: low priority and no Security or Model line, because it is a test-only cleanup of two specs. Instead of: normal priority.
