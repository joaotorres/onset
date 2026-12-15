# 244: New cards outline differs from the claimed set

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

When a set is claimed, the outline of the selected cards is green, which is the same of the new cards which appear. Change the outline of the new cards to make it different from the successfully claimed set.

## Comments

Decided: Kind stays visual, through the full design pass, because the outline needs a color DESIGN does not have, with a shade per theme, and the green was DESIGN's own choice (v19, the green border and the arrival outline told apart by form and time), so the built screen is not out of line with DESIGN. Instead of: behavioural, or a small visual fix.

Decided: only the arrival outline's color changes; its 3px form against the card, its 1.5s hold and 3s fade, and the found Set's green border stay, because the request asks for the new cards' outline to differ from the claimed set's and the shared green is what makes them alike (SPEC §11, The result on the board, Arrival outline). Instead of: also changing the outline's form or timing, or recoloring the found border (green means correct, SPEC §10 meaning table).

Decided: the outline's color is none of the claim borders' yellow, green or red nor any other color SPEC §10's meaning table gives a meaning, holds at least 3:1 against the page in both themes, and its shade is the design pass's, because each color means one thing everywhere and the light `green-600` already held 3.15:1. Instead of: naming the color in triage.

Decided: the new color covers every arrival outline, on the big screen and every player screen layout, both themes and both card palettes, after a No Set draw as after a found Set, because both deals set `Game#last_dealt` and both screens draw the outline from it (`games/_board`, `players/controller/_board_strip`, the `arrive` keyframes in `application.css`), one color for one meaning. Instead of: the new color only after a found Set, green kept after a No Set draw.

Waits for the design pass: no DESIGN changelog entry after this ticket covers the arrival outline's color (checked through a2144b5, design-entry 241: v27, and 116f08e, design-entry 233, 234, 235: v26). Missing: the arrival outline's own color, a dark and a light shade, at 3:1 or more against the page and read apart from the yellow, green and red claim borders and the blue focus outline; the Tokens `--animate-arrive` row, the Themes arrive outline row, the v19 rule on the green border and outline, the Claim border component's outline lines, and the boards that draw the outline (`result-p-mine-light`, `result-l-other-light`, the reference sheet on `result-big-correct-light`).

Decided: brief 20261215-242-244 draws two new boards with the new outline color (player portrait dark with the reference sheet, big screen 1280×800 light) and leaves `result-p-mine-light`, `result-l-other-light` and `result-big-correct-light` as they are (ticket 185, built; changed since by 214's top row and 219's tap feedback), the new boards winning over them for the outline's color only, because what changed since sits in parts this ticket does not touch and the brief says the code is the truth for those parts. Instead of: redrawing the three result boards with the new color.

Design proposes: SPEC §8 Big screen, Playing still reads "Cards dealt by the last replace get a green outline that fades over 3s"; align it to the arrival outline of §10 `animate-arrive` and §11, The result on the board, Arrival outline, which this ticket gave a color of its own (cyan in DESIGN v28). The design pass drew the big screen in cyan, as §11 says.

Decided: DESIGN v28 makes the arrival outline cyan, `#67E8F9` dark and `#155E75` light, and retires the green outline in the Tokens `--animate-arrive` row, the Themes arrive outline row, the v2 card rule, the Claim border component's outline lines and v19's rule that the green border and the outline are told apart by form and time alone, because this ticket's Request and SPEC §11 Arrival outline ask for a color of its own, none of the meaning table's, at 3:1 on the page (13.9:1 and 6.96:1). Instead of: keeping `green-400` and `green-600`.
