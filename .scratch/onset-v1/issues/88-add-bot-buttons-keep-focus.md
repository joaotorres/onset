# 88: Add-bot buttons keep the keyboard focus after the room redraws

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Live sync
Model:
Effort:
Changelog: With a keyboard, the button you pressed keeps its focus when the screen updates, so adding three bots takes three presses of Enter.

## Request

Deferred from 68. On the big screen, the add-bot button a keyboard user pressed keeps the focus once the bot is added, so three bots take three presses and no walk back through the page. The add's own broadcast replaces `#room_tile`, and every join does too (`Game#broadcast_lobby_state`), and Turbo gives the focus back after a stream render only to an element with an `id`; the three buttons in `app/views/games/_add_bot.html.erb` have none, so the focus falls to the page and DESIGN v8's focused state is lost after one add. Give each button a stable `id`. The same holds for every control that sits in a region its own action replaces: the host's player screen add-bot row (ticket 70) and the remove control (ticket 48) get the same treatment by whichever is built last. Read from Turbo's source (`withPreservedFocus`), not seen in a browser: reproduce it in a system spec first, and close this as already covered if the focus stays.

Conflicts with: 48, 70

## Spec references

- SPEC.md, Shared: 7. Realtime > Hooks that must survive any markup change (Keyboard focus survives a redraw)
- SPEC.md, AI opponent > Adding a bot (Levels: three presses of Enter)
- docs/design-system.md v8: Components > Add-bot control (Focus), unchanged

## Scope

- **A stable `id` on every button, link and form field inside every hook root**, as SPEC §7 now asks, in every state each root renders:
  - Big screen: `#room_tile` (the three add-bot buttons, `games/_add_bot`), `#board` waiting (Join from this computer, and `#start_button`'s Start game) and ended (Play again), and anything focusable in `#scoreboard` and `#announcement`
  - Player screen: `#controller_status` in every state: the How to play link, I'm ready, the invite (Copy/Share link, Show QR, Show on a big screen, the QR sheet's Done), SET! in each state that renders it, No Set, I agree, There's a Set, End game, Submit, the board strip's card buttons (tap and select), Play again
  - The host's add-bot row (ticket 70) and the remove controls (ticket 48), if either is built when this one is
- Ids are unique on the page and the same on every render of a control, named for what it does (`add_bot_easy`, `ready_button`; a card by its card id, prefixed so it cannot meet an id inside a card's SVG). A control that plays one role across states keeps one id (SET! idle, in the No Set countdown and locked out; No Set and the End game vote in the pill slot each their own). They must not reuse a hook id
- Ids only: no class, markup order, copy or behaviour changes
- Must not touch: the broadcasts and what they replace (`Game#broadcast_lobby_state`, `#broadcast_game_state`, ticket 89's bot skip), `app/javascript/stream_versions.js`, the QR sheet closing on a room update (§8 Player screen, Waiting), the settings menu (outside every hook root)

## Acceptance criteria

- On the big screen, with the host cookie and keyboard focus on "Add Easy bot", Enter adds "Easy bot" and the focus is still on "Add Easy bot"; two more presses of Enter add "Easy bot 2" and "Easy bot 3" with no other key
- With focus on "Add Medium bot", a person joining from another browser leaves the focus on it
- With focus on Start game, a ready vote or a join leaves the focus on it
- On a player screen with focus on I'm ready, another player joining leaves the focus on it
- On a player screen in play with focus on SET!, a redraw that keeps SET! enabled (another player calls No Set, and SET! stays to cancel it) leaves the focus on it, idle SET! and No Set countdown SET! sharing one id
- In every state each hook root renders, on both screens, every button, link and form field inside it carries a non-empty `id`, unique on the page, and the same `id` on a second render of the same state
- A control the redraw removes or disables loses the focus to the page, as before, with no error in the console
- Nothing looks different: no class or copy changes

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- System spec, big screen: focus "Add Easy bot", press Enter three times, check the three bots and that `document.activeElement` is "Add Easy bot" after each; then focus "Add Medium bot" and join a person from a second session. Run it before adding any id and show it fails
- System spec, player screen: focus I'm ready, join another player, check the focus; focus SET! in play, have another player call No Set, check the focus
- View or request spec over each hook root in each state (waiting, idle, someone claiming, claiming mine, No Set, locked out, deck empty, ended, both screens): every focusable element inside has an id, unique on the page and stable across two renders. This is what holds tickets 48 and 70 to the rule when they are built after this one
- Keep each new spec file under 8 s; put the system specs in a file of their own

## Out of scope

- Where the focus goes when a redraw removes the focused control: the remove control's case is ticket 48's (its `Design proposes` line), every other control keeps Turbo's behaviour
- `autofocus` on any control, or moving the focus after any action
- Closing or keeping the QR sheet across a room update
- The add-bot row and remove controls themselves, if not yet built (70, 48)

## Comments

Decided: file it on its own with `Conflicts with: 48, 70` (Both), because it asks the same focus treatment of controls those open tickets build, so triage settles which ticket carries each control. Instead of: merging it into 70 or 48, which would fold a deferral back into tickets it was left out of.

Decided: the fix covers every focusable control inside every hook root on both screens, not only the add-bot buttons, because the flaw is any redraw of a control without an `id`, and the request's own join case shows it reaches controls their own action does not redraw: Start game, I'm ready, the invite and SET! lose the focus the same way on every join, vote or claim. Instead of: the three add-bot buttons alone, leaving the same loss on every other control.

Decided: SPEC Shared: 7 Hooks gains "Keyboard focus survives a redraw" (every focusable control in a hook root carries a stable id; a control still there and enabled keeps the focus), and AI opponent > Adding a bot says three presses of Enter, because the rule is the screens' and not the add-bot control's alone. Instead of: a line in Adding a bot only.

Decided: `Conflicts with: 48, 70` settled with no blocker: this ticket gives an id to whichever of their controls is built when it is, and SPEC §7's rule with this ticket's id spec holds the later one to it, so whichever is built last carries it, as the request says. Instead of: blocking this ticket on 70 and 48, which would hold the built big screen fix behind 48's design pass and 70's security review.

Decided: when the redraw removes or disables the focused control, the focus falls to the page as Turbo leaves it, except where a control's own section says otherwise (ticket 48's remove control), because where it should go differs by control and the request asks only that a surviving control keep it. Instead of: a general fallback, such as the region's first control.

Decided: if the big screen system spec keeps the focus before any id is added, the build parks as `ready-for-human` with what it saw, since the §7 rule rests on Turbo's source and the request says to close the ticket as covered then. Instead of: adding the ids anyway.

Decided: the focus loss reproduced (system specs red, focus on body), so the build went ahead. Ids alone kept the focus through others' redraws, not through the button's own action: Turbo disables the submitting button for the request's length and Chrome drops the focus from a disabled button before the add's own broadcast lands. So `Turbo.config.forms.submitter = "aria-disabled"` (Turbo's built-in mode: clicks cancelled during the request, no double submit), written into SPEC §7 Hooks, because it is the only way the ticket's first criterion holds and no view styles a `disabled` submitter, so nothing looks different. Instead of: an add-bot controller that refocuses after the submit, which the ticket's Out of scope rules out.

Decided: ids are `add_bot_easy|medium|hard`, `join_here_link`, `start_game_button` (enabled and disabled), `play_again_button` (each screen), `how_to_play_link`, `ready_button`, `invite_link_button`, `show_qr_button`, `big_screen_link`, `qr_sheet_done_button`, `set_button` (idle, No Set countdown, someone else claiming, locked), `no_set_button` (enabled, disabled, blocked), `agree_no_set_button`, `refuse_no_set_button`, `end_game_button`, `submit_button`, and `board_card_<card id>` in tap and select modes alike; hidden inputs get none, being unfocusable. Instead of: separate ids per state of one control.
