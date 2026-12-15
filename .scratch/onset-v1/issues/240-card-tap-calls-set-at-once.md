# 240: A card tap calls Set at once

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Claiming a SET
Model:
Effort:
Changelog: Tapping a card during a No Set countdown now calls SET! as the SET! button does, and a card tap that fails for lack of connection no longer blocks the next one.

## Request

Clicking a card instead of calling "Set" should make sure it triggers "calling Set" right away. It was observed that a player clicked a card but then another player clicked "Set" and the turn went to the player that clicked "Set" afterwards.

## Spec references

- SPEC `## Shared: 2. Game Rules` > Round flow, item 5: SET! during the countdown, by SET! or by a card tap
- SPEC `## Shared: 7. Realtime: Action Cable + Turbo Streams` > Hooks that must survive any markup change: the idle board line, now the idle board and the No Set countdown's, with `turbo:submit-end->card-tap#ended`
- SPEC `## Shared: 8. Views & UX` > Tap feedback: Pressed and Pending name the No Set countdown's cards
- SPEC `## 8. Player screen`: the Board bullet under "Shared by all three during play", state 2 Idle (a card tap is the same request as SET!, and a failed tap gives the board back), state 5 No Set countdown (a card tap calls SET!, read-only only while locked out)

## Scope

Where the flaw lives. A card tap and SET! already send the same request (`POST /games/:code/claims` through Turbo, same params, same `ClaimsController#create` and `Game#try_claim!`), so the server orders them alike. The two places a card tap does not call SET! where SET! would:

1. **The No Set countdown.** `app/views/players/_controller_status.html.erb`, the `game.no_set_active?` branch, renders `players/controller/board_strip` read-only, while its SET! button calls the claim (and so cancels the call). Render it with `mode: :tap` when the player is not locked out (the branch's own `locked`), read-only when locked out, as now
2. **A failed tap.** `app/javascript/controllers/card_tap_controller.js` latches `tapped` on the first tap and clears it only on `connect` (a redraw). When the claim request fails (no connection, `429`: no redraw follows), every later card tap is cancelled while SET! is given back. Clear the latch and `pendingCardId` when the form's submission ends unsuccessfully (`turbo:submit-end` with `detail.success` false), through `turbo:submit-end->card-tap#ended` on the claim form, as SPEC §7's idle board line now lists. A successful end (`204`) keeps the latch: its broadcast redraws the screen

Must not touch: `Game`, `Claim`, `ClaimsController`, the claim race order or `near_tie` logging (§6), the big screen, the found Set showing's frozen board, the board in someone else claiming and locked out (stay read-only), `docs/design-system.md` (the card pressed ring and pending pulse apply to the new tappable board as on idle, through the same `card-press` class the tap mode already renders).

## Acceptance criteria

1. During a No Set countdown, a player not locked out gets the tappable board: each card a submit button with `data-card-id` and `click->card-tap#tap` inside a form posting to `game_claims_path`, the `card-press` class on each card, the `board_card_N` ids kept. The No Set caller and a player who agreed get it too
2. During a No Set countdown, a locked-out player's board stays read-only (no card buttons, no claim form around the cards)
3. In a browser, tapping a card during a No Set countdown cancels the call (the No Set panel leaves every screen) and opens this player's claim with that card picked (1/3, `aria-pressed="true"`)
4. When a card tap's claim request fails (the browser offline), the next card tap sends the claim again and, back online, the claim opens with that second card picked
5. Idle, locked out, someone else claiming and the found Set showing render as before (existing specs stay green, but for the No Set read-only example criterion 1 replaces)

## Verification

```
bin/test-all && bundle exec standardrb
```

Tests first:

- `spec/requests/players/controller_spec.rb`: turn "keeps the board read-only during a No Set countdown" into criterion 1 (the caller's and an agreeing player's views too) and add criterion 2 (lock the player, then `call_no_set!` by another)
- A new `spec/system/tap_card_claim/no_set_spec.rb` for criterion 3, as the other `tap_card_claim` specs drive a tap
- A system spec for criterion 4, in the same folder: take the browser offline with Selenium Chrome's `driver.browser.network_conditions = {offline: true, latency: 0, throughput: 0}`, tap a card, restore the network, tap another card. If the offline toggle does not reach the page's fetch, make the request fail another way the spec controls, and say which in the Changelog

## Out of scope

- Changing who wins a close race: claims stay first to reach the server (§6), and §14 Claim fairness decides from the `near_tie` lines whether that changes (pointerdown, claims over the WebSocket, lag compensation)
- Card taps during the found Set showing, someone else's claim or a lockout
- A card tap on the big screen
- Any new look for the tappable countdown board: it takes the idle board's
- A confirm step or undo for a stray tap during a countdown (the accepted risk of state 2 holds)

## Comments

Decided: the flaw is in the client, not the race order, because a card tap and SET! already send the same `POST /games/:code/claims` with the same params, so the server orders them alike; the two gaps are the read-only board during a No Set countdown (where SET! works) and the tap latch that stays shut after a failed request. Instead of: a server or transport change for card taps.
Decided: a card tap during a No Set countdown calls SET!, cancelling the call as SET! does, for every player who may call SET! (the caller and those who agreed included), because the request asks a card tap to call SET! at once and §8 already gives SET! there; ticket 06 left the countdown out only because its request said idle. Instead of: keeping the countdown's board read-only.
Decided: a card tap whose request fails gives the board back for the next tap, because SET! is given back after a failed request (§8 Tap feedback) and a card tap must not be weaker than SET!. Instead of: waiting for the next redraw.
Decided: the arrival order stays first to reach the server, and §14 Claim fairness remains where a network-speed difference is weighed from the production `near_tie` lines, because a single sighting cannot tell a lost network race from the countdown gap, and the options there each cost play elsewhere. Instead of: claiming on pointerdown or lag compensation here.
Decided: the countdown's tappable cards take the idle board's card pressed ring and pending pulse with no DESIGN change, because Kind stays behavioural: the same component under a new condition. Instead of: a design pass for the countdown board.
Decided: Priority high, because a tap that silently does nothing costs a player a claim in real play. Instead of: normal.
