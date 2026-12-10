# 199: Give a bot's name more room beside its level control

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 194. Give a bot's name more room beside its level control on the host's player screen roster (portrait, landscape and computer), where it truncates to one to three letters, for example by putting the bot mark inside the level control or dropping the ✓ on bot rows.

## Comments

Decided: design-brief 20261210-199 leaves lvl-wait-p8-dark, lvl-wait-l7-light, bot-remove-p8-dark, bot-remove-l7-light and bot-remove-c7-dark as drawn and draws three new boards: no commit since the 193-194 brief changed the waiting roster's code (last build 158), and the lvl boards are v20's design for ticket 198, not yet built; the code is the truth for the parts of the Waiting screen the brief does not touch. Instead of: redrawing them from the code first.

Decided: design-entry 199 takes v21 into docs/design-system.md, changing existing rules the brief offered (a level glyph whose accessible name stays the spec's, the row's parts packed tighter): v20's "the level shows twice ... in the control (Easy)" (the host's roster shows the level meter, the big screen keeps the word), v20's 6px roster part gap (now 4px portrait and landscape) and the computer's 10px gap (now 8px), the v10 remove control's roster left margins (portrait -6px and landscape -5px, now -4px), and the level control's landscape height (22px, now 24px); the host's player screen rows of the Level control sizes table are retired. Instead of: asking first, since the brief offered each of these.

Decided: design-entry 199 keeps the meter's empty bars under 3:1 against the page (about 2.4:1 to 2.7:1), as drawn: the filled bars carry the level at 9.9:1 or more, filled and empty differ by 4:1 or more, and the accessible name and the bot's name give the level in words. Instead of: darker empty bars, which would close the gap between filled and empty.

Decided: design-entry 199 found the canvas and the return in agreement: three boards added (name-wait-p8-dark, name-wait-l7-light, name-wait-c7-dark) and the note t199-name, nothing removed, moved or resized.

Design proposes: the level control on the host's roster shows the level as a three-bar meter, not the word, read as meeting SPEC, AI opponent, Changing a bot's level, "one button showing the bot's level, Easy, Medium or Hard" with "Its look comes from the design pass". If triage wants the spec to say so: "one button showing the bot's level, as a word on the big screen and as a three-bar meter (Easy 1, Medium 2, Hard 3) on the host's player screen, named by the level for assistive tech". The accessible name and `bot-level-<id>` are unchanged.

Design question: drop the ✓ on a bot's row on the host's roster, since a bot is always ready? It gives the name about 17px more (portrait about 82px), but SPEC §8 Player screen, Waiting gives the roster its ✓ marks and the v10 rule keeps the ✓ on every row, so it is a spec change. v21 draws the ✓ kept.
