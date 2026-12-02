# 104: Show a player's picks in real time, in their color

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

Show players' picks in real time, using the player's color.

## Comments

Decided: Priority high, the owner asked for 104 and 105 first (2026-12-02). Triage keeps it. Instead of: priority set by triage.

Design gap: SPEC §11 says the claimer's picks are private and broadcast nothing, and no sentence says who would see them live, on which screens, how a claimer's own screen changes or when they clear, so the screens cannot be drawn. Triage settles each in SPEC (§11, §7, §8 Big screen, §8 Player screen) before the design pass.

**Who sees a claimer's picks live.** Today only the claimer does (§11). Showing them to others means a broadcast on every tap.

**1.** The big screen and every other player screen show the claimer's picked cards on their boards in the claimer's color, from the first tap (recommended: the player screen stands alone without a big screen, so a room with none still sees them)

**2.** The big screen only, player screens keep the picks private

**The claimer's own screen.** It shows its picks today with the blue selected ring and the tray.

**3.** Unchanged, blue ring and tray (recommended: blue is the selected-card color everywhere, and the player's own color is shown to the others)

**4.** The picked ring takes the player's own color too

**When the picks clear, and a bot's.** The picks follow the claim: the claim ends (Set found, wrong, time's up) and the existing result banner and arrival outline take over. A bot submits all three cards at once after 2 seconds (AI opponent, How a bot plays), so it never picks one at a time.

**5.** Show a bot's three cards in its color for its 2 seconds, as a person's picks (recommended: a bot's claim shows on every screen as a person's)

**6.** Show picks only for people, a bot's claim shows only its ring
