# 154: One home for the bot system specs' room set-up

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the host's room set-up in the system specs has one home.

## Request

Deferred from 48. Behind the scenes: the system specs for bots each rebuild the same room set-up, against CLAUDE.md Testing, "never as a second copy": the host joining from their own browser is `host_joins` (`spec/system/bots/host_player_screen_spec.rb:12`), `host_screen_room` (`spec/system/bots/remove_bot_spec.rb:15`) and inline in `remove_bot_fit_spec.rb`, and opening the room as the big screen is `big_screen_room` (`remove_bot_spec.rb:7`), `host_big_screen` (`spec/system/keyboard_focus/big_screen_spec.rb:12`) and inline in `spec/system/bots/add_bot_spec.rb` and `spec/support/system/realtime_sync.rb`. Move each flow to one helper in `spec/support/system/`, use it from every file named, and check every other system spec for an inline copy. No behaviour change.

## Spec references

No spec change: specs only, no behaviour moves. The rule is CLAUDE.md, Testing ("a helper two spec files use lives in `spec/support/` ... never as a second copy"). The behaviour these specs assert stays as SPEC.md has it: AI opponent > Adding a bot, Removing a bot; 8. Big screen; 8. Player screen (1. Waiting).

## Scope

Specs only, under `spec/`. Two flows, each with one home in a module under `spec/support/system/` included for system specs (as `ClaimState` and `SystemSessions` are), never a shared context a caller has to remember:

- **The host joins from their own browser.** `host_joins(name = "Alice", swatch: nil)`: from the landing, Start a game, fill in the name, click the swatch at that index when given, Join, wait for "You're in" and both cable stream sources connected, return the `Game` found by the code in the URL. Replaces:
  - `host_joins` in the bots host player screen spec and `host_screen_room` in the remove bot spec
  - the inline copies in the remove bot fit spec, the `ClaimState` module (`setup_claim_state`), the pick ring support (`watch_claim_as_alice`), the tap card claim shared context and the content width spec. The four that click the first swatch pass `swatch: 0`, so each keeps the color it had; the remove bot fit spec resizes before the call as now
- **The host opens the room as the big screen.** `host_big_screen`: from the landing, Start a game, "Use this screen as the big screen instead", wait for the cable stream source connected, return the `Game` found by the page's `[data-room-code]`. Replaces:
  - `big_screen_room` in the remove bot spec and `host_big_screen` in the keyboard focus big screen spec
  - the inline copies in the add bot spec, the realtime sync shared context (which keeps its `@code`, now from the returned game) and the main screen link spec's host example
- Each caller keeps the assertions it makes after the set-up; any it made inside the old copy that the helper's waits do not cover (a `have_current_path` on the player screen) may go, since the helper's "You're in" wait reaches the same page
- Before finishing, grep `spec/` for "Use this screen as the big screen instead" and for `click_button "Start a game"` followed by a name and Join: no system spec or support file builds either flow inline any more, and no helper of another name does the same steps
- Leave as they are: the telemetry spec and the settings menu closing spec, which assert between the steps of starting a room, and the request spec that reads the big screen link; specs that make a room with `Game.create!` and visit it
- A same-named helper a spec file defines itself would silently replace the included one: remove every local definition the helpers replace
- Must not touch: anything under `app/` or `config/`, and the guest join flow (Out of scope)

## Acceptance criteria

- `spec/support/system/` has one definition each of `host_joins` and `host_big_screen`, included for every system spec
- No file under `spec/` other than that support file defines `host_joins`, `host_screen_room`, `big_screen_room` or `host_big_screen`
- "Use this screen as the big screen instead" appears in no system spec or system support file but the helper's (the request spec that checks the link may keep it)
- No system spec or system support file but the helper's clicks "Start a game" and then fills in the name and clicks Join; the telemetry and settings menu closing specs still click "Start a game" for the steps they assert
- Every changed spec passes with the same examples as before (no example removed, renamed or marked pending), and each changed spec file runs under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: none new, the existing specs are the check. Run each changed file with `bundle exec rspec <path>` before and after its move, and the whole suite at the end.

## Out of scope

- The guest join flow (a second player visiting the join page and joining), copied about 20 times: its own request, below
- The layout measuring helpers (ticket 150), the login helpers (ticket 140)
- New specs or new assertions, including ticket 153's, which uses these helpers once they exist
- Any change under `app/`

## Comments

Decided: scope covers every inline copy of the two flows, adding `ClaimState`, the pick ring and tap card claim support, the content width spec and the main screen link spec to the request's list, because the request asks to check every other system spec and the copies are the same steps. Instead of: the bot specs only.

Decided: the helpers are named `host_joins` and `host_big_screen`, the names already in use, in one module included for system specs, with `host_joins` taking an optional swatch index so callers that pick the first swatch keep doing so. Instead of: new names, or always clicking a swatch.

Decided: both helpers return the `Game` found by the code the page shows (the URL, `[data-room-code]`), because that is what the browser opened. Instead of: `Game.last`.

Decided: the telemetry and settings menu closing specs keep their inline steps, because they assert between the steps of starting a room. Instead of: bending the helper to take a block.

Decided: the guest join flow is left for a request of its own, because it is a different flow with about 20 copies and several variants (session, swatch, waits), and folding it in would double this ticket. Instead of: one ticket for every join.

Deferred: Behind the scenes: one home for the system specs' guest join flow, a second player visiting the join page, filling in a name, optionally picking a swatch and clicking Join, then waiting for "You're in". It is copied about 20 times under `spec/system/` and `spec/support/system/`, among them `realtime_sync.rb`'s `join`, the telemetry spec's `join`, and the phone joins in the add bot and host player screen specs. Move it to one helper in `spec/support/system/` beside ticket 154's room set-up helpers and use it everywhere. No behaviour change. Filed as 166.

Decided: Priority low, because nothing is broken for a user. Instead of: normal.

Decided: Feature AI opponent, ticket 48's, which this is deferred from. Instead of: a new feature name for spec tidying.

Decided: the helpers live in `spec/support/system/host_room.rb` (module `HostRoom`); the content width spec keeps its own path assertion after `host_joins`, since it checks that page. Instead of: dropping it. Note: `bin/test-all` names `host_player_screen_spec.rb` over 8 s (10 s); the move only removed a local helper from it, so the size is unchanged.

Deferred (minor): `spec/support/system/host_room.rb` and `spec/support/requests/host_room.rb` both define `module HostRoom`, so Ruby reopens one module and each spec type includes the other's helpers: request specs get `host_joins`, `host_big_screen` and `join_as`, system specs get `host_room`, and `spec/requests/players/claim_profile_spec.rb`'s local `join_as` shadows the system one. Give each spec type's module its own name and fix the system file's header comment to match. Filed as 178.
