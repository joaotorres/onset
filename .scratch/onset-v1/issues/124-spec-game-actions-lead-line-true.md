# 124: SPEC §4 Game actions lead line true of each method

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Game options
Model:
Effort:
Changelog: Behind the scenes: the spec's list of the Game actions now says which ones take the lock and return nil when ignored, and which three do neither.

## Request

Deferred from 122. SPEC §4 Game, Actions says every listed action runs "under the lock (§6) and nil when ignored", but `release_claim!`, `cancel_no_set!` and `resolve_no_set!` take no lock and never return nil, `vote_start!` and `vote_play_again!` return the game on a repeat vote; the lead line is reworded so it is true of each method listed (a group for those under the lock, the rest named), and the Player methods list and any other "each ..." lead line in §4 are checked the same way.

## Spec references

Edited by this triage, to match the code:

- SPEC.md, Shared: 4. Data Model > `Game`, Methods, the Actions group

## Scope

Records only, edited in this triage: SPEC.md. No code, no tests.

- The Actions lead line is now two groups. Under the lock and nil when ignored: `start!`, `restart!`, `vote_start!`, `vote_play_again!`, `add_bot!`, `remove_bot!`, `try_claim!`, `call_no_set!`, `refuse_no_set!`, `join_no_set!`; the two votes and `join_no_set!` return the room on a repeat, said in the list. No lock and no ignored call, return value meaningless: `release_claim!`, `cancel_no_set!`, `resolve_no_set!`, each with what it does, and the last two noted as run only inside a caller's lock (`try_claim!`, `join_no_set!`, `ExpireNoSetJob`)
- Checked the same way, no change needed: the `Player` Methods list ("every public one", no "each" claim, and every public method is named), the other four `Game` groups (Questions, The waiting room, The standings, Broadcasts: they carry no shared claim, and the list's lead line, "every public one, in five groups", holds), and every other "each" in §4 (none is a lead line over a method list)

Must not touch: code, specs, the glossary (no term changes).

## Acceptance criteria

- SPEC §4 `Game` Actions no longer says every action is "under the lock and nil when ignored"
- Each of the 13 actions is named in exactly one of the two groups, and the group's claim is true of it in `app/models/game.rb`
- `release_claim!`, `cancel_no_set!` and `resolve_no_set!` are named as taking no lock

## Verification

`grep -c "each under the lock" SPEC.md; grep -c "takes no lock and ignores nothing" SPEC.md`

Tests to write first: none, records only. Passed in this triage: the first count is 0, the second 1.

## Out of scope

- Any code change, including giving the three unlocked methods a lock, or giving `release_claim!`, which no app code calls, a caller
- A methods list for `Claim` or `Card`

## Comments

Decided: the ticket closes in triage as `done`, as tickets 122, 58, 66, 82, 91 and 97 did, because it is a records edit and a build session would spend itself on prose. Instead of: a ready-for-agent brief.

Decided: the spec is reworded to match the code, and the code is not changed, because the request asks for a true lead line and the unlocked methods are only ever called inside a lock (or by specs). Instead of: adding locks and nil returns to `release_claim!`, `cancel_no_set!` and `resolve_no_set!`.

Decided: the repeat-vote and repeat-join returns are described in the list rather than normalised to nil, because the votes' callers rely on the room being returned. Instead of: changing `vote_start!`, `vote_play_again!` and `join_no_set!` to return nil.

Decided: no spec conflict with spec changes since deploy-20261203-2026 or open tickets, because the only open tickets are 125 and 126, which touch the ended screens, not §4 Game methods. Instead of: blocking on either.

Decided: Priority low, Feature "Game options" (122's, the ticket it came from), Model and Security empty, because no user notices a records fix. Instead of: normal.
