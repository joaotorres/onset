# 271: Exit the current game from the big screen and go back to the initial screen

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
