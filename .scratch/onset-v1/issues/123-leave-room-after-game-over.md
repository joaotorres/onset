# 123: A way back to the main screen once the game ends

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Once the game ends, present an option to go to the main screen after the game, besides just "Play again".

## Comments

Design gap (settled): SPEC said nothing about leaving a room once the game has ended. Now settled in SPEC (Leaving after the game; §8 Big screen Ended; §8 Player screen state 8; §17 Custom events). No route change: it is a link.

Decided: the link shows on both the big screen's Ended state and every player screen's Game over, to anyone, because whoever finishes a game on a phone or at the TV has the same need and leaving needs no host check. Instead of: the player screen only, or the big screen only.

Decided: it is a link to the landing `/` with no request to the server and nothing changed in the room, so the player stays in the standings and the host keeps the `host_game` cookie, because it is the smallest change and the 30-second rule already lets the others restart without a player who has gone. Instead of: a "Leave room" action that removes the player, which needs a new route, rate limit and rules for the host leaving.

Decided: it opens in the same tab with no confirmation, because the game is over so nothing is lost and the host's "Use this screen as the big screen instead" link does the same. Instead of: a new tab, as "Join from this computer" does.

Decided: the label is "Back to the main screen", the request's own words, and the main screen is the landing; a text link quieter than Play again, its look and place left to the design pass. Instead of: "Leave room", which would suggest the player is removed.

Decided: the new action gets a `main_screen_opened` event with `screen` (`big_screen` or `player`), sent with `{ beacon: true }` since the page navigates away, because CLAUDE.md gives every new user-facing action a `jtTrack` event. Instead of: no event.

Decided: brief 20261203-123 draws five new boards (big screen Ended at 1920×1080 dark and at 1280×720 light with 8 players and a wrapped headline, and the player screen's Game over in portrait dark, landscape light and computer dark) and leaves the existing ended and game over boards (`d-big-ended`, `l-big-ended`, `bot-big-ended-dark`, `GameOver`, `s-gameover-p-dark`, `gameover-*`, `l-gameover-*`, `bot-gameover-p-light`) as they are, because the changes since they were drawn (tickets 72, 73 fit sizes, 108, 109, 110) sit in parts the link does not touch and the new boards are drawn from the code's sizes, which the brief states. Instead of: redrawing those boards, two of which are `exploring`.

Decided: one big screen Ended board stands for every big screen, host or not, because the built Ended state draws Play again on every big screen and the server refuses a non-host's press (SPEC §5, 403), so the link's place does not depend on the host. Instead of: a second board for a big screen without Play again.
