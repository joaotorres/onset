# 94: Finish the one-home rule for spec helpers

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Themes
Model:
Effort:
Changelog: Behind the scenes: each shared spec helper now has one home, and locked-player specs no longer fail on a slow run.

## Request

Deferred from 84. Behind the scenes: finish the one-home rule for spec helpers after the tickets that landed beside 84, 85 and 86. `spec/support/system/chrome_driver.rb` patches Capybara's Chrome 158 storage reset twice (`ChromeResetWithoutWildcardOrigin` from 8c1d4ab and `ChromeStorageResetForAnyOrigin` from 2f3f4bc): the second is prepended last, runs first and never passes the "*" origin on, so the first is dead code; keep one. `html_data` is defined in `spec/system/settings_menu/other_tab_spec.rb` and `spec/system/settings_menu/back_from_another_site_spec.rb`, beside `data_theme` in `spec/support/system/static_error_pages.rb`; `away_and_back` in `spec/system/settings_menu/back_from_another_site_spec.rb` and `spec/system/static_error_pages/back_from_another_site_spec.rb`; `on(session)` in `spec/system/bots/add_bot_spec.rb`, `spec/system/telemetry_spec.rb` and `spec/support/system/realtime_sync.rb`: one of each in spec support. Ticket 68's specs build players with literal preset colors where the color is not the point, against ticket 86's "every other build uses the helper": use `create_player` in `spec/requests/bots_spec.rb`, `spec/helpers/tracking_helper_spec.rb`, `spec/system/bots/add_bot_spec.rb`, `spec/system/bots/add_bot_look_spec.rb` and the `person` helper of `spec/models/bot_spec.rb`, keeping the literals where an example checks which color is taken. `spec/requests/in_game_rate_limits_spec.rb` has three join helpers (`join`, `join_to`, `join_to_game`), repeats `expect_silent` inline and sets up a host's room four times, as `host_room` in `spec/requests/bots_spec.rb` does again: one of each. `spec/support/system/locked_entry.rb` locks both players for 5 seconds and then loads the player screen at three sizes, so a slow run renders the last one unlocked and fails: lock for longer than the example can take. No assertion changes, no file outside `spec/`, no spec file over 8 s.

## Spec references

No spec change: specs and spec support only, nothing a user would notice. The specs keep checking what these already decide:

- SPEC.md, Shared: 2. Game Rules > Round flow (the 15 second lockout, `Game::CLAIM_TIMEOUT`) and Shared: 4. Data Model > `Player` (`locked_until`, `color` one of `Player::PRESET_COLORS`)
- SPEC.md, Shared: 5. Routes and AI opponent > Adding a bot (the host's room and its cookie)
- SPEC.md, Shared: 10. Cards and visual system > Themes, and 8. Settings menu (the back-forward cache and other-tab examples)
- `CLAUDE.md`, Testing (RSpec, specs in `spec/`, each file under 8 s)

## Scope

Only files under `spec/`. Each item below ends with one definition, in spec support, used by every caller.

1. **Chrome storage reset** (`spec/support/system/chrome_driver.rb`): delete `ChromeResetWithoutWildcardOrigin` and its `prepend`; keep `ChromeStorageResetForAnyOrigin`, the one that runs, with one comment saying why it exists and when to drop it
2. **`html_data(name)`**: one definition in the "theme" shared context (`spec/support/system/theme.rb`, beside `mark_window`), which both the settings menu and the static error pages contexts include. Delete it from `other_tab_spec.rb` and `back_from_another_site_spec.rb` (settings menu), delete `data_theme` from `spec/support/system/static_error_pages.rb`, and call `html_data("theme")` where `data_theme` was called
3. **`away_and_back`**: one definition in the same "theme" context: mark the window, visit the `data:` away page, wait for its "away" text, go back, yield to the caller's block when given (the wait for the page it came back to), then `expect_same_window`. The settings menu spec passes its wait for the "New to Set? How to play →" link as the block; the static error pages spec calls it without one. Delete both file-local definitions
4. **`on(session, &)`**: one definition in a module under `spec/support/system/` included for `type: :system`. Delete it from `add_bot_spec.rb`, `telemetry_spec.rb` and the "realtime sync" context
5. **`create_player`** in `spec/requests/bots_spec.rb`, `spec/helpers/tracking_helper_spec.rb`, `spec/system/bots/add_bot_spec.rb`, `spec/system/bots/add_bot_look_spec.rb`, and `spec/models/bot_spec.rb` (its `person` helper goes; its callers use `create_player(game, name:, last_seen_at:, ...)`), for every build whose color the example does not name or read back. A build stays literal where the example checks which color is taken or left: a bot's color after people took some, all 8 colors taken, a person holding a name or color the bot skips. The rule is ticket 86's item 3
6. **One join helper** in `spec/requests/in_game_rate_limits_spec.rb`: `join`, `join_to` and `join_to_game` become one, which opens a session of its own, posts the join to the room it is given (the file's `game` by default) and returns the session; the "no host cookie" block's inline joins use it too
7. **One `expect_silent`** in that file: it takes the room (default `game`) and the player whose stream it watches, so the host's Start game and Play again example calls it instead of repeating it inline
8. **One `host_room`** for request specs in `spec/support/requests/`, included for `type: :request`: posts `games_path` in the session it is given (the example's own by default) and returns the room. Used by `bots_spec.rb` (its own definition goes), the four host setups in `in_game_rate_limits_spec.rb`, and every other request spec setup that creates a room only to hold its host cookie: `games/start_spec.rb`, `games/restart_spec.rb`, `players/create_spec.rb` ("does not make the creator the host player") and `players/join_spec.rb` (the big screen link examples). Not where the creation itself is what the example checks (`games/create_spec.rb`, the room-creation rate limit)
9. **Locks that outlast the example**: every system spec or system support file that sets `locked_until` for a render sets it 1 minute ahead, not 5 or 10 seconds: `spec/support/system/locked_entry.rb` (`lock_both!`), `spec/support/system/player_screen.rb` (the "No Set countdown, locked out" state, `resolve`, the 8-player context's locked player), `spec/system/big_screen_theme/light_values_spec.rb` and `spec/system/dark_contrast/big_screen_spec.rb` (both locks)

Must not touch: anything outside `spec/`, what any example asserts, `display_cookie_renewal_spec.rb`'s `join!` and the "games while playing" context's `sign_in_player` (they join in the example's own session and return a player, a different helper), the telemetry spec's `join` (fills a join page already open, unlike realtime sync's), and the literal colors ticket 86 kept.

## Acceptance criteria

- `ChromeResetWithoutWildcardOrigin` appears nowhere under `spec/`; system specs still pass, so the storage reset between examples still works
- `def html_data`, `def away_and_back`, `def on(` and `def host_room` each appear exactly once under `spec/`, in `spec/support/`; `def data_theme`, `def person`, `def join_to` and `def join_to_game` appear nowhere
- `spec/requests/in_game_rate_limits_spec.rb` has one join helper and one `expect_silent`, and no `post games_path` outside `host_room` but the room-creation limit example
- In the five ticket 68 files, every `players.create!` with a literal color sits in an example that names or reads that color, or checks which colors are taken; the rest use `create_player`
- No `locked_until: 5.seconds.from_now` or `10.seconds.from_now` under `spec/system/` or `spec/support/system/`
- No `expect` is added, removed or loosened: each example checks what it checked before (an added wait inside `away_and_back` is a wait, not a check)
- `git diff --stat` for the build shows only files under `spec/`
- `bin/test-all` names no spec file over 8 s

## Verification

`bin/test-all && bundle exec standardrb`

A refactor of specs, so no new example. Before changing anything, run the files this touches (`bundle exec rspec spec/requests/in_game_rate_limits_spec.rb spec/requests/bots_spec.rb spec/models/bot_spec.rb spec/system/settings_menu spec/system/static_error_pages spec/system/bots spec/system/player_screen_theme`) and keep their example counts: the same counts must pass after. For the lock, show it red first: in one `locked_entry_*_spec.rb` example, with `lock_both!` still at 5 seconds, sleep 6 seconds between two sizes (a throwaway edit, never committed) and see it fail, then with the 1 minute lock see it pass, and drop the sleep.

## Out of scope

- A shared `record_tracks`/`record_events` for the add-bot and telemetry specs, or any other helper the request does not name
- Moving the remaining literal colors ticket 86 kept
- Splitting `spec/system/realtime_sync/claim_spec.rb` or `game_over_spec.rb`, already over 8 s before this (ticket 86's note), unless this build makes one of them slower
- Any change to `app/`, `config/` or `SPEC.md`

## Comments

Decided: no spec change, because only files under `spec/` change and no user would notice. Instead of: a SPEC note on spec helpers.

Decided: keep `ChromeStorageResetForAnyOrigin` and delete `ChromeResetWithoutWildcardOrigin`, because the kept one is the one that runs (prepended last) and clears only the storage types Capybara asked for. Instead of: keeping the older one.

Decided: `html_data` and `away_and_back` live in the "theme" shared context beside `mark_window` and `expect_same_window`, because both settings menu and static error pages contexts include it. Instead of: a new support file for two methods.

Decided: `html_data("theme")` replaces `data_theme`, because `getAttribute('data-theme')` and `dataset.theme ?? null` return the same value. Instead of: keeping `data_theme` as a wrapper, which is a second definition.

Decided: the one `away_and_back` waits for the away page and yields the caller's wait for the page it came back to before `expect_same_window`, because the settings menu version needs its link wait before the window check and the static error pages version gains only a wait. Instead of: two helpers or an argument naming the link.

Decided: `on(session, &)` goes in a module under `spec/support/system/` included for every system spec, because add-bot and telemetry specs include no shared context in common with realtime sync. Instead of: putting it in the "realtime sync" context and including that.

Decided: `host_room` is one request-spec helper in `spec/support/requests/`, used by every request spec that creates a room only to hold its host cookie (start, restart, the players create and join examples too), because the fix covers the whole flaw (loop-rules section 11). Instead of: only the two files the request names.

Decided: the rate-limits spec keeps its one join helper in the file, because it is the only spec that opens sessions; `display_cookie_renewal_spec`'s `join!` and `sign_in_player` join in the example's own session and return a player, a different helper. Instead of: one request-wide join helper for all three shapes.

Decided: every system spec lock set for a render runs 1 minute, the big screen's 10 second locks and the player screen's 5 second ones included, because each can lapse on a slow run as `locked_entry.rb`'s did, and 1 minute still shows a two digit countdown like a real 15 second lock. Instead of: `Game::CLAIM_TIMEOUT` (15 s, a thinner margin) or 1 hour as `rail_fit.rb` uses (a four digit countdown on the player screen).

Decided: Priority normal, because a flaky locked entry example can fail any later build's Verification run. Instead of: low for a behind-the-scenes change.

Decided: `spec/requests/focusable_ids_spec.rb` (ticket 88, landed after triage) uses `host_room` too, because its room is made only for the host cookie and the fix covers the whole flaw. Instead of: leaving a fifth `post games_path` setup.

Decided: the settings menu spec wraps the shared `away_and_back` as `leave_and_come_back`, passing its link wait as the block, because a shared context's method is replaced, not overridden, by a same-named `def` in the group, so `super` cannot reach it. Instead of: repeating the block at all six call sites.

Decided: `expect_silent(session, room: game, watching: "Alice")` takes the room and watched player as keywords, because the call reads as what it watches. Instead of: positional arguments.

Decided: leave `spec/system/bots/play_fit_spec.rb` (8.3 s and 8.5 s, from ticket 69) unsplit here, because it was over 8 s before this build, this build did not slow it, and its one example loop has no describe groups to split by. Instead of: a new shared context and a second file in this refactor.

Deferred: Behind the scenes: split `spec/system/bots/play_fit_spec.rb`, over 8 s since ticket 69, into files under 8 s each (its three sizes are one example loop, so a shared context for the setup and a file per size or two). Filed as 95.

Decided (deep review 20261130-081833): the copies below are a follow-up, because each has a plain fix, no user would notice it, and this is the third cleanup of the same kind (84, 94), so it also writes the rule down. Instead of: leaving them as judgement calls in the report.

Deferred: Behind the scenes: one home for the Set scan and for the spec helpers still written more than once after 94, and the rule written down. (1) The Set scan: `Card.any_set_on?` (`app/models/card.rb:22`) and `BotMoveJob` (`app/jobs/bot_move_job.rb:14`) each walk `combination(3)` with `Card.valid_set?`, and 13 spec lines do it again to find a Set's or a non-Set's ids (`spec/models/bot_timer_spec.rb:26,28`, `spec/models/claim_spec.rb:14,18`, `spec/requests/in_game_rate_limits_spec.rb:37`, `spec/requests/claims_spec.rb:20,42,198`, `spec/support/system/claim_submit.rb:44,46`, `spec/jobs/bot_move_job_spec.rb:16`, `spec/jobs/expire_claim_job_spec.rb:10,40`): one `Card` method listing the Sets among some cards, used by both app callers, and one spec helper for a Set's and a non-Set's ids on a game's board. (2) `focused_label` and `focus(selector)`, the same in `spec/system/keyboard_focus/big_screen_spec.rb:10,14` and `player_screen_spec.rb:9,11`. (3) The lowest-draw `Player.bot_random` double with its reset, in `spec/models/bot_timer_spec.rb:8` and `spec/jobs/bot_move_job_spec.rb:29`, and `BotMoveJob.perform_now(bot, bot.reload.bot_timer)` in `spec/jobs/bot_submit_job_spec.rb:12`, `spec/requests/games/bot_mark_in_play_spec.rb:30` and `spec/support/system/bots_play_fit.rb:20`. (4) `sign_in_player` and `status`, in `spec/support/requests/games_playing.rb:5,16` and again in `spec/requests/games/ready_spec.rb:7`, `ended_spec.rb:7`, `waiting_spec.rb:7,12` and `spec/requests/bots_spec.rb:253`. (5) `SWEEP_HEIGHTS` (`spec/support/system/play_area_fit.rb:40`) lists the stylesheet's height steps by hand, which `spec/assets/height_variants_spec.rb` already reads from the CSS, so a moved step leaves the sweep off its edge. Search `spec/` for any other helper defined in two files and give each one home too. Then add one line to `CLAUDE.md`, Testing: a helper two spec files use lives in `spec/support/`, so later builds stop writing second copies. Filed as 98.
