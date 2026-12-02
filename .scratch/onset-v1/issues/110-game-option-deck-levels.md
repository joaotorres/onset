# 110: Game option: show the deck as three levels instead of a card count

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

Game option: hide the number of cards left in the deck and show one of three deck levels instead, so players only know roughly whether the game is at the beginning, middle or end, as with a real deck on the table.

Raised by the owner while shaping 109 (hide scores), as a game option of its own.

## Comments

Decided: the option is chosen when the room is created, beside the standard or quick Game mode choice, and holds for the room, as for 109, because Game mode is the room's one game option today and is chosen there. Instead of: a per-screen setting in the settings menu.

Design gap: SPEC has no deck-levels option (§4 Game holds `mode` alone, §8 Landing has the Standard and First to 5 toggle only), and no sentence says where the three levels start and end, what they are called or where they replace the count. The count shows today as "N cards left in the deck" top right on the big screen (§8 Big screen, Playing) and under the board on every player screen (§8 Player screen, Deck). Triage settles each in SPEC (§4 Game, §5 Routes, §8 Landing, §8 Big screen, §8 Player screen) before the design pass.

**Where the levels start and end.** The deck holds 69 cards after the first deal of 12. The game ends when it empties (§2 Round flow, Game end).

**1.** Equal thirds of those 69: beginning is 47 to 69 cards left, middle 24 to 46, end 0 to 23 (recommended: simple, and the end level covers the last stretch before the game ends)

**2.** Other cut-offs, which triage names

**What it says.** The words are what players read at the table.

**3.** "Deck: beginning", "Deck: middle" and "Deck: end", with a three-step marker beside the words (recommended: plain words keep it readable at 2 m and for a screen reader, the marker gives the glance)

**4.** The marker alone, with an accessible name

**Where it replaces the count.** The big screen's top-right line and every player screen's deck line.

**5.** Both, in every layout, nowhere showing the number while the option is on (recommended: one number anywhere gives the count away)

**6.** The big screen only

**Together with the other options.** It would sit beside Hide scores (109) and the mode toggle on the landing, each off by default.

**7.** Independent of the mode and of Hide scores, any mix allowed (recommended)

**8.** Not with First to 5

**Telling the players.** The waiting screens could say the deck is shown as levels.

**9.** The waiting screens say "The deck shows as beginning, middle or end", nothing extra while playing (recommended: the line itself is the explanation once play starts)

**10.** No mention before play
