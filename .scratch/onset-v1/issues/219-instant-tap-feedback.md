# 219: Instant visual feedback on tap, before the server answers

Status: needs-triage
Kind: visual
Design gap: yes
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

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
