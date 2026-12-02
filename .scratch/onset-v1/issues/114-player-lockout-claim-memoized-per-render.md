# 114: Player lockout claim memoized per render

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: a locked-out player's screen looks up the failed claim once per render instead of twice.

## Request

Deferred from 111. Behind the scenes: `Player#lockout_claim` is not memoized, and the player screen's status panel and locked SET! countdown each call it, so one render looks the claim up twice, where 111's scope said to read it once. Memoize it per render (and keep `Player#lockout_reason` and `Player#lockout_seconds` on that one lookup).

## Spec references

No spec change. SPEC.md, 8. Player screen (`/games/:code/controller`), state 6 Locked out, and Shared: 4. Data Model > `Player` Methods (`lockout_seconds`) already say what the panel and countdown show, from the one claim behind the lockout; this only makes the code read it once.

## Scope

- `app/models/player.rb`: memoize `Player#lockout_claim` on the instance, so `lockout_reason`, `lockout_seconds` and the status panel's "Wrong!" / "Time's up!" / "−1" share one lookup per render. The memo must never outlive its lockout or the row's state:
  - It is valid only for the player's current `locked_until`: a new lockout (`Claim#resolve` writes a new `locked_until`, `app/models/claim.rb:107`) looks the claim up again on the same instance, which is the instance `after_update_commit :broadcast_controller_status` renders
  - `Player#reload` clears it
  - A lookup that finds no claim is memoized too (a `nil` is one query, not one per call)
- No view change is needed: `app/views/players/controller/_status_panel.html.erb` (the `:locked` variant, line 50) and `app/views/players/controller/_locked_set.html.erb` (line 2) already call `player.lockout_claim` and `player.lockout_seconds`, so they share the memo. Leave them calling the player; do not pass the claim around as a local
- `spec/models/player_spec.rb`: the `#lockout_reason` and `#lockout_seconds` examples create a second claim on the same instance after reading the first, without changing `locked_until`; make them `reload` the player (or build a fresh one) before the second read, so they test the lookup, not the memo

Searched for the same flaw elsewhere: `lockout_claim` has exactly two callers, `Player#lockout_reason` (specs only) and `Player#lockout_seconds`, plus the status panel's `:locked` variant, so the locked-out render (the `:locked` panel beside the locked SET! countdown, in the playing and No Set branches of `app/views/players/_controller_status.html.erb`) is the only place a render reads it twice. `Claim#lockout_seconds` is a computed value, not a query; the big screen announcement reads `flash_claim`, not the player's claims. No other per-render double lookup of this kind.

Must not touch: what the panel, countdown or announcement show, the lockout length, claim resolution, the schema.

## Acceptance criteria

- One render of the player screen of a locked-out player (the `:locked` panel and the locked SET! countdown together) runs one query for the player's failed claim, not two
- During a No Set countdown with the player locked out, and during the block after a refusal, the lockout still reads its claim at most once
- `Player#lockout_claim`, `#lockout_reason` and `#lockout_seconds` called twice on one instance run the claim query once
- A second lockout on the same instance (a new `locked_until` after a new failed claim) reads the newer claim, not the memoized one
- After `reload`, the claim is looked up again
- A player with no failed claim memoizes the empty result: repeated calls run one query
- Nothing a player or the big screen sees changes: the four wrong / Time's up, penalized / not cases of ticket 111 and the 3 s / 15 s lockout lengths of ticket 106 pass unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Write first, in `spec/models/player_spec.rb`: query-count examples (subscribe to `sql.active_record` and count the statements that read `claims`) for the memo, the new-lockout re-read, the `reload` re-read and the nil case. In `spec/requests/games/playing_spec.rb`, next to the locked-out status slot examples: GET the player screen of a locked-out player and assert one `claims` lookup for the lockout.

## Out of scope

- Memoizing anything else on `Player` or `Game`
- Passing the claim to the partials as a local, or a new view helper
- Any change to the lockout length, the "−1" rule, the status panel's look, the big screen or `docs/design-system.md`

## Comments

Decided: No spec change and Kind stays behavioural, because the filed change is behind the scenes: the player sees the same panel and countdown, and SPEC §8 state 6 and `Player` Methods already state the one-claim rule 111 set. Instead of: a spec edit for an implementation detail.

Decided: memoize on the `Player` instance, valid only for the current `locked_until` and cleared by `reload`, because the instance that renders a lockout broadcast is the one that just wrote the new `locked_until`, and a bare `@lockout_claim ||=` would hand a later lockout the earlier claim's "−1" and length. Instead of: a bare memo, or passing the claim to both partials as a local, which leaves `lockout_seconds` on its own lookup.

Decided: Priority low, because it saves one query on a locked-out render and changes nothing a player sees. Instead of: normal.

Decided: no other open ticket's request touches `Player#lockout_claim`, and there is no spec change to conflict with an undeployed one. Instead of: holding the ticket.
