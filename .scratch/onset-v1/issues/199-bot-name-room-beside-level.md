# 199: Give a bot's name more room beside its level control

Status: deployed
Kind: visual
Blocked by: 198
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: On the host's own player screen, a bot's level shows as a small three-bar meter, so names like "Easy bot" now fit beside it.

## Request

Deferred from 194. Give a bot's name more room beside its level control on the host's player screen roster (portrait, landscape and computer), where it truncates to one to three letters, for example by putting the bot mark inside the level control or dropping the ✓ on bot rows.

## Spec references

- SPEC, AI opponent > Changing a bot's level (The control: the word on the big screen, the level meter on the host's player screen roster; Accessible name; Keyboard focus)
- SPEC, 8. Player screen (Waiting: the roster with its ✓ marks, the host's level and remove controls, no page scroll at 375×667, 667×375 and 1024×640)
- GLOSSARY: Level control
- DESIGN v21: Shared: Rules added in v21 (and the v21 notes in Rules added in v10 and v20); Components > players/controller/_roster, Remove control (the host's player screen rows, left margin -4px), Level control (Roster variant, the level meter, its table; the retired host rows of the word control's table); Screens > Player screen, Waiting (A bot's name room on the host's roster); boards `name-wait-p8-dark`, `name-wait-l7-light`, `name-wait-c7-dark`

## Scope

- `players/_level_control.html.erb` (ticket 198's partial) takes a `meter:` local, default false. With it the button holds the level meter in place of the word: an inline SVG, `aria-hidden="true"`, viewBox 0 0 24 24, three bars 4.5 wide with `rx` 1, bottoms at y 21, at x 3, 9.75 and 16.5, heights 7, 12 and 17; one, two or three filled from the left for Easy, Medium and Hard. The `id` `bot-level-<bot id>`, the accessible name ("Change Easy bot to Medium"), the PATCH with the next level and the `bot_level_changed` tracking stay exactly as 198 builds them, one copy for both looks
- The meter's look (DESIGN v21, Level control, Roster variant): a square box, 1px strong border, no fill at rest, `flex: none`, the meter centred; filled bars body text (dark `gray-300`, light `gray-700`), empty bars dark `gray-600`, light `gray-400`; hover on hover devices only (`@media (hover: hover)`): the raised borderless fill (dark `gray-800`, light `gray-200`) and filled bars in primary text (dark `gray-50`, light `gray-900`), border and empty bars unchanged; keyboard focus the 2px `blue-500` outline at 2px offset. Sizes: portrait 24×24, meter 16px, radius 6; landscape 24×24 (198's word control was 22px tall), meter 16px, radius 6; computer 32×32, meter 20px, radius 8
- `players/controller/_roster.html.erb`, on the host's own screen (`shows_bot_controls?`) only: the level control passes `meter: true`; the gap between a row's parts is 4px in portrait and landscape and 8px on computer, on every row, a person's included; the remove control's left margin is -4px in every layout (portrait was -6px, landscape -5px). Row heights, the gaps between rows and the right margins unchanged. Only the name truncates
- Fit: extend 198's host player screen fit spec (or a sibling file) so that, with 8 players and 3 bots, there is no page scroll at 375×667, 667×375 and 1024×640, every bot row's dot, bot mark, ✓, meter and remove control show whole, and "Easy bot" and "Hard bot" show untruncated in portrait
- Must not touch: the big screen pill (it keeps the word control), other players' screens (no controls, their row gaps as they stand), the bot mark's place, the ✓, the add-bot control, the level change's server side

## Acceptance criteria

- On the host's player screen each bot's level control shows the meter, not the word: one filled bar for an Easy bot, two for a Medium bot, three for a Hard bot; the meter is hidden from assistive tech
- The control's accessible name and `id` are unchanged: "Change Easy bot to Medium" for an Easy bot, `bot-level-<bot id>`; pressing it still changes the level on every screen, and three presses of Enter step Easy, Medium, Hard, Easy with the focus kept, the meter following
- The meter box is the same width at every level: 24px in portrait and landscape, 32px on computer
- On the host's roster the gap between a row's parts is 4px in portrait and landscape and 8px on computer, on every row; the remove control's left margin is -4px in each layout
- The big screen's bot pills still show the level word in the control
- Another player's screen shows bots with no controls, unchanged
- With 8 players and 3 bots on the host's screen: no page scroll at 375×667, 667×375 and 1024×640; "Easy bot" and "Hard bot" show whole in portrait; every bot's controls show whole
- Every spec file stays under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Write first: system specs for the host's player screen roster: the meter's filled bar count per level (1, 2, 3) and no level word in the control, the unchanged accessible name and `id`, the same box width across levels, the 4px and 8px part gaps and -4px remove margin, the big screen pill keeping the word, another player's screen without controls; the fit at the three windows with "Easy bot" and "Hard bot" untruncated in portrait (the name's `scrollWidth` not over its `clientWidth`).

## Out of scope

- Dropping the ✓ on a bot's row (Comments, the Design question)
- Moving the bot mark into the level control
- The meter on the big screen, or any control on other players' screens
- A level picker, or any change to what a tap does

## Comments

Decided: design-brief 20261210-199 leaves lvl-wait-p8-dark, lvl-wait-l7-light, bot-remove-p8-dark, bot-remove-l7-light and bot-remove-c7-dark as drawn and draws three new boards: no commit since the 193-194 brief changed the waiting roster's code (last build 158), and the lvl boards are v20's design for ticket 198, not yet built; the code is the truth for the parts of the Waiting screen the brief does not touch. Instead of: redrawing them from the code first.

Decided: design-entry 199 takes v21 into docs/design-system.md, changing existing rules the brief offered (a level glyph whose accessible name stays the spec's, the row's parts packed tighter): v20's "the level shows twice ... in the control (Easy)" (the host's roster shows the level meter, the big screen keeps the word), v20's 6px roster part gap (now 4px portrait and landscape) and the computer's 10px gap (now 8px), the v10 remove control's roster left margins (portrait -6px and landscape -5px, now -4px), and the level control's landscape height (22px, now 24px); the host's player screen rows of the Level control sizes table are retired. Instead of: asking first, since the brief offered each of these.

Decided: design-entry 199 keeps the meter's empty bars under 3:1 against the page (about 2.4:1 to 2.7:1), as drawn: the filled bars carry the level at 9.9:1 or more, filled and empty differ by 4:1 or more, and the accessible name and the bot's name give the level in words. Instead of: darker empty bars, which would close the gap between filled and empty.

Decided: design-entry 199 found the canvas and the return in agreement: three boards added (name-wait-p8-dark, name-wait-l7-light, name-wait-c7-dark) and the note t199-name, nothing removed, moved or resized.

Design proposes: the level control on the host's roster shows the level as a three-bar meter, not the word, read as meeting SPEC, AI opponent, Changing a bot's level, "one button showing the bot's level, Easy, Medium or Hard" with "Its look comes from the design pass". If triage wants the spec to say so: "one button showing the bot's level, as a word on the big screen and as a three-bar meter (Easy 1, Medium 2, Hard 3) on the host's player screen, named by the level for assistive tech". The accessible name and `bot-level-<id>` are unchanged.

Design question: drop the ✓ on a bot's row on the host's roster, since a bot is always ready? It gives the name about 17px more (portrait about 82px), but SPEC §8 Player screen, Waiting gives the roster its ✓ marks and the v10 rule keeps the ✓ on every row, so it is a spec change. v21 draws the ✓ kept.

Decided: the Design proposes line is taken into SPEC, AI opponent > Changing a bot's level (the word on the big screen, the level meter on the host's player screen roster, hidden from assistive tech) and the glossary's Level control, because the spec left the control's look to the design pass and naming the meter keeps the spec, the glossary and the build saying the same. Instead of: leaving the spec saying only "showing the bot's level".

Decided: the ✓ stays on a bot's row (the Design question), because v21 already shows "Easy bot" and "Hard bot" whole, SPEC §8 Player screen, Waiting and the v10 rule give every ready row its ✓, and dropping it later is a small ticket. Instead of: dropping it for about 17px more.

Decided: blocked by 198, which builds the host's roster as briefed (the v20 word control and 6px gap), and 199 then turns it into the v21 meter, because 198 is Security: yes with a settled brief and folding the new look into it would widen a ticket the owner reviews for security. Instead of: rebriefing 198 to build the meter at once. A Comments line on 198 says so, since DESIGN v21 marks those v20 rows retired.

Decided: the meter is a `meter:` local on 198's one level control partial, because the button's id, accessible name, PATCH and tracking must stay one copy for both looks. Instead of: a second partial for the roster.

Decided: Priority low, because the request is Deferred from 194 and fixes no built work: the cramped name comes with 198, not yet built. Instead of: normal.
