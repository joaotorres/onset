# 217: Player waiting roster: drop the pointless green check, make the bot level control distinct and clickable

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

In the player screen's waiting roster, the green check beside a player looks pointless. The bot level control (bars) looks very much like the deck-progress icon in "The deck shows as beginning, middle or end", so make the two clearly different, and the bot level control does not look clickable, so make it read as a control.

From the user's screenshot of player-waiting on a wide window, same screen as 212 (roster one player per row, numbered).

## Comments

Design gap: SPEC requires the green check. §8 Player screen, state 1 Waiting, says "the roster with "you" and ✓ marks", "Bots sit in the roster with their bot mark and ✓" and, in the roster paragraph, each row ends with "the ✓ once ready"; AI opponent, Ready at once, says a bot's "✓ shows at once"; Hide scores, What stays, keeps "the ready marks". The ✓ is the one sign of which person has voted I'm ready, so the room sees who it waits for. The level control's look is the design pass's and needs no SPEC change: SPEC fixes the meter as "three rising bars with one, two or three filled" and leaves "Its look" to the design pass, and the deck marker's form is the design pass's too (Deck levels, What it says), so the design pass can tell them apart and make the meter read as a button.

**The ready check in the player roster.**

**1.** Gone on bots only: a bot is always ready, so its ✓ says nothing, while a person's ✓ still shows who has voted; SPEC's roster lines and AI opponent's Ready at once change to say bots carry no ✓ in the player roster (recommended: the check the user saw beside a bot is the one that never changes, and a person's check is what "waiting for n more" points to)

**2.** Gone on every row, the voted line "Ready ✓ · waiting for n more" alone telling how many are left, not who

**3.** Kept on every row, the design pass making it read as "ready" (the word beside it, or a quieter look) so its point shows
