# 166: One home for the system specs' guest join flow

Status: deployed
Kind: behavioural
Blocked by: 154
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the system specs' guest join flow lives in one helper.

## Request

Deferred from 154. Behind the scenes: one home for the system specs' guest join flow, a second player visiting the join page, filling in a name, optionally picking a swatch and clicking Join, then waiting for "You're in". It is copied about 20 times under `spec/system/` and `spec/support/system/`, among them `realtime_sync.rb`'s `join`, the telemetry spec's `join`, and the phone joins in the add bot and host player screen specs. Move it to one helper in `spec/support/system/` beside ticket 154's room set-up helpers and use it everywhere. No behaviour change.

## Spec references

No spec change: specs only, no behaviour moves. The rule is CLAUDE.md, Testing ("a helper two spec files use lives in `spec/support/` ... never as a second copy"). The behaviour these specs assert stays as SPEC.md has it: 8. Join page (`/games/:code/players/join`); 8. Player screen (`/games/:code/controller`).

## Scope

Specs only, under `spec/`. One helper for filling in the join form, in the module ticket 154 adds under `spec/support/system/` (beside `host_joins` and `host_big_screen`, included for every system spec), never a shared context a caller has to remember:

- **`join_as(name, swatch: nil, code: nil)`**: when `code` is given, visit that room's join page first; otherwise work on the join page already open. Fill in the name, click the swatch at that index when given, click Join, wait for "You're in" and both cable stream sources connected. It does not switch sessions: a caller on another browser wraps it in `on(...)` (or the `Capybara.using_session` it already has)
- 154's `host_joins` calls `join_as(name, swatch:)` after "Start a game" instead of its own fill-in and Join steps, so the host and guest flows share the form steps
- Replace every copy with it:
  - support helpers that only join, removed and their callers moved to `join_as`: the waiting invite support's `join_as(name)` (callers pass `code: game.code`), the telemetry support's `join(name, swatch)` (both telemetry specs, the host join after "Start a game" in the telemetry spec included, on the page already open), the realtime sync support's `join(session, name, swatch)` (its two callers wrap `join_as` in `on(session)`, with `code: @code`)
  - support helpers that join and then do more, keeping their names and their later steps, with the join part now a `join_as` call: the claim submit support's `join(names:, cards:)`, the player screen support's `start_with`, the game over standings support's `before`
  - inline copies in specs: the big screen realtime start spec (each phone, swatch `i`), the big screen realtime join spec (in the tab "Join from this computer" opens, no `code:`), the add bot spec's and the bots host player screen spec's phone joins, the claim profile spec's logged-in join, the main screen link spec, the keyboard focus main screen link and player screen specs, and the computer player screen footer spec (its resize stays after the call)
- Each caller keeps the swatch it clicked before: a copy that clicked the first swatch passes `swatch: 0`, one that clicked none passes none. Each keeps the assertions it makes after the join; any it made inside the old copy that the helper's waits cover (a `have_current_path` on the player screen, a cable source count) may go
- Before finishing, grep `spec/system` and `spec/support/system` for `click_button "Join"`: the only left are the helper's, the landing's room code form (dark contrast landing and join spec, settings menu light values spec) and the join page's blank name error (dark contrast landing and join spec), which submit no join
- A same-named helper a spec file or shared context defines itself would silently replace the included one: remove every local definition the helper replaces
- Leave as they are: specs that only visit the join page and check it (byline footer fit, claim profile's other examples, settings menu, name and colors), specs that make players with `create_player` or `Game.create!`
- Must not touch: anything under `app/` or `config/`

## Acceptance criteria

- `spec/support/system/` has one definition of `join_as`, in the same module as 154's `host_joins` and `host_big_screen`, and `host_joins` calls it
- No file under `spec/` defines `join_as` or a `join` that fills in the join form, other than that module; the claim submit support's `join(names:, cards:)` stays, built on `join_as`
- `click_button "Join"` appears under `spec/system` and `spec/support/system` only in the helper and in the three non-join examples named in Scope
- Every changed spec passes with the same examples as before (no example removed, renamed or marked pending), and each changed spec file runs under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: none new, the existing specs are the check. Run each changed file with `bundle exec rspec <path>` before and after its move, and the whole suite at the end.

## Out of scope

- The host flows (`host_joins`, `host_big_screen`), ticket 154, beyond `host_joins` calling `join_as`
- The layout measuring helpers (ticket 150), the login helpers (ticket 140), the fit script checks (ticket 167)
- New specs or new assertions
- Any change under `app/`

## Comments

Decided: one helper, `join_as(name, swatch: nil, code: nil)`, that visits the join page only when given a code, because the telemetry spec's host join and the realtime join spec's new tab arrive on the join page another way and 154's `host_joins` ends in the same form steps, so one helper covers all three. Instead of: a guest-only helper that always visits, leaving those copies inline.

Decided: the name `join_as`, already used by the waiting invite support for the same steps. Instead of: a new name such as `player_joins`.

Decided: the helper waits for "You're in" and both cable stream sources connected, the strongest wait among the copies, and callers keep the swatch they clicked. Instead of: each caller's own wait.

Decided: helpers that join and then add players or start the game (`start_with`, the claim submit `join`, the game over standings set-up) keep their names and call `join_as` for the join, because their later steps differ. Instead of: folding them into the one helper.

Decided: Blocked by 154, because the helper lives in the module 154 adds and `host_joins` calls it. Instead of: building it first and moving it later.

Decided: Priority low, because nothing is broken for a user. Instead of: normal.

Decided: Feature AI opponent, ticket 154's, which this is deferred from. Instead of: a new feature name for spec tidying.

Deferred (minor): One request-spec join helper in `spec/support/requests/players.rb`, as 166 gave the system specs: `join_as` in `spec/requests/players/claim_profile_spec.rb` (which also clashes by name with the system helper), `join` in `spec/requests/players/add_bot_row_spec.rb` and `spec/requests/in_game_rate_limits_spec.rb`, and `join_host` in `spec/requests/add_bot_buttons_spec.rb` all post the join form with small differences (session, return value, defaults); fold them into one helper with keyword options, and keep apart only those whose bodies cannot share it. Filed as 171.

Deferred (minor): One start-with-players helper for the system specs: `join(names:, cards:)` in `spec/support/system/claim_submit.rb` and `start_with(names, cards:)` in `spec/support/system/player_screen.rb` have the same body (`join_as` the first name, create the other players, start the game, deal the board), a second copy against CLAUDE.md's Testing rule. Keep one, named `start_with`, beside `join_as` in `spec/support/system/host_room.rb`, and point both contexts' callers at it. Filed as 182.
