# 191: Found panels' fade keeps the showing's clock on redraw

Status: deployed
Kind: behavioural
Blocked by: 243
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: A found Set's panel, the arrival outline and the locked-out shake no longer restart when the screen refreshes, so they fade out on time.

## Request

Deferred from 188. Keep the found panels' fade on the showing's clock when a screen redraws. Any room update during a found Set's 5 seconds (`UnlockBroadcastJob` ending another player's lockout, `ClearLastDealtJob` after a recent deal) re-renders the player screen's Set found panel and the big screen's Correct panel, which restarts their `.found-set-flash` animation, so the panel is cut off at full opacity when the showing ends instead of fading. Start the fade from the claim's `resolved_at` (for example a negative `animation-delay` the server renders) on both panels, and on any other element that uses `.found-set-flash`.

## Spec references

- Shared: 10. Cards and visual system > Visual system, "Animations keep their clock" (new, this ticket)
- Shared: 4. Data Model > `Game` (`last_dealt_at`, new, this ticket)
- Shared: 7. Realtime: Action Cable + Turbo Streams > Screens ignore broadcasts older than what they show (equal versions render, so a rebroadcast redraws)
- 8. Big screen (`/games/:code`) > Announcement band, Correct; Playing (the arrival outline)
- 8. Player screen (`/games/:code/controller`) > Board; states 6 (Locked out, "shakes once") and 7 (Set found)
- 11. Selection submission UX (decision) > The result on the board, Arrival outline

## Scope

- A migration adding `games.last_dealt_at` (datetime, nullable, no default). `Game#resolve_no_set!` and `Game#deal_found_set!` write `last_dealt_at: Time.current` in the same `update!` that writes `last_dealt`, a deal of no cards included. Nothing clears it: it is read only while `last_dealt` names cards
- One view helper (`app/helpers/`, its own module or `ApplicationHelper`; name it for what it does, such as `animation_clock_style(started_at)`) returning the inline style `animation-delay: -<seconds>s` for the time since `started_at`, in seconds with three decimals (`animation-delay: -1.500s`), clamped at 0 for a stamp in the future, and nil for a nil `started_at`, so the element then renders with no `style` and animates from the render, as today
- Apply it on every element that carries a one-shot animation inside a broadcast region, and only those:
  - the player screen's Set found panel (`[data-found-panel]`, `app/views/players/controller/_status_panel.html.erb`, `:found`) from `game.flash_claim.resolved_at`
  - the big screen's Correct panel (`app/views/games/_announcement.html.erb`, the `found-set-flash` result panel, only when the claim is correct) from `flash_claim.resolved_at`
  - the locked-out panel (`_status_panel.html.erb`, `:locked`, `animate-shake`) from `player.lockout_claim.resolved_at`
  - each just-dealt card's `animate-arrive` wrapper on the big screen (`app/views/games/_board.html.erb`) and the player screen (`app/views/players/controller/_board_strip.html.erb`) from `game.last_dealt_at`
- `app/assets/tailwind/application.css`: no change to any keyframe, length or token; at most a comment on `.found-set-flash`, `--animate-arrive` and `--animate-shake` saying the views start them from the server's stamp (SPEC §10, Animations keep their clock)
- `ClearLastDealtJob`'s comment may stay as it is
- Must not touch: the animations' lengths, keyframes, colors or fill modes, `Game::FOUND_SET_TIME`, `Game::RESULT_TIME`, the jobs' waits, the `countdown` controller, the infinite animations (`pending-spin`, `card-ring-pulse`) and the byline hop, `docs/design-system.md`

## Acceptance criteria

1. `games.last_dealt_at` exists, nullable; a found Set's deal and a No Set's deal each set it to the time of the deal, beside `last_dealt`
2. The helper returns `animation-delay: -1.500s` for a stamp 1.5 seconds ago, `animation-delay: 0.000s` for a stamp in the future, and nil for nil
3. While a found Set shows, the player screen's Set found panel and the big screen's Correct panel render `style="animation-delay: -N.NNNs"` with N.NNN the seconds since the claim's `resolved_at`; a wrong or time's up panel on the big screen carries no such style
4. The locked-out panel renders the delay from the lockout claim's `resolved_at`, so 1 second into a lockout it carries `animation-delay: -1.000s` and, being past the 0.4s shake, does not shake on that render
5. Each just-dealt card on the big screen board and the player screen board renders the delay from `last_dealt_at`; with `last_dealt_at` nil the cards keep `animate-arrive` and carry no style
6. In a browser, a room update broadcast 1 second into a found Set's showing leaves the redrawn Set found panel's animation at about 1 second in (its `getAnimations()[0].currentTime` at least 900 ms right after the redraw), not back at 0
7. Every existing spec stays green; the found-set, arrival and locked-out request specs that assert the classes keep passing unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the helper spec (`spec/helpers/`, time frozen: 1.5s ago, future, nil); the `Game` model examples that both deals set `last_dealt_at`; request examples in `spec/requests/games/playing_spec.rb` (or a new file beside it, keeping each file under 8 s) for criteria 3 to 5. Then one system spec, under 8 s, for criterion 6: a found Set showing on a player screen, `game.broadcast_game_state` after a 1-second wait, then read the redrawn panel's animation `currentTime` with `evaluate_script`.

## Out of scope

- Changing any animation's length, timing curve or look: the found Set's 3 seconds are ticket 243's, the arrival outline's color ticket 244's, the shake under reduced motion ticket 236's
- The countdown rings, already on the server's clock through the page's clock offset (SPEC §6)
- A Stimulus controller or client-side clock for these animations
- Clearing `last_dealt_at` when `last_dealt` is emptied, or a constant for `ClearLastDealtJob`'s 3 seconds
- Any DESIGN change

## Comments

Decided: the scope covers the arrival outline on both boards and the locked-out panel's shake as well as both found panels, because a search for one-shot animations inside broadcast regions finds the same flaw there: `animate-arrive` restarts on any redraw within its 3 seconds and is cut off at full color when `ClearLastDealtJob` runs (the job's own comment names the replay), and `animate-shake` replays on every room update during a lockout of up to 15 seconds, though SPEC says the panel shakes once. Instead of: the two `.found-set-flash` panels alone, the rest left as Deferred follow-ups.

Decided: additive migration adding `games.last_dealt_at` (datetime, nullable), written by both deals and never cleared, because nothing stored says when the last deal happened and the outline must run from that moment. Instead of: remembering arrival start times in page memory (wrong for a page opened mid-outline) or reshaping the `last_dealt` json.

Decided: the server renders a negative `animation-delay` through one helper, with no script, because broadcast markup is the same for every viewer (SPEC §7), the request suggested it, and its error is only the broadcast's delivery time, tens of ms on a 3-second fade. Instead of: a Stimulus controller reading a started-at value and the page's clock offset, as the countdowns do.

Decided: Blocked by 243, which rewrites the `.found-set-flash` length and its comment and the found-showing specs this ticket builds on, so the brief reads `Game::FOUND_SET_TIME`'s 3 seconds where the request says 5. Instead of: building both in parallel worktrees.

Decided: Priority normal, not low as a follow-up usually is, because it fixes broken behaviour in built work seen on most found Sets and deals (a panel or outline cut off at full strength, a shake replayed). Instead of: low.

Decided: the system spec reads the time into the fade as `currentTime` less the animation's delay, because a negative `animation-delay` shifts the effect's clock and leaves `currentTime` at 0 on a fresh animation, so the criterion's bare `currentTime` could never pass. Instead of: asserting `currentTime` alone.

Deferred (park): Give a just-dealt card's arrival look one helper for the big screen and the player screen: in `app/helpers/animation_clock_helper.rb`, one method that takes the game, the card and the screen's outline classes (`outline-4 outline-offset-4 rounded-xl [--arrive-extent:8px]` or `outline-3 [--arrive-extent:3px]`) and returns the classes and the clock style together, nil for a card not just dealt, used by `app/views/games/_board.html.erb` in place of its two `game.just_dealt?(card.id)` asks and by `app/views/players/controller/_board_strip.html.erb` in place of its `arrive` and `clock` lambdas, with the same markup as now. And where the parked line from 262 names the arrival's length on `Game`, have `end_arrival` in `spec/support/system/pick_ring.rb` and the last example of `spec/views/tvs/board_spec.rb` compare with that constant instead of a bare 3000, and add one expectation that `ClearLastDealtJob` is enqueued that many seconds out, so the stylesheet's `arrive 3s`, the TV's fade and the job's wait are each held to it. Parked in docs/tidy-backlog.md.

