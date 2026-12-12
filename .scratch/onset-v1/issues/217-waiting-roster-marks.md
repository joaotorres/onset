# 217: Player waiting roster: drop the pointless green check, make the bot level control distinct and clickable

Status: needs-triage
Kind: visual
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

Answered by the owner: 1.

Gap settled in SPEC §8 Player screen, state 1 Waiting (the Bots sentence and the roster paragraph, with a history line) and AI opponent, Adding a bot, Ready at once; Hide scores, What stays ("the ready marks") still holds, people's ✓ staying. Checked against the spec changes since deploy-20261212-1515 (212's roster, 213's on-screen QR, 214's top row, 215's big screen settings button and 216's Waiting header: 212's roster paragraph is the one edited here, and its one player per row stands) and the open tickets' requests (212 to 216 and 218: none touches the ready mark). The player roster's ✓ lives in one partial, `app/views/players/controller/_roster.html.erb`; the big screen's pills draw theirs in `app/views/games/_board.html.erb`, out of this request. Next: the design pass drops the ✓ from bot rows on the player Waiting boards and tells the level meter apart from the deck-progress mark, making it read as a control.

Decided: on the player screen's waiting roster a bot's row has no ✓ while a person's row keeps it once they vote, because the owner chose option 1. Instead of: dropping the ✓ on every row, or keeping it on every row with a clearer look.

Decided: the big screen's waiting pills keep a bot's ✓, because the request and the answer name the player roster, and the big screen's pill fit rules (§8 Big screen, Fit and Small windows) are sized around the bot's ✓. Instead of: dropping it there too.

Decided: design-entry v23 changes the v8, v10 and v20 bot row order on the player roster (no ✓; the level control takes the row's `margin-left: auto`, Components > Remove control, players/controller/_roster) and replaces the v21 level meter box (square, strong border, no fill at rest, 24×24 and 32×32) with a button in the raised bordered style holding the meter and a cycle arrow, 40×24 and 52×32 (Components > Level control, Roster variant), as the request asked. Instead of: asking first, since the request and the owner's answer asked for it.

Decided: the big screen's small-window pills (v22, P1 and L1) keep the v21 meter box, unchanged, because the request names the player roster and the brief left the big screen out. Instead of: carrying the new button look to the big screen pills.
