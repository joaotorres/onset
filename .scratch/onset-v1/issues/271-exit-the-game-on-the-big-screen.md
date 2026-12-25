# 271: Exit the current game from the big screen and go back to the initial screen

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

On the "big screen" there should be a way to exit the current game and go back to the "initial screen".

What exists today, checked at filing: the big screen (`/games/:code`) links to the landing only once the game has ended (**Back to the main screen**, SPEC.md, Leaving after the game), with nothing while the room waits or plays. The TV screen (`/tv/:code`) has no link or control in any state (SPEC.md, TV screen, What it shows), so nothing on it leads back to its start page, `/tv`.

Left to triage: the request does not say whether it means the big screen, the TV screen or both, nor what exiting does to the room for the people still in it.

## Comments

Design gap: SPEC gives a way out of a room only once the game has ended (Leaving after the game), and only on the big screen and the player screens. No sentence decides a way out while the room waits or plays, and one forbids any on the TV screen ("There is no control and no link on the room's screen", TV screen, What it shows, which also names **Back to the main screen** among what it lacks). Known from SPEC, so not asked: leaving after the game changes nothing in the room and any browser may do it; a room nobody touches is deleted after 24 hours (§12); the TV reopens a room by its code on `/tv`; the big screen has one address, `/games/:code`, and the player screen links to it only while waiting (**Show on a big screen →**). What is left, for triage:

**Which screen.** The Request says "big screen" and "initial screen", and the app has two shared screens: the big screen (`/games/:code`) and the TV screen (`/tv/:code`).

**1.** Both, each going back to where it starts: the big screen to the landing (`/`), the TV screen to its start page (`/tv`), where a new room is one press away (recommended). Neither has a way out during a game today, and a TV showing a room has none at all.

**2.** Only the TV screen, back to `/tv`. A laptop showing the big screen keeps its link for the game over screen alone.

**3.** Only the big screen, back to the landing. A TV still needs its browser's own controls to leave a room.

**What exiting does to the room.** People may still be playing on their own screens.

**4.** Nothing: only this screen leaves. The players carry on, and the room can be opened on the screen again (recommended). It is what the link after the game does, and it needs no host check, so anyone at the screen can use it, a TV included, which is never the host.

**5.** It ends the game for everyone. Only the host could be allowed to, so the TV could not offer it, and the players would need to be told why their game stopped.

**When it shows.**

**6.** In every state: waiting, playing and ended, always in the same place (recommended). On the big screen's ended state the link under Play again already does this, so that one stays and no second one shows.

**7.** While waiting and ended only. Nothing is added beside a running game, but a game people walked away from keeps the screen until its address is changed by hand.

**A confirm step.** A stray press during a game would take the shared screen away from the table.

**8.** None, given 4: the game is untouched, and the room comes back with the browser's Back, or with its code on the TV (recommended).

**9.** A confirm while playing only, such as "Leave this room?" with Leave and Stay. One more press each time, and on the TV one more thing to work with a remote. With 5, a confirm is needed in any case.

**Its words.**

**10.** The big screen keeps **Back to the main screen**, the words it already uses after the game, and the TV screen says **Back to the start page**, since it leads to `/tv` and not to the landing (recommended).

**11.** The same words on both, **Exit the game**: closer to the Request, but it reads as if the game stops, which 4 does not do.

**The TV remote's focus**, if the TV screen gets it. It would be the only control on that screen.

**12.** The page opens with nothing focused; the first press of an arrow or Tab reaches the link and shows its focus ring, and it keeps the focus when the room updates (recommended). An OK pressed by accident does nothing.

**13.** The link has the focus from the start: one press leaves, by accident too, and its ring shows on the screen for the whole game.

To write into SPEC with the answers, not asked: TV screen, What it shows (no control and no link) and the glossary's TV screen ("the room it then shows has no controls"), if the TV gets it; Leaving after the game ("Once a room has ended"), its Where and its How it opens ("since the game is over and nothing is lost"); §8 Big screen's Fit and Small windows, which must hold with the link in the states it is added to; and §17's `main_screen_opened`, whose `screen` means a game over screen today, the TV screen sending no telemetry.

Gap settled in triage, 2026-12-25: SPEC gains a new section, Leaving a shared screen; §5, §8 Big screen (The way out, Fit, Small windows), TV screen (What it shows, Size), Leaving after the game, §17 and the glossary follow. No brief yet: the ticket waits for its design pass.

Decided for you: both shared screens get a way out, the big screen to the landing and the TV screen to its start page, `/tv`, because neither has one during a game and a new room is one press away from each. Instead of: only one of the two.

Decided for you: leaving changes nothing in the room, only this screen goes and the players carry on, because the link after the game works so and it needs no host check, so the TV can have it too. Instead of: ending the game for everyone, by the host only.

Decided for you: the way out shows while waiting, while playing and once ended, because a game people walked away from would otherwise keep the screen; on the big screen the link under Play again stays the ended state's only one. Instead of: only while waiting and ended.

Decided for you: no confirm step, because nothing is lost and Back, or the room's code on the TV, brings the room back. Instead of: "Leave this room?" while playing.

Decided for you: the big screen says **Back to the main screen**, as after the game, and the TV screen **Back to the start page**, because "exit the game" would read as if the game stops. Instead of: **Exit the game** on both.

Decided for you: the TV's room page opens with nothing focused and the first arrow or Tab reaches the link, because an OK pressed by accident then does nothing. Instead of: the link focused from the start.

Decided: `tv.js` moves the focus to the link on the first arrow press, because a page with nothing focused may give a remote's arrows nowhere to go. Instead of: leaving it to each TV's browser.

Decided: `main_screen_opened` gains `status` (`waiting`, `playing` or `ended`), because `screen` alone no longer says the game was over. Instead of: a new event. The TV screen still sends none.

Decided: the built big screen and TV boards (`win-big-wait720-dark`, `cog-big-*`, `cog-small-*`, `tv-wait-720-dark`, `tv-play-*`, `tv-ended-1080-dark`) stay as they are and six new boards draw the link, because what changed since (258's hero text, 262's TV card corners, 268's TV start page) sits in parts the link does not touch, where the code is the truth. Instead of: redrawing them from the code first.

Design entry, 2026-12-25: v32 (`docs/design-system.md`, Shared: Rules added in v32). The return proposes no behaviour and leaves no question open.

Decided: on the big screen's landscape small windows (L1, L2, L3) the room tile sits under the settings button at the column's whole width while playing, because the link takes the place beside the button and keeps it from waiting to playing. It changes v25's rule; once ended the tile stays beside the button. Instead of: the tile beside the button at 180, 224 and 256px.

Decided: L2 windows under 520px tall take L1's scoreboard rows (24px, 2px apart) in every state, because the tile under the button would push 8 players off the bottom of a window such as 932×430 while playing, by about 66px, as ticket 259 reports for waiting. By the built sizes the column is then 366px of the 380px a 420px window has. It covers 259's waiting room too, so once this is built 259 has only its check left. Instead of: L2's 36px rows, which the drawing checked at 1280×600 only.

Decided: the TV screen's status row holds the link at its left end in every state, the message follows it 3.2vh on, and "This screen needs JavaScript to update." is 2.2vh, because that row is the one place that moves nothing. It changes v30's rule for waiting, playing and ended. Instead of: the message at the left end, 2.7vh.

Decided: the TV room's link takes the `tv-focus` ring, because the 2px outline is too thin from across a room. It changes v30's "on the code form only". Instead of: the 2px `blue-500` outline.

Decided: the room tile keeps the address and the deck line stays right-aligned, because the two `leave-small-*` boards draw a "Host:" line and a left-aligned deck line by mistake, not as a change the return lists. Instead of: following those boards there.

Design conflicts with TV screen, How it updates: SPEC puts "Reconnecting…" "at the top left in a row of its own"; in v32 the link holds the left end of that row and the message follows it. Where it sits only: it still covers nothing and moves nothing. Triage rewords SPEC to "after the link, in the status row".
