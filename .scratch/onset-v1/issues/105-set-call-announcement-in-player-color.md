# 105: The SET! call announcement takes the caller's color

Status: needs-triage
Kind: visual
Blocked by:
Priority: high
Feature: Claiming a SET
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

Decided: the call's announcement takes the caller's color on the big screen's Claiming band and on every other player's screen, the status panel and the ring around the disabled SET! (SPEC §8 Big screen Announcement band, §8 Player screen state 4, §10 meaning table and Player colors), because they are the two places the room is told who is calling and the ring is the same countdown the panel shows. Instead of: the big screen's band only, or the band, the panel and the scoreboard rows. Both scoreboards keep solid yellow for the claiming row, so yellow stays the one sign of whose row is claiming, and the yellow row in the meaning table now names the scoreboard entries and the claimer's own bar.

Decided: the panel's tint, its ring and countdown, the seconds and the name take the caller's color, and the other words stay in the neutral text colors (SPEC §8 Big screen Announcement band), because the panel then reads as the caller's at a glance. Instead of: only the ring and the name, the tint staying yellow. The shades are the design pass's, one per player color and theme, so the name and the seconds hold the §10 text contrast on the tint for all 8 colors, light yellow, green and teal included.

Decided: a bot caller shows in its own color like a person, and a player color near a meaning color (red, green, purple) leaves the panel's meaning to its words, because every player has a color and the words say whether it is a call, a find or a miss (SPEC §8). Instead of: a bot's claim keeping yellow, or keeping the preset colors away from the meaning colors.

Decided: the caller's own "Your SET!" bar stays yellow, with its ring and n/3 count (SPEC §8 Player screen state 3, §10 Player colors), because it is the player's own state, not an announcement to others. Instead of: the bar taking the player's own color too.

Decided: no change to realtime (SPEC §7) or the data model: the band and the status panel already render from the claim's player, whose color is fixed for the room, and a pick broadcast never redraws them, because the color cannot change during a claim. Instead of: a new version field or stream.

Decided: briefed with 104 in one round (brief 20261202-104-105), on the same six boards, because both change what the room sees while one claim runs, on the same two screens; the existing claiming boards are left as drawn, as 104's `Decided:` line says. Instead of: a round of its own.

Decided: design entry v12 replaces these existing rules in docs/design-system.md, each one the request or the brief asked for: the tinted panels table's "Band, Claiming" and "Someone else claiming" rows, the countdown progress row's yellow entries, the bot mark's band name color in Claiming (was `yellow-400` dark and `yellow-800` light), the `_status_panel` someone-else-claiming variant, the "yellow-400" row of the quoted SPEC §10 meaning table and the quoted player colors line (both corrected to SPEC), and the v6 notes that gave light yellow panels a 500 border. No `done` or `deployed` screen is left breaking a new rule: the older claiming boards are left as drawn and the design system says the v12 boards win. Instead of: asking, since nothing went beyond the request.

Decided: SPEC §8 Player screen state 4 lists "its countdown ring" among what takes the caller's color. The design reads it as the SET! ring, the only countdown on that screen, and gives the status panel no ring of its own, because the panel has none today. Instead of: adding a second ring to the panel. Triage may reword that sentence of the spec.

Design question: the shades are checked on the 8 presets only; a pre-54 room's player may hold any hex (`Player#color` is checked on create only). A very light hex (near white) fails the dark tint's visibility and the light ring's 3:1, and a very dark one fails the dark ring's 3:1 on `gray-950`. Triage: decide whether the build clamps the lightness of an off-preset color before the formula, or leaves such a room as it is. The same hex draws the pick rings of ticket 104.
