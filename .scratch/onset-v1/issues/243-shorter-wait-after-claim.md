# 243: Shorter wait after a claim

Status: deployed
Kind: behavioural
Blocked by: 227
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: A found Set now shows for 3 seconds instead of 5 before the next cards arrive.

## Request

After a set is claimed, currently there is a wait of a few seconds until the next set appears which is feeling quite long, let us make it a bit shorter.

## Spec references

- Shared: 2. Game Rules > Round flow (Correct Set: the found Set shows for 3 seconds, `Game::FOUND_SET_TIME`; Game end)
- Shared: 4. Data Model > `Game` (`flash_claim_id`)
- Shared: 6. Round State Machine > Server-side timers
- Shared: 10. Cards and visual system > Visual system (`.found-set-flash`)
- Shared: 12. Background Jobs (`ClearClaimFlashJob`)
- 8. Big screen (`/games/:code`) (Correct panel)
- 8. Player screen (`/games/:code/controller`) (7. Set found)
- 11. Selection submission UX (decision) > The result on the board
- GLOSSARY: Found Set

## Scope

- `app/models/game.rb`: add `FOUND_SET_TIME = 3` beside `RESULT_TIME`, each with a comment naming what it times: `FOUND_SET_TIME` the found Set's showing (the green border, the frozen board, the Correct and Set found panels, the deal at its end); `RESULT_TIME` (stays 5) a wrong claim's or a time's up's red border and band panel
- `app/models/claim.rb`: `resolve_correct!` enqueues `ClearClaimFlashJob` with `wait: Game::FOUND_SET_TIME.seconds`, and its comment names that constant. `lock_out!` keeps `Game::RESULT_TIME`
- `app/assets/tailwind/application.css`: `.found-set-flash` runs 3s, opaque for the first 2s and fading over the last 1s (keyframes opaque until about 66.7%), its comment naming `Game::FOUND_SET_TIME`
- `ClearClaimFlashJob`: comment only if it names a length; its logic stays
- Specs: every example that asserts or waits out the found Set's showing reads `Game::FOUND_SET_TIME`, never a literal 5; examples about a wrong or expired claim keep `Game::RESULT_TIME`. `spec/models/claim_spec.rb`'s "clears the flash after Game::RESULT_TIME for a correct, a wrong and an expired claim" splits into the correct case and the wrong and expired cases
- `docs/design-system.md`, as records of the new length, no design change: the `.found-set-flash` token row (Shared: Tokens), the Shared: Rules added in v19 lines on the green border's "5 seconds" and the result panels' "hold 4 seconds", the `.found-set-flash` line under Shared: Visual rules > Visual system and the Set found panel line under Components, each now 3s, holding 2s and fading over the last 1s, of `Game::FOUND_SET_TIME`. The lines on a wrong claim's red border ("red for the 5 seconds") stay
- Must not touch: `Game::RESULT_TIME`'s value, the lockouts (`SHORT_LOCKOUT`, `CLAIM_TIMEOUT`), `animate-arrive` and `ClearLastDealtJob`'s 3s, the bots' delays, the deal itself (`Game#deal_found_set!`)

## Acceptance criteria

1. `Game::FOUND_SET_TIME` is 3 and `Game::RESULT_TIME` is still 5
2. A correct claim, submitted or found by the timer, enqueues `ClearClaimFlashJob` at `Game::FOUND_SET_TIME.seconds.from_now`
3. A wrong claim and an expired claim enqueue `ClearClaimFlashJob` at `Game::RESULT_TIME.seconds.from_now`, as before
4. `.found-set-flash` in `app/assets/tailwind/application.css` animates over 3s, fully opaque for its first 2s
5. The found Set's showing still freezes the board, then deals into the Set's slots when `ClearClaimFlashJob` runs, and the Set that ends the game still shows before game over (existing specs stay green)
6. No line of `docs/design-system.md` gives the found Set's showing or its panels 5 seconds or a 4-second hold

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the `Game::FOUND_SET_TIME` and `Game::RESULT_TIME` value examples, and the `ClearClaimFlashJob` enqueue examples in `spec/models/claim_spec.rb` for a correct claim at `FOUND_SET_TIME` and a wrong and an expired claim at `RESULT_TIME`.

## Out of scope

- Shortening a wrong claim's or a time's up's red border or band panel
- Starting the panels' fade from the claim's `resolved_at` on a redraw (ticket 191)
- The new cards' arrival outline, its length or look (ticket 244)
- A setting to choose the length

## Comments

Decided: the found Set now shows for 3 seconds, because "a bit shorter" than 5 asks for a cut the room feels, 3 seconds is the arrival outline's length and the pre-185 banner's, and the green border and "+1" still read at a glance in that time. Instead of: 4 seconds, or 2.

Decided: a new constant `Game::FOUND_SET_TIME` (3) times only a correct claim's showing, and `Game::RESULT_TIME` stays 5 for a wrong claim's or a time's up's red border and panel, because the request is about the wait before the next cards and a wrong result never holds up play. Instead of: lowering `RESULT_TIME` for every result.

Decided: the Correct and Set found panels hold 2 seconds and fade over the last 1, keeping design pass v19's 1-second fade, with no design pass since no token, component or state is new (Kind behavioural); the build updates `docs/design-system.md`'s timing lines as records. Instead of: keeping v19's 80% hold, a 2.4-second hold and a 0.6-second fade.

Decided: Blocked by 227, which rewrites the `RESULT_TIME` comment in `app/models/game.rb` and the result specs this ticket changes. Instead of: building both in parallel worktrees.

Deferred (batch records): Mark docs/design-system.md's v19 history entry (around line 1304, "hold 4 s and fade over the last 1 s (`.found-set-flash` 5 s)") as "(until 243)", as SPEC marks superseded timings, so no line of it gives the found Set's showing 5 seconds or a 4-second hold, as this ticket's acceptance criterion 6 asks. Filed as 252.
