# 138: Continue as NAME hides join-only refusals

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accounts
Model:
Effort:
Changelog: A room's join page no longer shows "This room is full" or other messages that only stop a new join above Continue as NAME, which still works.

## Request

Deferred from 133. on the join page, a logged-in player who already has a Player in the room sees join-refusal errors above **Continue as NAME**, which still works: "This room is full" shows for a full room (`app/views/players/new.html.erb` adds it before the Continue branch), though SPEC Claim profile says the cap does not apply to Continue. Every base error that only refuses a new join (the full room, and any other such message the page puts in that box) is left out when the page shows Continue; errors that apply to Continue too, such as the join rate limit's, stay. A request spec covers a full room with Continue.

## Spec references

- SPEC `## Accounts` > `### Claim profile`, "Joining again from another browser" (the page showing Continue shows none of the join-only refusals; its box shows only the join rate limit's wait)
- SPEC `## 8. Join page`, last sentences (over Continue the box shows only what refuses Continue too)
- SPEC `## Shared: 5. Routes`, Rate limits, Joining (one count for join and Continue)

## Scope

The join page's red base error box, when the page shows **Continue as NAME** in place of the form (the logged-in User already has a Player in the room). Every message that box can carry was checked:

- "This room is full", added by the page itself when every color is taken: join-only, left out over Continue
- "This game has already started.", the flash alert the join POST redirects with when the room is no longer waiting: join-only, left out over Continue (reached over Continue only when the User's other browser joins in the same moment)
- the new Player's base and `session_token` errors from a failed join: join-only, left out over Continue (today a join refused because the User already has a Player renders a fresh Player, so none reach it, but the rule holds for any added later)
- "Too many join attempts. Try again in a minute.", the join rate limit's, which counts Continue too: kept over Continue

With no Continue (a guest, or a User with no Player in the room) the box is unchanged: every message above shows as today, the full room's included. The join page's markup, the Continue block and the PlayersController actions otherwise stay as built. Do not touch the form branch's own errors or the disabled Join.

## Acceptance criteria

- A logged-in User with a Player in a full room (all 8 colors taken) who opens the join page from another browser sees **Continue as NAME** and no "This room is full", and no red base error box at all
- The same User whose Continue POST is over the join rate limit gets the join page back (429) with **Continue as NAME** and the box saying "Too many join attempts. Try again in a minute.", and no "This room is full" when the room is full
- Over Continue, a page carrying the "This game has already started." alert shows no box
- A guest opening the join page of a full room still sees "This room is full" in the box and **Join** disabled
- **Continue as NAME** in a full room still gives this browser the Player's `player_token` and opens its player screen

## Verification

`bin/test-all && bundle exec standardrb`

Write first, in the join page's claim profile request spec: the full room with Continue (no "This room is full", no `role="alert"` box), the rate-limited Continue in a full room (only the rate limit's message), and the guest in a full room (the message stays). Then change the page.

## Out of scope

- Anything about who may Continue or join: the cap, the late-join block and the one-player-per-account index stay as built
- The form branch's errors and the full room's disabled Join
- A live update of the join page as others join (SPEC Join page: it does not update live)
- DESIGN: hiding an existing box adds no component or state

## Comments

Decided: over Continue the base error box shows only the join rate limit's message and is absent otherwise; the full room, the started game and the failed join's own errors are left out, because SPEC Claim profile says the cap and the late-join block do not apply to Continue and Continue counts toward the join rate limit (§5). Instead of: removing only "This room is full" and keeping the other join refusals.

Decided: Priority normal, because Continue still works and only a misleading message shows, in a full room or a race. Instead of: high for broken built work.

Decided: no DESIGN change and no design pass, because the change only leaves an existing box out (Kind behavioural, section 4). Instead of: a design entry for the Continue state's errors.

Deferred (minor): SPEC Accounts, Claim profile, "Joining again from another browser", says the page showing Continue "shows none of the refusals that only stop a new join", but GLOSSARY.md's **Refusal** is the "There's a Set" answer to a No Set call, the only sense SPEC used before. Reword it to "none of the messages that only stop a new join", so "refusal" as a noun means only the No Set answer in SPEC. Filed as 142.
