# 208: The big screen's waiting state on small windows

Status: deployed
Kind: visual
Blocked by: 206
Priority: high
Feature: Page layout
Model:
Effort:
Changelog: The big screen's waiting room fits phones and tablets: the QR code, room code, players, bot controls, Start game and Add a bot all show without scrolling, and no word breaks across lines.

## Request

Split from 205. On a phone or a tablet the big screen's waiting state fits with 8 players: the join hero (the QR at 160px or more, Join from this computer → on one line, "Scan to join, or open HOST and enter" wrapping between words, never one letter per line, the room code, the rules and option lines), the compact pills with their ✓, bot mark, level and remove controls, Start game with its line, and the add-bot control in the footer (portrait) or at the top of the right column (landscape). The owner's sheet rows it fixes: "Big screen: waiting, no bots" and "Big screen: waiting, with 2 bots", and the phone report of the hero's text stacked one letter per line.

## Spec references

- SPEC 8. Big screen: Waiting; Small windows (every part stays, no page scroll, no line breaks inside a word, the QR never under 160px, names cut with an ellipsis); Fit (the link's font at most its tile's width divided by 13.8)
- SPEC AI opponent (Adding a bot, Changing a bot's level, Removing a bot: host only); Hide scores and Deck levels (the hero's option lines)
- Design system v22: Shared: Rules added in v22 (portrait and landscape order; the band's empty box; a bot's pill on P1 and L1 with the level meter, the level word on P2, L2 and L3; names on one line); Screens > Big screen (Small windows, the parts: Add-bot control, Waiting pills, Waiting hero; Small windows, Fit, waiting); Components > Level control (Roster variant, the level meter), Remove control, Add-bot control, Bot mark, Hide scores line, Deck waiting line, games/_start_button
- Boards: `small-big-waiting-p-dark` (375×667, host, 8 players with 3 bots, both options, add-bot disabled "Room full", 5 of 8 ready), `small-big-waiting-l-light` (667×375, 8 players with 2 bots, Hide scores, add-bot and Start game enabled, 6 of 8 ready)

## Scope

- The waiting branch of `app/views/games/_board.html.erb`: on small windows (206's variants) the hero as v22 draws it, the QR tile 168px (QR 160 on 4px of white, radius 12) with "Join from this computer →" 12px semibold on one line under it; the scan line 13px to 14px wrapping between words; the code 26px to 30px display at 0.08em on one line; the rules line 12px, wrapping between words; the option lines 12px on 15px with their 14px marks. The hero's `wrap-anywhere` on the rules line, and any other rule that lets a word break, does not apply on small windows
- The pills: 24px tall, 2 a row, 4px down and 6px across, dot 8, name 13px on 18px, one line with an ellipsis; a bot's pill on P1 and L1 shows the level meter (24×24) then the remove control (24×24); on P2, L2 and L3 the level word. `players/_level_control` and `players/_remove_bot` take the sizes through their existing locals
- `games/_start_button`: the 36px start row, Start game 17px display, "N of 8 ready" 14px; disabled with its reason on the same row
- `games/_add_bot` inside `#room_tile`: portrait footer (a 72px label column, three 36px buttons) and the L1 tile at the top of the right column (three 30px buttons), the built enabled and disabled looks and accessible names
- The same markup for every viewer (shared broadcast targets): sizes by CSS only
- Must not touch: the waiting state from 1280×720 up (every `spec/system/big_screen_fit/waiting_*` spec stays green), the player screen's roster

## Acceptance criteria

- At 360×640, 375×667, 390×844, 640×800, 768×1024, 640×360, 667×375, 844×390, 1280×600 and 1024×768, in dark and light, waiting with 8 players of 20-character names (3 bots), Hide scores and Deck levels on: no page scroll, nothing overlaps, every pill shows its dot and ✓, every bot's pill its bot mark, level control and remove control in full
- The QR is at least 160px and "Join from this computer →" stays on one line no wider than its tile, on every window above
- No word breaks across lines: "Scan to join, or open HOST and enter" and the rules line wrap only between words; a pill name that does not fit ends in an ellipsis
- The add-bot control sits in the footer at the left in portrait and at the top of the right column in landscape; it adds a bot, disabled with "Room full" once every color is taken, from the host browser only, as from 1280×720 up
- Start game and the "n of m ready" line (or the disabled reason) show on one row
- A bot's pill shows the level meter at 375×667 and 667×375 and the level word at 768×1024 and 1280×600; a tap changes the level as built

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: `spec/system/big_screen_small/waiting_spec.rb` and, to stay under 8 s, a second file for the controls: no page scroll and no overlap across the windows above with 8 long names, 3 bots and both options; the QR's size and the link on one line; no line broken inside a word in the hero (each line's text a run of whole words); the add-bot control's place and a working add, level change and remove at 375×667. Then run `bin/screens` and look at the two waiting big screen rows at the four phone viewports.

## Out of scope

- The layouts, the band's collapse and the room tile's place (206)
- The ended view (209), the band panels (207)
- Any change from 1280×720 up

## Comments

Decided: a bot's level control on the waiting pills renders both the word and the meter (`meter: :small`), and CSS shows the meter on P1 and L1 and the word elsewhere, since the markup is shared by every viewer.
Decided: in portrait the hero is a grid with the QR column spanning the scan, code and option lines, and the rules line runs under the QR at the full width, as v22 draws it; the option lines stay beside the QR.
Decided: the portrait add-bot control has no panel (label column and three buttons in the footer row); in landscape every step (L1, L2, L3) uses the L1 tile with 30px buttons, and P2 uses the P1 footer row.
Decided: under 375px wide the add-bot label column is 64px, not 72, and the "+" 11px with a 3px gap, so "+ Medium" fits its button at 360.
Decided: one compact hero on every small window: scan 14px and code 30px, 13px and 26px on L1; gaps 4px, pill rows 3px apart and a 32px start row under 370px tall.

Deferred (minor): SPEC AI opponent, The control, and GLOSSARY's Level control entry say the big screen's pill shows the level word; since 208 (DESIGN v22) it shows the level meter on the small windows' P1 and L1 steps and the word elsewhere. Say so in both. Filed as 210.
