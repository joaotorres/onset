# 123: A way back to the main screen once the game ends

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

Once the game ends, present an option to go to the main screen after the game, besides just "Play again".

## Comments

Design gap: SPEC says nothing about leaving a room once the game has ended. §8 Big screen (Ended) and §8 Player screen state 8 (Game over) give each only Play again, and no sentence says which screens get a way out, where it leads or what it does to the room. The drawing needs each settled in SPEC (§8 Big screen Ended, §8 Player screen state 8, §5 Routes if it is more than a link, §17 Custom events for the new action's event) before the design pass.

**Which screens get it.** Play again shows on the big screen's ended state (host only to press) and on every player screen's Game over.

**1.** Both: a plain link on each, shown to anyone, since leaving needs no host check (recommended: whoever finishes a game, on a phone or at the TV, has the same need)

**2.** The player screen only

**3.** The big screen only

**Where it leads and what it does to the room.** The request says "the main screen"; the product has no screen by that name, and the design canvas calls the landing (`/`) Main. Players who leave stay members of the room, and Play again waits only on active players, those seen in the last 30 seconds (§8 Player screen state 8), so a player who has left stops holding the vote after 30 seconds.

**4.** A link to the landing `/`, no request to the server and nothing changed in the room: the player stays in the standings and the host keeps the `host_game` cookie (recommended: smallest change, and the 30-second rule already lets the others restart without them)

**5.** A "Leave room" action that removes the player from the room, changing the standings and the Play again count; needs a new route, rate limit and rules for the host leaving

**How it opens.**

**6.** Same tab, no confirmation (recommended: the game is over so nothing is lost, and the host's "Use this screen as the big screen instead" link already opens in the same tab)

**7.** New tab, so the room stays open behind it, as "Join from this computer →" does
