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
