Design return for tickets 242, 244.

## New tokens

- **Arrival outline, dark:** cyan-300 `#67E8F9`. Use the hex value, since Tailwind v4's own cyan-300 is slightly different.
- **Arrival outline, light:** cyan-800 `#155E75`. Use the hex value for the same reason.
- These replace green-400 / green-600 in the built `outline-4 outline-offset-4 animate-arrive` (big screen) and the 3px ring (other sizes). The geometry and the one-shot animation are unchanged; only the color is new.

## New components

- **Win by 2 row (landing, start form).**
  - It is the v13 checkbox, unchanged, labelled "Win by 2 points".
  - It sits directly under the mode toggle with no gap, so the two read as one group. The form's 12px gap comes after it, before "A bot".
  - It shows only while First to 5 is selected and is absent with Standard (CSS `:has` on the checked radio, no JS).
  - It has no violet and no indent. Unchecked, checked, focus (blue-500, 2px at offset 2) and pressed follow the v13 checkbox and the v25 pressed rule in both themes.
  - See win-landing-d-light's callout.
- **Win by 2 waiting line and its mark.**
  - Text: "First to 5, and a win needs a 2-point lead".
  - The mark is a double chevron-up stroke icon: path `M6 12l6-6 6 6` plus `M6 19l6-6 6 6` on a 24 grid, currentColor, round caps.
  - Sizes: 18px on the big screen (stroke 2.5) and 14px on player screens (stroke 2.75).
  - It joins the existing option lines (Hide scores, Deck levels) in the same style, as the last line.

## New or changed rules

- **v20 phone first-screen rule, amended.**
  - With First to 5 picked, the start form's sub-line, and for a logged-in player also Start a game, may fall below a 375×667 first screen. With Standard the rule is unchanged.
  - The arithmetic, from the built CSS with a 2-line tagline. The Win by 2 row adds 44.
    - Guest today: Start a game ends at 617, the sub-line at 649.
    - Guest with the row: Start ends at 661, inside 667. The sub-line ends at 693, below it.
    - Logged in today (pt 72): Start ends at 661 and the sub-line at 693, so the sub-line already falls below 667.
    - Logged in with the row: Start ends at 705, the sub-line at 737.
  - No global spacing change. The brief's figure of about 684 came from the board model. The built CSS gives the numbers above, and win-landing-p-dark marks them.
- **Big screen hero with three option lines.** These compact steps apply only when three lines show.
  - At `h-under-800` (covers 1366×768 and 1280×720), each step saves height:

    | Step | Saves |
    |---|---|
    | Scan line 20/24, two lines = 48 | 16 |
    | Code 52px instead of 64 | 12 |
    | Rules line margin-top 6 | 6 |
    | Option line margin-top 4 | 6 |
    | **Total** | **40** |

    The text column comes to about 218 to 224, no taller than the 224 QR column, so the 4px spare is kept.
  - At 1280×800 (not under 800): only the option margin-top 4 applies. It saves 6 against 2 over, leaving 4 spare.
  - At 1366×768: the compact steps save 40 against a line cost of 30 or less, so it fits wherever two lines fit today.
  - At 1920×1080: no cost, no change.
  - Small windows (width under 1280 or height under 720): the QR column is 188 and the existing small-window sizes hold. In landscape the text column (scan at 18px over 2 to 4 lines, code 34, options at 19 each, rules at 22) stays at or under 188. Narrow portrait wraps the lines; the build measures it with bin/screens.
- **Player waiting, portrait, three option lines.**
  - The body gap drops from 12 to 10 when all three lines show.
  - Each line is 13/18. The first sits 4px under "You're in", and each next line 2px under the one before.
  - The title block grows from 72 to 92. The roster gives up the rest: about 139px, so 4 whole rows and part of the 5th at 375×667, as win-wait-p8-light shows.
  - Landscape 667×375: the third line costs 18px (16 + 2), so the roster shows about 2 rows plus a part.
  - Computer 1024×640: the third line costs about 24px (22 + 2).
- **Arrival outline color and its contrast.**
  - The arrival outline uses its own cyan, never a claim color.
  - The stacked look is unchanged: the ring on the card, the page gap, then the claim border outside it.
  - Hues the outline avoids:
    - violet (quick game)
    - purple (No Set)
    - blue (SET! and focus)
    - yellow, green and red (the claim borders)
  - Measured ratios (WCAG relative luminance). The arrival outline meets 3:1 against the page in both themes. Against the borders and focus it is told apart by hue and place, not lightness. Cyan against yellow holds for protan and deutan vision. The old green-400 was 1.31:1 against green-500.

    | Pair | Dark: cyan-300 | Light: cyan-800 |
    |---|---|---|
    | Page | 13.9:1 | 6.96:1 |
    | Card face #FAFAFA | 1.39:1 | 6.97:1 |
    | Yellow border | 1.06:1 (#FACC15) | 1.48:1 (#A16207) |
    | Green border | 1.57:1 (#22C55E) | 1.45:1 (#15803D) |
    | Red border | 2.60:1 (#EF4444) | 1.51:1 (#DC2626) |
    | Blue-500 focus | 2.54:1 | 1.98:1 |
    | Gray-300 card edge | n/a | 4.93:1 |

## Decisions the spec does not cover

- **SPEC §8 needs aligning.** Big screen, Playing still says the arrival outline is green. SPEC elsewhere (77c856c) gives it its own color. The design entry should align §8 to cyan.
- **Where the Win by 2 row sits.** It is tucked under the toggle rather than placed after the bot picker. It is a First to 5 setting, so it stays next to what turns it on, and hiding it moves nothing below it except by its own height.
- **Order of the option lines** on the waiting screens (big and player): Hide scores, Deck levels, Win by 2. The newest goes last.
- **The waiting line's wording** is "First to 5, and a win needs a 2-point lead". It is sentence case, in the style of the other two lines. The text is final unless triage prefers to tie it to SPEC's wording.

## Open questions

None

## Artboards added or changed

All six boards were added on the canvas under the new title "29 · Win by 2 and the arrival outline's own color (tickets 242, 244)" at y 79690, beside the existing boards. None was changed.

- `project/win-landing-d-light.dc.html` (2128×860): Landing, desktop 1280, light, guest.
  - First to 5 selected with the Win by 2 row checked under the toggle, No bot, both checkboxes unchecked.
  - The callout shows the row unchecked, checked and focused in light and dark, and the Standard card with the row absent.
- `project/win-landing-p-dark.dc.html` (375×933): Landing, phone, dark, logged in.
  - First to 5 with Win by 2 checked, Medium bot, both checkboxes checked.
  - A pink annotation marks the 667 first-screen line, Start a game ending at 705 and the sub-line at 737.
- `project/win-big-wait720-dark.dc.html` (1280×720): Big screen waiting, dark, host.
  - 8 players with 20-character names and 3 bots, Room full, 6 of 8 ready.
  - Three option lines with the compact hero steps: scan 20/24, code 52, rules margin-top 6, options margin-top 4.
- `project/win-wait-p8-light.dc.html` (375×667): Player waiting, portrait, light, host.
  - Voted ("Ready ✓ · waiting for 2 more"), Room full, 8 players with 3 bots.
  - Three option lines under "You're in", body gap 10, the roster clipped at about 4 and a half rows.
- `project/arrive-p8-dark.dc.html` (3524×1320): Player playing, portrait, dark, right after a found Set's deal.
  - Three new cards (62×87) wear the cyan-300 ring. One is also a pick of Priya's claim, so it shows the stacked look: ring, page gap, yellow border. Priya's SET! countdown is running.
  - Reference sheet: Dark/Classic and Light/Color-blind panels with rows no border, yellow, green and red, at the four card sizes (big 171×240, computer 106×148, portrait 54×76, landscape 55×77), each without and with the arrival outline.
  - Phone tiles: Dark/Color-blind and Light/Classic, focus against the outline, and the light card edge against the outline.
  - The ratio table.
- `project/arrive-big-light.dc.html` (1280×800): Big screen playing, light, 8 players, idle band.
  - Right after a found Set's deal: three new 106×148 cards in the cyan-800 outline, 4px at offset 4 with the page in the gap.
