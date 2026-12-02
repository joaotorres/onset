# 105: The SET! call announcement takes the caller's color

Status: needs-triage
Kind: visual
Design gap: yes
Blocked by:
Priority: high
Feature:
Model:
Effort:
Changelog:

## Request

When a player calls SET!, show the announcement with the player's color.

## Comments

Decided: Priority high, the owner asked for 104 and 105 first (2026-12-02). Triage keeps it. Instead of: priority set by triage.

Design gap: SPEC §10's meaning table gives yellow to "a claim in progress" (the big screen's Claiming band, scoreboard entries, the claim bar), and §8 Big screen and §8 Player screen state 4 draw the call in yellow, so the request contradicts the spec until it says which places leave yellow and how much of each takes the caller's color. Triage settles each in SPEC (§8 Big screen Announcement band, §8 Player screen state 4, §10 meaning table) before the design pass.

**Which places show the call in the caller's color.** The call is announced on the big screen's Claiming band ("Alex is calling SET!") and on every other player's screen (status panel "Alex is calling SET!", the disabled SET!'s yellow ring); the caller's row on both scoreboards turns solid yellow.

**1.** The big screen's band and the other players' status panel, scoreboards keep yellow (recommended: they are the two announcements, and yellow stays the one sign of whose row is claiming)

**2.** The big screen's band only

**3.** The band, the status panel and the claimer's scoreboard row on both screens

**How much of the announcement takes the color.** The player colors include a yellow, a light green and a light teal, so a tint and text in the caller's color would need shades that read in both themes, which the design pass picks.

**4.** The panel's ring, tint, countdown and name take the caller's color, the other words stay in the neutral text colors (recommended: reads as the caller's announcement at a glance)

**5.** Only the ring and the name take it, the panel keeps its yellow tint

**The caller's own "Your SET!" bar.** It is yellow today, with the ring and n/3 count.

**6.** Stays yellow (recommended: it is the player's own state, not an announcement to others)

**7.** Takes the player's own color too
