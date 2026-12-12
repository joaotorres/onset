# 219: Instant visual feedback on tap, before the server answers

Status: split
Kind: visual
Blocked by:
Priority: normal
Feature: Tap feedback
Model:
Effort:
Changelog:
Split: yes

## Request

Make the app feel more responsive: a tap or click gives visual feedback locally at once, before the request reaches the server.

Proposed in conversation, for triage to settle:

- Pressed state on every tappable control (CSS `active:`), not only the few that have it today
- A shared pending state while a form submits: Turbo already sets `aria-busy` on the form and disables the submitter, unused today; style it once (dimmed button, small spinner, `data-turbo-submits-with` label where useful), shown only after about 100 ms so fast answers do not flicker
- Optimistic updates only where the outcome is certain: "I'm ready" and the bot level cycle, maybe add bot; the server's broadcast confirms or reverts. Set claims stay server-decided (who was first is the server's call)

## Comments

Design gap: SPEC decides none of the three looks the request proposes, and two of them meet rules already written. §7, Actions answer 204, says the broadcast updates every screen "including the one that acted", and §7, Why this works, makes the server the single source of truth; §7, Keyboard focus survives a redraw, already marks a submitting button `aria-disabled` while its request is out, with no look of its own; §8 Player screen, state 3, gives Submit its own "Submitted" freeze; and the design system's add-bot, remove and level controls say "Pressed or pending: none. The action answers 204 and the broadcast adds the bot". No standards topic covers tap feedback. The design pass needs these settled in SPEC before it can draw the looks:

**What shows its result before the server answers.** Today nothing on any screen changes until the broadcast arrives, usually well under a second.

**1.** Nothing: every tap gets the instant pressed look and, while its request is out, the pending look (below), but what it changes (the ready ✓, a bot's level, a new bot) still waits for the broadcast, so the server stays the one source of truth and a refused tap never shows a state that then jumps back (recommended: the pressed and pending looks already answer the tap at once; a later ticket can make one control optimistic if it still feels slow)

**2.** I'm ready and a bot's level control show their new state at once (the ✓ or "Ready ✓ · waiting for n more", the next level), the broadcast confirming it; a refused or ignored tap (429, a stale page) leaves the screen showing the new state until the next broadcast redraws it as the server holds it

**3.** As 2, and adding a bot also shows its row or pill at once, before the server has picked its name and color

**Which controls get a pressed look.** A pressed look is the instant change while a finger or the mouse is down.

**4.** Every control the app renders, on every page and both game screens: buttons, links styled as buttons, the cards on the board, the settings menu's options and the landing's toggles and checkboxes; plain text links keep their hover and focus looks only (recommended: what the request asks, one rule everywhere)

**5.** Only the game screens' controls, the player screen and the big screen; the landing, the join page, How to play and the account pages keep their looks as built

**The pending look while a request is out.** Which taps show it, when it starts and when it ends.

**6.** Every form submit and every game-screen action (SET!, No Set, I agree, There's a Set, I'm ready, Play again, Start game, the bot controls, Join, Start a game, the login and account forms) shows it on the tapped control once its request has been out 100 ms, so a fast answer shows nothing; it ends when the request answers, the broadcast normally landing with it, so an ignored `204` leaves nothing stuck; Submit keeps its own "Submitted" look; a request that fails gives the control back at rest (recommended: the request's own proposal, and the end at the answer keeps an ignored tap from hanging)

**7.** As 6, but at once, with no 100 ms wait: every tap flickers the pending look even when the answer is quick

**8.** Only the page forms (Start a game, Join, the login steps, Save, Delete account), whose answer is a new page; the game screens' actions, which answer `204` in a few ms, get the pressed look only

Answered by the owner: 1, 4, 6.

Gap settled in SPEC §8 Views & UX (Shared), Tap feedback, a new part with a history line, and pointed to from §7, Actions answer 204, broadcasts update the screen, §7, Hooks, Keyboard focus survives a redraw, and §8 Player screen, state 3 (Submit's "Submitted" stays its own look); GLOSSARY.md gains Pressed look and Pending look. Checked against the spec changes since deploy-20261212-1515 (212's roster, 213's on-screen QR, 214's top row, 215's big screen settings button, 216's Waiting header, 217's roster marks: none touches how a control answers a tap) and the open tickets' requests (180 and 218 resize the add-bot buttons, no look of a tap; none conflicts). Today Turbo marks a submitting button `aria-disabled` (`app/javascript/application.js`) and nothing styles it; a few views carry `active:` classes of their own. Next: the design pass draws the pressed and pending looks, replacing the design system's "Pressed or pending: none" on the add-bot, remove and level controls (Components, the bot controls).

Decided: nothing shows its result before the server answers, every tap getting the pressed look and, while its request is out, the pending look, because the owner chose option 1. Instead of: I'm ready and a bot's level control showing their new state at once (2), or those and a new bot's row (3).

Decided: every control the app renders gets the pressed look, plain text links keeping hover and focus only, because the owner chose option 4. Instead of: the game screens only (5).

Decided: every form submit and game-screen action shows the pending look after its request has been out 100 ms, ending when the request answers, Submit keeping its "Submitted" look and a failed request giving the control back at rest, because the owner chose option 6. Instead of: at once with no wait (7), or the page forms only (8).

Decided: the board's cards get the pressed look only where a tap on them does something (idle, and the claimer's own claim), on the card's wrapper, a tap on an idle card also taking SET!'s pending look, and a disabled control gets no pressed look, because §10 Component never restyles a card, a read-only card or a disabled control is no control to press, and an idle card's tap sends SET!'s request. Instead of: every card on every board, or a pressed look on disabled controls.

Decided: a claim's picks, the settings menu's picks and Copy link get no pending look, because each already shows its result at once and sends no form. Instead of: a pending look on each pick request.

Decided: a redraw that replaces a pending control ends its pending look, the new control at rest, because the redraw is the server's answer arriving. Instead of: carrying the pending look across a redraw.

Decided: brief 20261212-215-219 draws the two looks as a reference sheet in dark and in light (tap-sheet-dark, tap-sheet-light), every control family at rest, pressed, pending and disabled at its built sizes, and changes no existing board, because the looks are one rule per family across every screen and a redraw of each screen would take dozens of boards. Instead of: redrawing each screen with the looks on it.

Decided: brief 20261212-215-219 reads SPEC AI opponent's "the control does not change while the add is on its way" as no bot showing before the broadcast, the add-bot control taking the pending look meanwhile, because Tap feedback, the owner's newer decision, names the add-bot control among the pending ones. Instead of: holding 219 as a spec gap for that wording; triage may align the sentence.

Decided: design entry v25 (return 20261212-215-219) retires `active:scale-95` and the rules that gave controls no pressed or pending look: Shared: Rules added in v16 (the form page buttons' "no submitting look"), Components > Add-bot control ("Pressed or pending: none"), Remove control and Level control with its roster variant ("Pressed, pending ... none") and Form page shell, Primary button ("No submitting look"), because ticket 219's request and SPEC §8 Views & UX, Tap feedback give every enabled control a pressed look and every action a pending look. Instead of: keeping the old "none" lines beside the new looks.

Decided: SET! takes the pressed look as well as the pending look, both `blue-700` with its glow and ring kept, because SPEC Tap feedback gives every button a pressed look and the return, which drew SET! "pending only, its own press look not part of 219", also removes `active:scale-95`, SET!'s only press look, so it would have none. Instead of: SET! with no pressed look, as the tap sheets draw it.

Decided: the design system gives the pending look's end as SPEC Tap feedback does (the request's answer, the next page or the page back with its error, a redraw replacing the control, a failure giving it back at rest), not the return's "it ends when the page updates (Turbo stream or navigation)", because that wording would hold the look past an ignored `204` that brings no broadcast, which SPEC and the owner's answer 6 rule out; when the look ends is behaviour, not the design pass's. Instead of: writing the return's wording into the design system.

Triage: design pass v25 (7fc2a55) covers this ticket, committed after it was filed, with no Design proposes, conflicts or questions left. Checked against the spec changes since deploy-20261212-1515 (212 to 218, and 219's own Tap feedback) and the open tickets' requests: 212 to 218 restyle controls this one gives pressed and pending looks, without contradicting it, so the first child waits for them. SPEC AI opponent's two "does not change while ... on its way" sentences aligned with Tap feedback.

Decided: SPEC AI opponent, Adding a bot (Levels) and Changing a bot's level (The control) now read that no bot or new level shows while the request is on its way, the tapped control taking the pending look meanwhile, because the old "the control does not change" contradicted Tap feedback, the owner's newer decision. Instead of: leaving the two sentences as they read.

Decided: split into three tickets, published without a review of the breakdown, because the pressed look on some forty controls in about twenty views in two themes, a shared pending mechanism with its timing and every way it ends, and the cards' ring and pulse, each with system specs held under 8 s, would not fit one fresh session; 220 builds the pressed look on every control through one `pressed:` variant, 221 the pending look on every form submit and game-screen action on top of it, 222 the board cards' pressed ring and pending pulse. Instead of: one ticket, or a ticket per screen.

Split into 220, 221, 222.
