# Onset design system, version 17

The tokens, components and visual rules the views use, and the devices-first screens drawn for tickets 07, 08, 09 and 10, the No Set refusal drawn for ticket 21, the claim's Submit button drawn for ticket 37, the light theme, the settings menu and the two card palettes drawn for tickets 40 and 41, the static error pages drawn for ticket 42, the dark contrast shades drawn for ticket 46, the bots (the add-bot control and the bot mark) drawn for ticket 47, the remove control and the big screen's long-name pills drawn for tickets 48 and 73, the claiming screens in the caller's color, with the pick ring, drawn for tickets 104 and 105, the Hide scores option (the landing checkbox, the hidden-score mark, the "Scores hidden" note and the waiting line) drawn for ticket 109, and the Deck levels option (the landing's second checkbox, the deck level line with its three-step marker and the second waiting line) drawn for ticket 110, the Back to the main screen link on the two game over screens drawn for ticket 123, and accounts (the form pages for the login steps, the login link page and stats, and the account line on the landing and the join page) drawn for ticket 128, the account pages (stats as a content page with a Back link, the name and preferred colors on stats and their form page, the delete account confirm page and the landing's notice after deleting) drawn for tickets 129, 144 and 145, and the settings menu's segments sized to their labels drawn for ticket 143. Kind: visual tickets wait for an entry under `## Changelog` that covers them (loop-rules gate 2).

Boards for every screen and state are on the canvas named in `docs/design-handoff.md`. Where this file and a board differ, this file wins; tell the design tool in the next brief.

## Shared: Tokens

From `app/assets/tailwind/application.css` (`@theme`), on top of the Tailwind default palette:

| Token | Value | Use |
|---|---|---|
| `--font-display` | Bricolage Grotesque, ui-sans-serif, system-ui, sans-serif | Display text only |
| `--animate-shake` | `shake 0.4s ease-in-out 1`, ±8px | Locked-out player screen panel |
| `--animate-arrive` | `arrive 3s ease-out forwards`, green-400 outline to transparent from 50% | Cards dealt by the last replace |
| `.found-set-flash` | `found-set-fade-out 3s`, opaque until 50% | Correct-claim panels and the found-set banner |
| `muted` (v7, dark only) | `#7C8390`, on the gray hue a third of the way from `gray-500` to `gray-400`, outside the Tailwind palette | Dark muted text and dark form placeholders (Shared: Themes (v6), Text). Light muted stays `gray-500` |

Card palettes (v6), card color 0, 1, 2, the same in both themes, picked per browser under Card colors. Ratios against the `#FAFAFA` face; shapes are graphics, so 3:1 is the bar:

| Palette | Color 0 | Color 1 | Color 2 |
|---|---|---|---|
| Classic (the default) | red `#C1121F`, 5.96:1 | green `#198A1E`, 4.28:1 | purple `#5E2CA5`, 8.45:1 |
| Color-blind, with the color mark | blue `#648FFF`, 2.91:1 | orange `#FE6100`, 2.91:1 | magenta `#DC267F`, 4.35:1 |

The Classic shades sit darker than the player presets and apart in hue: red `#C1121F` (hue 356°, 41% lightness) against `#E74C3C` (6°, 57%) and `#E91E63` (340°, 52%); green `#198A1E` (123°, 32%) against `#2ECC71` (145°, 49%) and `#8BC34A` (88°, 53%); purple `#5E2CA5` (265°, 41%) against `#9B59B6` (283°, 53%). Luminance ratio between each Classic shade and its nearest preset: 1.63, 2.13, 1.89. Before v6 every card used the Color-blind colors, without the mark.

Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

Caller shades (v12, tickets 104, 105): three shades computed from `Player#color` (the hex, `C`) by a fixed percentage per theme, so no markup depends on the theme and a room from before ticket 54, whose player may hold any hex, gets the same rule. CSS computes each with `color-mix`, keyed on `<html>` (Shared: Themes (v6)). Drawn and checked on `claim-colors-sheet`:

| Shade | Dark | Light | Used for |
|---|---|---|---|
| `tint` | `color-mix(in srgb, C 10%, transparent)` | `color-mix(in srgb, C 12%, transparent)` | The band's fill and the status panel's fill. An alpha fill, so it sits on what is under it: the page (band) or the panel surface (status panel: `gray-900` dark, white light) |
| `ring` | `C` | `color-mix(in srgb, C 70%, black)` | The band's 2px edge, the status panel's 2px border, the pick ring |
| `strong` | `color-mix(in srgb, C 70%, white)` | `color-mix(in srgb, C 55%, black)` | The name and the seconds, the countdown progress, the SET! ring's progress |

The dot stays `C` in both themes. What the formula gives for the 8 presets (`ring` is `C` itself in dark):

| Color | Dark `strong` | Light `ring` | Light `strong` |
|---|---|---|---|
| red `#E74C3C` | `#EE8277` | `#A2352A` | `#7F2A21` |
| green `#2ECC71` | `#6DDB9C` | `#208F4F` | `#19703E` |
| light yellow `#F1C40F` | `#F5D657` | `#A9890A` | `#856C08` |
| purple `#9B59B6` | `#B98BCC` | `#6C3E7F` | `#553164` |
| teal `#1ABC9C` | `#5FD0BA` | `#12846D` | `#0E6756` |
| pink `#E91E63` | `#F06292` | `#A31545` | `#801036` |
| cyan `#00BCD4` | `#4DD0E1` | `#008494` | `#006775` |
| light green `#8BC34A` | `#AED580` | `#618834` | `#4C6B29` |

Every preset passes every bar with the one formula: name and seconds 4.5:1 on the tint, the ring 3:1 against the page, the tint and the track, the progress 3:1 against its track (`gray-700` on the big screen band, `gray-800` on the player screen's SET! ring in dark, `gray-300` in light). The per-preset ratios are on the sheet. The tightest: light yellow in light (name 4.59:1 on the band tint, ring 3.02:1 on it, progress 3.45:1 on `gray-300`) and purple in dark (ring 3.46:1 on the panel tint). Light yellow's progress now passes where the old `yellow-600` countdown (2.81:1) did not. A hex that is not a preset is not checked (Open questions).

Pick ring gap (v12): the page color of the theme, `gray-950` dark, `gray-50` light. No new value.

Byline logo colours (v3, `--wm-*`): light on `:root` green `#009C3B`, blue `#002776`, red `#C60B1E`, gold `#E08A00`; dark on `.byline-footer` in the dark theme: green `#22C35E`, blue `#5B8CFF`, red `#FF4F5E`, gold `#FFD21F`; under the light theme (`@variant light`) `.byline-footer` takes the light values again (SPEC §8 Byline footer, Logo colours).

v2 adds no tokens: every new color is from the Tailwind default palette. v7 adds `muted`, the one color outside it. v8 adds none: the bot mark and the add-bot control use existing roles (secondary text, raised bordered, the disabled gray button, the focus outline, the band name colors). v10 adds none: the remove control uses secondary and primary text, the raised borderless surface and the focus outline. v12 adds the caller shades above, computed from the player's hex, and no palette value. v13 adds none: the hidden-score mark and the "Scores hidden" note take the text color of the row or screen they sit on, the checkbox the field border at rest, `blue-600` and the focus outline. v14 adds none: the deck level marker's lit steps take primary text, its unlit steps the field border at rest (`gray-500`), its words secondary and primary text, the second checkbox is the v13 one. v15 adds none: the Back to the main screen link takes the existing link role (`blue-300`, `blue-400`, `blue-700`); `blue-200` and `blue-800` of the same Tailwind family are named only for its hover look. v16 adds none: the form pages, their fields, the account line and the stats block take the page, panel, text, field border, input fill, link, primary `blue-600`, base error box and focus outline roles of Shared: Themes (v6) and v7. v17 adds none: the content page stats, the name line, the preference swatches and their number badge, the landing notice and the Delete account button take the page, panel, text, values, link, field border, swatch ring, base error box, focus outline and `red-600` meaning fill roles of Shared: Themes (v6) and v7.

## Shared: Themes (v6)

Two themes, Dark and Light, each color one CSS value per theme keyed on `<html>`, on the same markup. Dark is every value this file gave before v6, but for the three dark rows v7 raises to contrast (ticket 46): muted text, placeholders and the field border at rest. Ratios are WCAG contrast on the value's own ground: the light page (`gray-50` `#F9FAFB`) unless stated; dark ratios, where given, on `gray-950` `#030712` unless stated. Every value is from the Tailwind default palette but dark `muted` `#7C8390` (Shared: Tokens). The light theme sheet on the canvas (`LightSheet`) shows each pair; the dark contrast sheet (`DarkSheet`) shows the v7 dark values on each ground they sit on, beside light.

Surfaces and borders

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
| Own scoreboard entry | `gray-800`, border `gray-500` | `gray-100`, border `gray-500` | |
| Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |
| Field border at rest (the landing's room code field, the join page's name field, v16 the email and login code fields) | `gray-500` (v7, was `gray-700`): 3.67:1 against `gray-900`, 4.16:1 against `gray-950`, so 3:1 against fill and surround on the landing phone, the landing desktop actions card and the join page; `gray-600` is 2.34:1 on `gray-900` | `gray-500` | 4.84:1 on white, 4.63:1 on `gray-50` |
| Field border with an error | `red-500` | `red-600` | 4.62:1 |
| Input fill | `gray-950` (desktop), `gray-900` (phone) | white | ground |
| Empty tray slot border (dashed) | `gray-700` | `gray-400` | decorative |

Text

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |
| Placeholder (v7: room code and name fields) | `muted` `#7C8390`: 4.65:1 on the `gray-900` fill, 5.28:1 on the `gray-950` desktop fill | `gray-500` | 4.84:1 on white |

Dark text ladder on `gray-950` (v7): primary 19.27:1, values 16.25:1, body 13.66:1, secondary 7.93:1 (6.99:1 on `gray-900`), muted 5.28:1. Muted stays a step apart from secondary rather than merging into `gray-400`, so the footer, the empty band, "No one yet" and a locked player's row stay quieter than labels and the deck line, and dark keeps the five steps light has.

Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

Meaning colors as tinted panels. Light: the 50 tint, a 600 border or ring, text in 700 or 800. The two Claiming panels are not meaning colors since v12: they take the caller's shades (Shared: Tokens, Caller shades)

| Panel | Dark | Light |
|---|---|---|
| Someone else claiming (v12) | the `tint` (10%) over `gray-900`, 2px border in `ring` (`C`); name bold in `strong`; "is calling SET!" `gray-300` | the `tint` (12%) over white, 2px border in `ring` (`C` 70% + black); name bold in `strong` (`C` 55% + black); "is calling SET!" `gray-700` |
| No Set status panel | `purple-950`, `purple-500`, sub `purple-200` | `purple-50`, `purple-600`, sub `purple-800`, title `gray-900` |
| Refused status panel | `gray-900`, `purple-500`, `gray-300` text | white, `purple-600`, `gray-700` text |
| Locked out | `red-950`, `red-600`, `red-200` text | `red-50`, `red-600`, `red-700` text |
| Found-set banner | `green-950`, `green-500`, +1 `green-400` | `green-50`, `green-600`, +1 `green-700` |
| Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |
| Base error box | `red-950`, `red-700` border, `red-200` | `red-50`, `red-600` border, `red-800` |
| Notice (v17: news after a redirect, not a meaning color) | `gray-900`, `gray-800` border, `gray-200` text (14.3:1) | white, `gray-200` border, `gray-800` text (14.68:1) |
| Band, Claiming (v12, replaces the yellow band) | the `tint` (10%) over the page, 2px edge in `ring` (`C`), countdown progress, seconds and name in `strong`, track `gray-700`; "is calling SET!" stays primary text; the bot mark takes the name color | the `tint` (12%) over the page, 2px edge in `ring` (`C` 70% + black), progress, seconds and name in `strong` (`C` 55% + black), track `gray-300` |
| Band, No Set and Refused | `purple-500` 10%, `purple-500` ring, name `purple-400`, seconds `purple-300` | `purple-50`, `purple-600` ring, name `purple-700`, seconds `purple-800` |
| Band, Correct | `green-500` 10%, `green-500` ring, `green-400` | `green-50`, `green-600` ring, `green-700` |
| Band, Wrong / Time's up | `red-500` 10%, `red-500` ring, `red-400` | `red-50`, `red-600` ring, `red-700` |
| Big screen Locked pill | `red-500` 15%, `red-400` | `red-100`, `red-700` |
| How to play rings and rows | `green-500/40`, `red-500/40` with a `red-500` 10% row, `blue-500` 10% panels with `blue-500/40`, `purple-800` ring | `green-600/45`, `red-600/45` with a `red-50` row, `blue-50` panels with `blue-600/35`, `purple-300` ring |

Meaning colors as text

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Green (✓, all the same, Right: +1) | `green-400` | `green-700` | 4.80:1 |
| Red (field errors, ✗, Wrong) | `red-400` (`red-300` label, `red-200` value in the Not a Set row) | `red-700` (label), `red-800` (value) | 6.19:1, 7.60:1 on `red-50` |
| Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |
| Purple titles and band names | `purple-300`, `purple-400` | `purple-700` | 6.68:1 |
| Locked label under SET! | `red-300` on `gray-800` | `red-700` on `gray-200` | 5.22:1 |
| Podium ★ | `yellow-400` | `yellow-700` | 4.70:1 |

Disabled, rings, outlines and the rest

| Role | Dark | Light |
|---|---|---|
| Disabled filled pill (v5 rule) | `purple-700` 35% + `purple-200`; `blue-600` 35% + `blue-200` | `purple-100` + `purple-700` (5.92:1); `blue-100` + `blue-700` (5.49:1) |
| Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
| Countdown progress | the caller's `strong` (v12: the Claiming band and the SET! ring while someone else claims), `red-500`, `purple-400` | the caller's `strong`, `red-600`, `purple-600` |
| Countdown track | `gray-800` (player screen), `gray-700` (big screen) | `gray-300` |
| Pick ring (v12) | two parts on a picked card's wrapper: the theme's page color, then the caller's `ring`; widths in Components > Pick ring | the same, in `gray-50` and the light `ring` |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Selected card ring, 4px | `blue-400` | `blue-500` |
| Arrive outline, 3px | `green-400` | `green-600` (3.15:1) |
| Card wrapper edge | none | `0 0 0 1px #D1D5DB, 0 1px 3px rgba(3, 7, 18, 0.12)` |
| Overlay behind the QR sheet | `gray-950` at 85% | `gray-950` at 45%; the sheet white with a `gray-300` top border |
| Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
| Segmented control, unselected text | `gray-400` | `gray-600` |
| Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |
| Join swatch, selected | 3px `gray-950` gap, 3px white ring | 3px `gray-50` gap, 3px `gray-900` ring |
| Join swatch, taken | preset 30% over `gray-950`, initial `gray-300` | preset 30% over `gray-50` (`#E74C3C` gives `#F4C6C2`), initial `gray-700`, 6.7:1 or more on every preset |
| Preference swatch, marked (v17) | the join swatch's selected ring, and its number in a 24px `gray-950` badge, the number `gray-50` (19.27:1) | the same ring, the badge `gray-900`, the number white (17.74:1) |
| QR tile | white, dark modules | the same, plus the 1px `gray-200` inset edge |
| Byline at rest | `gray-400`, 1px underline `#FF4F5E` | `gray-600`, underline `#C60B1E` (5.79:1) |
| Shadows | cards `rgba(0, 0, 0, 0.55)`; banner and menu `rgba(0, 0, 0, 0.6)` | cards `rgba(3, 7, 18, 0.16)`; banner 0.12; menu 0.18 |
| `theme-color` | `#030712` | `#F9FAFB` |

## Shared: Rules added in v2

- White text on green uses `green-700` (`#15803D`); `green-600` is about 3.3:1. I'm ready and Play again on the player screen
- Filled purple pills (No Set, I agree, no Set) use `purple-700` with white text. The waiting text after agreeing is outlined `purple-500` with `purple-200` text
- Card face `#FAFAFA` with a `#E5E5E5` border. Selected: a 4px `blue-400` ring and scale 0.95. Arrive: a 3px `green-400` ring. Light shades of both rings in Shared: Themes (v6)
- Taken color swatch: the preset blended 30% over the page (`gray-950`, light `gray-50`) with the initial in `gray-300` (light `gray-700`), not opacity, which would fade the initial too
- Player screen card size, in every layout: `cw = floor(min((boardW - (cols - 1) * gap) / cols, ((boardH - 2 * gap) / 3) * 5 / 7))`, `cols = cards / 3`, gap 5px on phones and 12px on computer. At 8 players and 18 cards: portrait 54×76, landscape 55×77, computer 106×148. Portrait at 3 players and 12 cards: 71×99. Landscape shrinks the cards to fit the width, with no sideways scroll; at 12 cards they fill the height
- SET! slot 128×128 in every layout, the button 104px (108px on computer). Ring states put a 128px ring around a 100px disabled `gray-800` button
- Portrait keeps the status slot at 64px in every state, so the board never resizes on a state change
- Copy link feedback stays neutral gray: green and red are reserved by the meaning table

## Shared: Rules added in v5

- A disabled filled pill keeps its label legible: the fill at 35% with the light tint of its color as text at full opacity (blocked No Set: `purple-700` at 35%, `purple-200`; disabled Submit: `blue-600` at 35%, `blue-200`), never the whole button faded

## Shared: Rules added in v6

- Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
- A panel with no border (big screen room tile and player pills, How to play panels, the QR tile) gets a 1px `gray-200` inset edge in light, as a `box-shadow`, so nothing resizes. Panels that already have a border keep it, recoloured
- Light tinted panels use the 50 tint of their color, a 600 border or ring and text in 700 or 800 (v12: the Claiming panels, which take the caller's shades, excepted). Meaning fills with white text are the same in both themes
- Light muted text (`gray-500`) sits only on the page or on white in light, never on `gray-100`. Dark muted: Shared: Rules added in v7
- The v5 disabled-pill rule in light: the 100 tint of the color as fill, its 700 as text, at full opacity
- Both disabled No Set pills, while someone else claims and blocked after a refusal, follow the v5 rule in both themes: dark `purple-700` at 35% with `purple-200` text at full opacity, never the whole button at 35%. The old dark boards still draw the whole button faded; this rule wins
- Countdown rings in light: progress in the 600 shade, track `gray-300`. The seconds digits carry the count. The Claiming band's and the SET! ring's progress is the caller's `strong` instead (v12)
- The segmented control's selected segment is `gray-800` in light, so it reads on both the white and the `gray-100` track
- Card wrapper edge, light only: on the card's wrapper, never inside `_card`, wherever a card sits on a light surface (board, tray, found-set banner, band, landing fan, How to play)
- Card colors: Classic is the default; Color-blind is the IBM palette plus the color mark (`cards/_card`). Words that name a card color follow the setting: How to play's Color captions ("red, green, purple" or "blue, orange, magenta") and the Not a Set row ("two red, one green" or "two blue, one orange")
- The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the "Room CODE" footer row
- Page boards carry the byline footer under a viewport-tall `main`: landing and join page at 375×727 (667 + 60) and 1280×860 (800 + 60)

## Shared: Rules added in v7

- Dark muted text and dark placeholders are `muted` `#7C8390`, never `gray-500`. Dark muted sits only on `gray-950`, `gray-900` (the placeholders in their fields) or the No Set band, never on `gray-800` (3.85:1)
- The player screen settings button icon follows muted in both themes (dark `#7C8390`, 5.28:1; its bar is 3:1 as a graphic), so the "Room CODE" footer row stays one shade
- The two form fields' border at rest is `gray-500` in both themes. Their error border is unchanged (`red-500` dark, `red-600` light)
- Stays as built: disabled controls keep `gray-800` with `gray-500` text, and every `gray-700` border that is not a form field stays `gray-700` (the mode toggle's track, the Join, Copy link and Show QR buttons, the settings menu, the QR sheet, the empty tray slot's dashed border)
- Built dark boards still draw muted `gray-500` and the `gray-700` field border; this file and `DarkSheet` win. The code is the truth for each built screen's layout

## Shared: Rules added in v8

- A bot shows the bot mark (Components > Bot mark) right after its name everywhere a player's name shows: big screen pills, rail scoreboard rows, the announcement band, the ended headline and the podium; player screen roster, play scoreboard chips and rows, the status panel, the found-set banner, the winner line and the standings. It comes after "you" where both show, and before the ✓, the Locked tag and the score, so it never moves those
- The mark takes secondary text (`gray-400` dark, `gray-600` light); on a claim-filled entry (`yellow-400`) the entry's `gray-950` text; in a band the band's name color
- The add-bot control (Components > Add-bot control) sits on the big screen's waiting rail and under the host's own waiting roster, nowhere else. It exists only while waiting, so it never moves SET!, the pill slot or the board
- Room for ticket 48's remove control: on a bot's big screen pill, after the ✓ (pills are content-sized and wrap); on a roster row, after the ✓ at the row's right end, where it truncates the name further rather than moving anything. Drawn in v10 (Components > Remove control)
- New dark boards (v8 on) draw muted as `muted` `#7C8390` (the "Room CODE" footer, the player screen settings icon)

## Shared: Rules added in v9

- A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground. Muted on a plain entry, as the big screen's locked row; secondary on the player's own entry, since muted never sits on `gray-800` (dark) or `gray-100` (light). Only the player's dot keeps the 45% fade
- Built boards still draw the locked entry at 45% opacity; this file wins

## Shared: Rules added in v10

- The remove control (Components > Remove control) sits on a bot's big screen pill and on a bot's row in the host's own waiting roster, last after the ✓, nowhere else, never on a person. It exists only while waiting, so it never moves SET!, the pill slot or the board. It is never red or green, in any state: red means wrong or locked, green means ready
- On a pill or a roster row the name is the only part that gives: it truncates with an ellipsis (`min-width: 0`, one line) while the dot, the bot mark, the ✓ and the remove control are `flex: none` and always show in full
- The remove control's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), so a tap on a phone leaves no stuck hover look

## Shared: Rules added in v12

- The call's announcement to everyone else takes the caller's color, in the derived shades (Shared: Tokens, Caller shades), never a meaning color: the big screen's Claiming band, the other players' status panel and the SET! ring around their disabled button, and the rings on the cards the caller has picked. For a bot caller too: a bot is a player with a color
- What takes the shades: the band's tint, 2px edge, countdown progress, seconds and name, and the bot mark in the band (the band's name color, in place of `yellow-400` dark and `yellow-800` light); the status panel's tint, 2px border and bold name; the SET! ring's progress (128px ring, 5px stroke, track `gray-800` dark and `gray-300` light, around the 100px disabled button). The dot stays the player's own color
- What stays neutral: "is calling SET!" (primary text on the band; `gray-300` dark and `gray-700` light on the panel), every hint line, the dot of the caller's scoreboard row, the seconds inside the disabled SET! (38px, `gray-200` dark and `gray-800` light) and its small "SET!" label (12px, `gray-400` dark and `gray-600` light), and the panel's bot mark (`gray-400` dark and `gray-600` light, 16px, 4px closer to the name). The status panel has no ring of its own: the SET! ring is the screen's countdown
- What stays yellow: the scoreboard rows and chips of the claiming player on both screens (solid `yellow-400`, `gray-950` text, the bot mark `gray-950` on it) and the claimer's own "Your SET!" bar and its ring. So the one sign of whose entry is claiming stays the same everywhere, and yellow now means a claim in progress on those two only
- The caller's color against the yellow row: the row is a solid fill with dark text; the band and the panel are never solid, always a tint with an edge and colored words. For the yellow player (`#F1C40F`) the light band is a pale gold tint with an olive ring (`#A9890A`) and dark gold words (`#856C08`), the dark band a faint yellow wash with a bright ring and pale gold words (`#F5D657`); for the light green player the band reads green beside the yellow row. On the row itself the dot keeps its 2px black 20% edge, so a `#F1C40F` dot is seen on `#FACC15`
- The tint on the player screen is the band's alpha fill (10% dark, 12% light) over the panel surface, with the ring-colored border: not a wash on the border alone. Beside the No Set panel (`purple-950`, a solid deep violet, with a countdown ring and "n/m agreed") and the Refused panel (`gray-900`, `purple-500` border, no ring), a purple caller's panel is a faint violet wash with the dot, the name and "is calling SET!"; the words, the dot and the SET! ring with its seconds say it is a call. No other cue was added. A player whose color is near purple, red or green does not change the panel's words
- The pick ring marks a card in the caller's color and is not a new meaning: the words ("is calling SET!") say what is happening, a call, never a find or a miss. A screen reader reads nothing per card
- A claim opening with no picks (a tap on a card or on SET! started it) draws no rings, the rest as drawn (`claim-p8-dark` or `claim-c-dark` with the rings removed). The claimer's own screen does not change: the blue selected ring, the tray, the n/3 count, the yellow "Your SET!" bar
- The other band and panel states (No Set, Refused, Correct, Wrong, Time's up, locked out) are unchanged

## Shared: Rules added in v13

Hide scores (ticket 109; SPEC, Hide scores). Everything below applies in a Hide scores room while the game is waiting or playing; once the room has ended every screen is as in any room.

- Every points number is replaced by the hidden-score mark (Components > Hidden score), in the same slot and the number's size, so no row, chip, header or panel changes height or position when the room ends: the big screen's rail rows (waiting and playing), the player screen's chips and rows, and the Waiting header. The name, which truncates, absorbs the few pixels of width a one-digit score had
- The mark takes the text color of the row or screen it sits on and is held to the 4.5:1 text bar on every fill, though it is a graphic (it stands in for text). The rows keep every fill they have: the player's own entry's surface tint, the claiming row's solid `yellow-400` with `gray-950` text, a locked entry's muted text (secondary on the own entry) with the dot at 45% and the red Locked tag unchanged
- Scoreboards run in join order. Nothing else about a row changes: dot, name, bot mark, Locked tag and the claiming yellow stay where Shared: Rules added in v8, v9 and v12 put them
- The "Scores hidden" note (Components > Scores hidden note) takes no height on any screen: on the heading line (big screen), in the board's free band above the cards (portrait), under the rows (landscape), on the scoreboard panel's top border (computer). Never a new row inside a scoreboard, so it never moves SET!, the pill slot or the board
- The waiting line "Scores are hidden until the game ends" (Components > Hide scores line) sits in the big screen's hero text column and under "You're in" on the player screen's Waiting, so the header, the invite and the "I'm ready" slot stay fixed
- The Correct panel and the found-set banner lose their "+1" and nothing replaces it: box, cards, dot and text keep their size and place, the text left-aligned, as the Wrong panel already leaves the "−1"'s space for a player with nothing to lose. So the Correct, Wrong and Time's up panels and the locked-out panel agree. The portrait found-set banner covers the scoreboard, and so its note, for its 3 seconds as before
- The big screen's waiting hero at 1280×800 and shorter windows, in a room with an option line (Hide scores, and Deck levels since v14): the hero's text lines after the code (the rules line and each option line) take 16px on a 22px line, in place of 20px on 28px for the rules line alone. The hero's height, the room code (80px), the QR (176px), the pills (24px text for rooms of up to 6, 20px for 7 or 8) and Start game (80px) do not change. At 1920×1080 the lines keep their 24px sizes (not drawn). A room without an option line keeps the built hero
- The Landing's checkbox sits between the mode toggle and Start a game in the one form, in the same order on the phone (the join form, the divider, the toggle, the checkbox, Start a game); the Deck levels checkbox of v14 is the second row of the same kind directly under it (Screens > Landing)
- The mark's accessible name is the fixed string "Score hidden" on every use, never the number it hides (SPEC, Hide scores, Never in the page)

## Shared: Rules added in v14

Deck levels (ticket 110; SPEC, Deck levels). Everything below applies in a Deck levels room while the game is waiting or playing; the game over screens and the big screen's ended state show no deck line, as in any room.

- In a Deck levels room the deck line replaces "N cards left in the deck" in the same slot of every layout (the big screen's top right, the player screen's Deck line in portrait, landscape and computer), and no number of cards left shows anywhere on a screen (Components > Deck level line, Deck level marker). No row, board, SET!, pill slot or footer changes size or place in any layout
- The line's words are secondary text ("Deck:") and primary text (the level), so the level is the word the eye lands on, as the number was. The marker beside them is decorative: it never carries the level alone, is `aria-hidden` with no `title`, label or number, and holds its lit steps at 3:1 or more in both themes. Lit and unlit steps differ by fill and lightness, never by hue
- No transition between levels is drawn: the level changes with a deal that already changes the cards on the board
- The landing's checkbox pair: Hide scores first, Deck levels directly under it, both between the mode toggle and Start a game on both layouts; phone order: the join form, the divider, the toggle, both checkboxes, Start a game
- Waiting lines: with both options on, "Scores are hidden until the game ends" comes first and "The deck shows as beginning, middle or end" under it, the order of the landing's checkboxes. With one option on, its line alone, as v13 draws Hide scores. Both lines share the size, weight and color of the screen's option lines (Shared: Rules added in v13)
- Player screen Waiting, portrait, two lines: a two-line subtitle under "You're in", 4px under the title, 2px between the lines; the body gap steps from 14px to 12px, so the body is 549px of 553px (4px spare). With one line the gap stays 14px
- Player screen, landscape: the deck line is one 16px line in the scores column, after the Hide scores note and above the footer. Computer: the deck line and the "Room CODE" footer share one centre, the board column's
- Not drawn, derived (arithmetic in Screens): the Waiting screens in landscape and computer keep both lines inside their no-scroll rules; the big screen's 1280×720 hero takes two option lines with 4px spare; at 1920×1080 the hero keeps its height

## Shared: Rules added in v15

Leaving after the game (ticket 123; SPEC, Leaving after the game). Applies to the big screen's Ended state and to every player screen's Game over, whoever is looking, host or not.

- The **Back to the main screen** link (Components > Back to the main screen link) sits directly under Play again, or under the "Ready ✓ · waiting for n more" line once the player has voted, on every game over screen, whether or not the device hovers. Nothing else on either screen changes: no icon, no arrow, no second link
- "Never moves Play again" is read as: Play again keeps its size, colors, place in the order and its primacy as the screen's one primary action; it does not keep its pixel offset. On the three player layouts Play again is the last thing above the footer, so the link lifts it by the link's height (44px); on the big screen and the computer the column is centred, so it rises by half of what the link adds (32px at 1920×1080 and 22px on the computer; 16px at 1280×720). Decided with the owner on ticket 123; the SPEC line is reworded to match
- The link is a plain text link in the existing link role, never a quieter gray (a gray link under a filled button reads as a label) and never filled or bordered, so Play again stays the one primary action
- The link's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), the rule of v10 extended to it; its keyboard focus look is on every screen
- The big screen's Ended state steps the link with the window's height, as the rest of the state does (Screens > Big screen)
- The muted text on the dark player footer ("Room CODE", the settings icon) is the v7 `muted` `#7C8390`, as the v7 rule says; the older game over boards still draw `#6B7280` (4.17:1 on `gray-950`), and this file wins

## Shared: Rules added in v16

Accounts (ticket 128; SPEC, Accounts). Applies to the four form pages (the login email step, the code step, the login link page and stats) and to the account line on the landing and the join page. The game screens and How to play show nothing of accounts.

- Every form page takes the one shell (Components > Form page shell): the same nav row, box, heading, sub-line and spacing on all four. Its settings button lives in the box's nav row, not at the window's corner as on the landing and the join page. Since v17 stats is a content page and the name and colors and delete account pages are form pages (Shared: Rules added in v17)
- Content is top-aligned under the nav row, never centred in `main`, so the heading and sub-line keep their place when an error appears: an error pushes only what is under its field. One error shows at a time, under its field
- All four form pages fit the first screen at 375×667 and 1280×800, so the footer sits at the bottom edge with no scroll; the stats page with a long email may grow, and the footer follows (SPEC §8 Byline footer, Where). Since v17 the name and colors page is the one form page that may pass 375×667 (Shared: Rules added in v17)
- The form page buttons have no submitting look: each form is a plain page submit
- The account line stays quieter than every action above it: 14 to 15px text against the 52 to 60px buttons, never a fill or a border. On the landing and the join page a long email (up to 254 characters) stays on one line and ends in an ellipsis, the full email in the element's `title`; on the login steps, the login link page and stats it wraps anywhere (`overflow-wrap: anywhere`) and is never cut
- The v15 link rule extended: a text action that is a button (Log out) takes the link role's look, never a gray, so no text control reads as a label (Components > Log out button)
- Landing desktop: the account line hangs under the actions card outside the grid's centring, so the card and the brand column do not move. Landing phone and join page: the line adds height, and where the content then passes the window the page grows and the footer follows (Screens > Landing, Join page)

## Shared: Rules added in v17

The account pages (tickets 129, 144, 145; SPEC, Accounts) and the settings menu's segments (ticket 143; SPEC §8 Settings menu).

- Stats is a content page (ticket 144): How to play's 944px box and gutters (SPEC §8 Views & UX, Width), How to play's nav row (Components > Content page nav row), the heading 64px under the nav row from 1024px and 40px on phones. A content page is read from the top, not centred on a task, so it takes no 96px drop. The form pages are now the login email step, the code step, the login link page, the name and colors page and the delete account page. Boards `acct-stats-p-dark` and `acct-stats-empty-d-light` stay on the canvas as the 448px page ticket 134 built; `me-stats-d-dark` and `me-stats-p-light` win
- The content page is left-aligned throughout: on stats the name line, Change name and colors, Log out and Delete account start at the box's left edge, each as wide as its text, never a full-width centred block
- Delete account on stats is quieter than Log out by size (14px against 16px) and by coming last, never by a gray: the v15 and v16 link rule holds (Shared: Rules added in v15, v16)
- The Delete account button on the confirm page is filled `red-600` with white text (4.83:1, the same in both themes), the one red button in the app: it is the first action that destroys something for good and cannot be undone, red already means something you lose, it is what players expect on a button that deletes, and the primary blue would read as the page's ordinary go-ahead beside the calm Keep my account link. It stays the one filled button on its page. This adds a meaning to red, "Delete account, the one destructive action", decided by the owner on 2026-12-09 (ticket 129); SPEC §10's red row takes it at triage, and the quote in Shared: Visual rules follows SPEC
- A notice is not an error: news after a redirect (today only "Your account and your stats are deleted." on the landing) takes the panel role with the values text color (Shared: Themes (v6), Notice), never red (something went wrong) and never green (ready, correct, start)
- The name and colors page may pass 375×667 by its bottom padding: the two-line heading, the two-line sub-line and the two-line hint bring it to 684px, so the page scrolls 17px and the footer follows, Save staying on the first screen. A name error or the base error box adds its own height the same way. The exception to v16's "all form pages fit the first screen", which still holds for the login steps, the login link page and the delete account page
- On the preference swatches, three marked leaves the unmarked swatches exactly as at rest, never faded: faded means taken on the join page
- The settings menu's segmented controls size their segments to their labels: each segment is its label plus 12px a side, and the rest of the track is shared equally (Components > Settings menu). The menu stays 304px and narrows below its `max-w-[calc(100vw-2rem)]` cap on viewports under 336px

## Shared: Visual rules

Quoted from `SPEC.md`.

### SPEC §10. Cards and visual system

#### Palette

Two card palettes. Each browser picks one in the settings menu (§8, Settings menu), under **Card colors**:

- **Classic** (the default): Set's own red, green and purple, far apart in hue so they read at a glance. The exact shades come from the design pass (`docs/design-system.md`). Each stays clearly apart from the other two, reads on the card face, and stays apart from the player colors, which already hold a red, a green and a purple of their own (`Player::PRESET_COLORS`).
- **Color-blind**: the IBM colorblind-safe palette, the one every card used before Classic: **Blue** `#648FFF`, **Orange** `#FE6100`, **Magenta** `#DC267F`. It also draws a **color mark** on every card: one small mark per color, the same on every card of that color, so the three colors can be told apart without seeing color at all. The mark never changes the shapes, their number or their shading, the card's other three features, and cannot be mistaken for one of them. It sits inside the card's SVG, so card sizes and every layout stay as they are. Its form and place come from the design pass. Its blue and orange measure 2.91:1 on the card face, just under the 3:1 bar for graphics; they stay as IBM sets them, because this is the palette players already know and the color mark tells the three apart by form, not by contrast.

Card color 0, 1 and 2 (§4, Card) are red, green and purple in Classic and blue, orange and magenta in Color-blind, so a Set is the same Set under both.

- **Stored per browser**, as the theme is (Themes below): a `card_colors` cookie, `colorblind`, path `/`, a year long, SameSite Lax, not HttpOnly so the settings menu can write it. Classic deletes it. Every page the layout renders sends it back with a fresh year while it holds `colorblind`, as the theme's is, and a pick sends it in the same background request as a theme's (§8, Settings menu, The year). The layout renders the choice on `<html>`, so the first paint already has the right colors
- **Never in a broadcast.** Cards render inside Turbo Stream partials shared by every screen in a room (§7), so the `_card` partial draws the same markup for every viewer: the card colors come from CSS keyed on `<html>`, and the color mark is always in the markup, shown only under Color-blind
- **Picking applies at once** to every card on the page, with no reload, as a theme does. Other open tabs take it on their next page load, every kind of page load the theme names (Themes below), from the cookie as it is then
- **Independent of the theme**: each palette, and the color mark, is the same in the dark and light themes
- **Everywhere a card renders**: the big screen board and announcement band, the player screen board, tray and found-set banner, the landing's fanned cards and the How to play diagrams. Words that name a card color follow the setting the same way, both versions in the markup and CSS showing the one that matches: How to play's color captions (red, green, purple or blue, orange, magenta) and its Not a Set example ("two red, one green" or "two blue, one orange")

Card face, the same under both palettes: near-white (`#FAFAFA`). Card border: subtle, `#E5E5E5`. Selected card on the player screen: `ring-4 ring-blue-400 scale-95`, the ring `blue-500` in the light theme (`light:ring-blue-500`). It is the player's own pick: the other screens ring a claimer's picks in the claimer's color instead (§11).

#### Component

Single ERB partial: `app/views/cards/_card.html.erb` taking a `card:` local. Renders an SVG with a `viewBox` of `0 0 200 280`. Inside:

- Rounded rect background.
- Stack of `card.number + 1` shapes (1, 2, or 3) centered vertically.
- Each shape is one of:
  - **Oval**: ellipse.
  - **Squiggle**: a fixed `<path>` with the canonical Set squiggle curve (hardcoded).
  - **Diamond**: rotated square (rhombus path).
- Shading:
  - **Solid**: `fill=color`.
  - **Outline**: `fill=none stroke=color stroke-width=5`.
  - **Striped**: `fill="url(#stripes-#{color}-#{suffix})"`, a 40° hatch of 3.5px lines on a 7px pitch. Each SVG defines its own `<pattern>`, with an id unique to that rendered SVG, never to the card alone: the same card can appear twice on one page, and a browser resolves `url(#id)` to the first element with that id, so a duplicate inside a hidden element paints the shape empty. A copy made in the browser (the player screen tray, §11) gets fresh ids too.

The SVG fills its wrapper; wrappers set the size with a 5:7 aspect ratio. The partial is never restyled, only sized; its colors and color mark follow the card colors setting through CSS alone (Palette above).

- **Big screen grid**: 3 rows flowing into columns, centered, no horizontal scroll at 18 cards. A card takes the largest size at which `cards / 3` columns fit the play area's width and 3 rows the height left between the deck line and the announcement band, with the 24px gap, and never more than `15rem` tall. So the grid stays inside the play area at 12, 15 and 18 cards on every window: it never runs into the rail (the room tile and the scoreboard) or under the announcement band, and it follows the window as it is resized, with no reload. At 1920×1080 the cards keep their `15rem`. History: until ticket 107 the cards were sized by the window's height alone (`min(15rem, (100dvh - 22rem) / 3)`), so on a window narrow for its height (1280×1024 with 15 or 18 cards, 1280×800 with 18, 1280×1080 even with 12) the grid ran past the play area and its cards covered the rail's text.
- **Player screen, portrait**: in every playing state the grid fits the width (`auto-cols-fr`) and shrinks to the height left, so SET! and its pill never leave the screen.
- **Player screen, landscape**: 3 rows flowing into columns, the cards shrinking to fit the board's width and height, with no sideways scroll; at 12 cards they fill the height.
- **Player screen, computer**: 3 rows flowing into columns, sized to the board's width and height, no horizontal scroll at 18 cards.

On the player screen, in every layout, a card takes the largest size at which `cards / 3` columns fit the board's width and 3 rows its height, with a 5px gap on phones and 12px on computer.

Triage 09 rewrote the landscape line in `SPEC.md` to match the v2 card size rule.

#### Visual system

Two themes, dark and light, on every page the app renders (Themes below). In the dark theme the cards are the only bright surfaces. Tailwind default palette plus these tokens in `app/assets/tailwind/application.css`:

- `font-display`: Bricolage Grotesque (Google Fonts link in the layout). Only for display text: wordmark, room code, scores, SET!, headlines, countdown digits. Body copy stays on the default sans.
- `animate-shake`: once, 0.4s. Locked-out player screen panel.
- `animate-arrive`: green outline that holds 1.5s and fades by 3s. Cards dealt by the last replace (`Game#last_dealt`), on the big screen and the player screen board.
- `.found-set-flash`: holds 1.5s, fades by 3s. Correct-claim panels on the big screen and the player screen.
- `muted` (`#7C8390`): dark muted text and dark form placeholders, the one color outside the Tailwind default palette (ticket 46). Light muted text and placeholders stay `gray-500`.

Surfaces, dark theme: page `gray-950`, panels `gray-900`, borders `gray-700`/`gray-800`. Secondary text `gray-400`. The light theme's surfaces, borders and text shades, and the dark muted text and field border shades, come from the design pass (`docs/design-system.md`). Both themes hold the same contrast:

- **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike (the "Room CODE" footer, the big screen's empty band text, "No one yet" and a locked player's entry on its scoreboard, the "/N" of a No Set vote count, the join page's hint under the colors, the tray slot numbers), and the placeholders in form fields, as the white-on-color rules in the meaning table below are. The labels of disabled controls are exempt, as WCAG makes them, and keep the disabled looks `docs/design-system.md` gives
- **A form field's border at rest** at least 3:1 against the field's fill and against the surface around it, because a field sits on a surface close to its fill and its border is all that shows it. Today the room code field on the landing and the name field on the join page

History: until ticket 46, dark muted text was `gray-500` (4.16:1 on `gray-950`, 3.67:1 on `gray-900`) and the dark field border at rest `gray-700` (1.72:1 on `gray-900`); ticket 40 left them so, since it kept dark as built, and deferred them to ticket 46, which raises them to `muted` and `gray-500`.

Each color means one thing everywhere:

| Color | Meaning |
|---|---|
| blue-600 | SET! and primary actions |
| violet-600 | quick game |
| yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
| purple | No Set. It used to be red; red now only means wrong, locked or Delete account |
| red | wrong claim, timeout, lockout, and Delete account, the one destructive action (the confirm page's filled button, Accounts, Deleting an account; decided by the owner, 2026-12-09, ticket 129) |
| green | ready, correct, start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars, the ring on a card another player has picked while their claim runs (§11) and the call's announcement, the big screen's Claiming panel and the other players' status panel and SET! ring (§8). The claimer's own "Your SET!" bar stays yellow: it is their own state, not an announcement to others.

Countdown rings: `r=45` in a 100 viewBox, gray track, colored progress with round caps, rotated -90° so they drain clockwise from the top. Seconds sit inside the ring, or inside the button the ring surrounds.

QR codes: dark modules on a white tile. Inverted codes fail on some phone cameras.

#### Themes

**Dark** is the look every screen had before themes. **Light** puts dark text on light surfaces. Each browser picks one in the settings menu (§8, Settings menu): **Match device** (the default), **Light** or **Dark**. Match device follows the device's light or dark setting (`prefers-color-scheme`), live: switching the device's setting while a page is open switches the page with it. A device that states no preference gets dark.

- **The theme never reaches a broadcast.** Turbo Stream partials (§7) are rendered once for every screen in a room, so nothing in them depends on the viewer's theme: every themed color comes from CSS keyed on `<html>`, never from markup rendered per theme
- **Same in both themes:** the cards (the `_card` partial is never restyled, its near-white face and border included; on light surfaces the design pass may give the card's wrapper an edge so it reads), the card palettes (which one shows is the card colors setting, Palette above, not the theme), the player colors, what each color means (the meaning table above; the light theme may use other shades of the same color for contrast), the QR tile (dark modules on white), the layouts, sizes and animations
- **Every page the app renders** takes the theme: the landing, How to play, the join page, the form pages and the stats page (Accounts), the big screen, the player screen and the byline footer, which uses the light logo colours in the light theme and the dark ones in the dark theme (§8, Byline footer)

`SPEC.md` §10 Themes also holds the `theme` cookie (its fresh year on every page the layout renders, and the settings menu's background request after a pick that has the server send it with its year, ticket 116), the no-flash rule, `color-scheme`, picking a theme applying at once (other tabs on their next page load, `theme-color` included) and the static error pages, which take both themes in Onset's own surfaces and text shades (Screens > Static error pages, v7).

## Components

ERB partials, no component library.

### cards/_card
- `cards/_card`: the card SVG, 200×280 viewBox, sized only by its 5:7 wrapper. v6: its three colors come from CSS keyed on `<html>` (Classic or Color-blind, Shared: Tokens), and it always renders the color mark, which CSS hides under Classic. Face, border, shapes and shading do not change
  - Color mark (v6, Color-blind only): one solid mark per card color, filled in the card's own color, no stroke, never shaded. It sits in the top-left corner and again, turned 180°, in the bottom-right, like a playing card's index, so it reads as a corner label rather than a shape or a count. Each fits a 28-unit box, centred at (22, 20) and at (178, 260), in the free bands above y 40 and below y 240 and clear of the shape stack (x 45 to 155). Points in units from the box centre; the bottom-right copy negates them:
    - Color 0 (blue): a triangle, (0, −14) (14, 12) (−14, 12)
    - Color 1 (orange): a plus, arms 14 long and 9 thick: (−4.5, −14) (4.5, −14) (4.5, −4.5) (14, −4.5) (14, 4.5) (4.5, 4.5) (4.5, 14) (−4.5, 14) (−4.5, 4.5) (−14, 4.5) (−14, −4.5) (−4.5, −4.5)
    - Color 2 (magenta): a five-point star, outer radius 15, inner 6.2, nudged 1.5 down: (0, −13.5) (3.64, −3.52) (14.27, −3.14) (5.9, 3.42) (8.82, 13.64) (0, 7.7) (−8.82, 13.64) (−5.9, 3.42) (−14.27, −3.14) (−3.64, −3.52)
    - About 7.6px at the smallest card (54×76), about 24px on the big screen (171×240)
  - Card wrapper edge (v6, light only): on the wrapper, never inside the partial (Shared: Rules added in v6)
### Pick ring
- Pick ring (v12, tickets 104, 105): the mark on each card another player has picked while their claim runs, on the big screen and every player screen but the claimer's (SPEC §11, Everyone else sees the picks, live). Two `box-shadow` spreads on the card's wrapper, so it follows the wrapper's corner radius (radius plus spread) and the card, its shapes, its colors and its size are never touched and the board never moves. Top first: `0 0 0 {k}px <page>, 0 0 0 {k+w}px <ring>`, where `<page>` is the gap color (Shared: Tokens, Pick ring gap) and `<ring>` the caller's `ring` shade
  - Two parts, because the card face is `#FAFAFA`: a bright ring touching it would fall to 1.6:1 for the light yellow. The page-colored gap flanks the ring, so every ring is 4.31:1 or more on the page in dark and 3.20:1 or more in light (sheet)
  - Widths, scaled to the card:

  | Place | Card | Gap between cards | `k` (gap) | `w` (ring) | Reaches from the card | Half the gap |
  |---|---|---|---|---|---|---|
  | Big screen | 171×240 | 24px | 3px | 6px | 9px | 12px |
  | Computer player screen | 106×148 | 12px | 2px | 3px | 5px | 6px |
  | Phone portrait | 54×76 | 5px | 1px | 2px | 3px | 2.5px |
  | Phone landscape | 55×77 | 5px | 1px | 2px | 3px | 2.5px |

  - On the big screen and the computer two neighboring picked cards keep their rings apart (6px and 2px clear). On a phone two neighboring picked cards' rings overlap by 1px, in one color: the picks of one claim read as one frame, and no card of the neighbor is covered
  - Never on a focusable card: the board is read-only on the screens that draw it (SPEC §8 state 4), so no focus outline competes with it
  - Light card edge (`0 0 0 1px #D1D5DB` and its soft shadow): stays on cards with no ring. A picked card in light shows the gap and the ring in its place: the gap, in `gray-50`, covers the 1px edge and the soft shadow is dropped on that card
  - Blue selected ring (4px, scale 0.95): never on the same screen. The claimer's own screen takes no pick broadcast and draws no pick ring, and every other screen draws no selected ring
  - Green arrival outline (3px): stays against the card, as built, and the pick ring goes outside it past the same gap, from the card out: 3px `green-400` (`green-600` light), `k` px of page, `w` px of ring. The ring is at `k` from the card with no outline and at `3 + k` while the outline shows (the 3-second window), and steps inward 3px when the outline ends, already invisible. On a phone that reaches 3.5px over the neighbor's edge, only while the outline shows. Drawn on `claim-p8-dark` (a teal caller, the hard case: teal against `green-400` is 1.38:1) and zoomed on the sheet
  - A ring on the white card face is under 3:1 for some colors in dark (green 2.01, light yellow 1.59, teal 2.31, cyan 2.20, light green 2.01; red 3.66, purple 4.47 and pink 4.16 pass); the sheet marks those with an asterisk. The gap flanks the ring, so the ring against the page is what counts: a note, not an open color
### games/_ring
- `games/_ring`: big screen countdown ring, size-24, seconds inside
### games/_scoreboard
- `games/_scoreboard`: big screen score rows, sorted by score. v13: in a Hide scores room (while waiting or playing) the rows run in join order, each score is the hidden-score mark (40px at 1920, 30px at 1280, in place of the 48px and 36px scores) and the "Players" heading line carries the "Scores hidden" note (Components > Hidden score, Scores hidden note; Shared: Rules added in v13)
### games/_start_button
- `games/_start_button`: Start game with "n of m ready", or disabled with the reason. v8: the reason "Need a person to play" while every player is a bot, in the disabled gray button with the reason beside it in secondary text at the size of "Need at least 2 players", tied to the button with `aria-describedby` (board `bot-big-botsonly-dark`)
### games/_announcement
- `games/_announcement`: the 9rem announcement band and its tinted panels. Claiming (v12): the caller's shades, not yellow: the `tint` fill, a 2px `ring` edge, the countdown ring's progress, the seconds and the name in `strong`, "is calling SET!" in the primary text color, the bot mark in the name color; rows in Shared: Themes (v6), tinted panels. Refused (v4): the No Set panel's tint, ring and type; the ring counts the block down (`purple-400` progress, `purple-300` seconds), "Alex says there's a Set" in 48px display bold with the name in `purple-400`, "No Set is back when the ring runs out" in 24px `gray-300`, nothing on the right. At 1280px wide the headline wraps onto two balanced lines inside the band, as "Alex called No Set" does. Correct (v13): in a Hide scores room the panel has no "+1", and nothing takes its place: the cards, "Alex found a Set" and the dot keep their size and place, the text left-aligned, as the Wrong panel leaves the "−1"'s space for a player with nothing to lose (Shared: Rules added in v13)
### players/controller/_header
- `players/controller/_header`: header with dot, name and score, on Waiting and Game over. v13: on Waiting in a Hide scores room the score is the hidden-score mark, 24px in portrait (22px in landscape, 28px on computer, following the number); the dot and name do not change. Game over shows the real score
### players/controller/_board_strip
- `players/controller/_board_strip`: the play card grid with the deck line, sized by the card size rule in portrait and landscape. v14: in a Deck levels room the deck line is the level line (Components > Deck level line), in the same slot
### players/controller/_button_ring
- `players/controller/_button_ring`: thin ring around the round SET! button. While someone else claims (v12) it is the countdown: 128px, 5px stroke, progress in the caller's `strong`, track `gray-800` dark and `gray-300` light
### players/controller/_small_ring
- `players/controller/_small_ring`: countdown ring with seconds, any size
### players/controller/_secondary_action
- `players/controller/_secondary_action`: the pill under SET!: No Set, or during a No Set countdown I agree, no Set (filled purple) or the waiting text (outlined purple). v4 variants:
  - refusal pair, while the player may refuse: two equal pills side by side, There's a Set on the left (outlined, 2px `purple-400` border, no fill, white bold text), I agree, no Set on the right (filled `purple-700`, white text). The pair fills its column: portrait the status slot's width (351px at 375, 8px gap, 16px labels), landscape the 9rem column (two 69×44 pills, 6px gap, 13px labels on two lines), computer 248×46 (two 120px pills, 8px gap, 15px labels). SET! does not move. Once this board's refusal is used, the lone I agree, no Set sits as before (220×44 in portrait, centered)
  - blocked No Set, after a refusal: the No Set pill at its usual size (portrait 220×44, landscape 144×44, computer 248×46), disabled, `purple-700` at 35% with `purple-200` text, "No Set in 12 s" with the seconds in display type. The block's seconds show only here, not in the status panel
  - disabled No Set while someone else claims (v6): the same look as blocked No Set, "No Set", in both themes (Shared: Rules added in v6). Light: `purple-100` with `purple-700` text
### players/controller/_submit
- `players/controller/_submit` (v5): the Submit pill in the pill slot during the player's own claim, at the slot's usual size (portrait 220×44, landscape 144×44, computer 248×46), body font 16px/700 (15px in landscape). States:
  - disabled, fewer than 3 picks: `blue-600` at 35% with `blue-200` text, "Submit"
  - enabled, exactly 3 picks: `blue-600`, white text, "Submit", glow `0 0 24px rgba(37, 99, 235, 0.55)` (SET!'s glow without the 8px ring)
  - submitted, from the tap until the resolving broadcast: `blue-600`, white text, disabled, an inline check icon (18px, stroke 3) then "Submitted", `aria-label` "Submitted, waiting for the result". Full strength, not the disabled look, so a frozen screen reads as sent, not as not yet allowed
### players/controller/_scoreboard
- `players/controller/_scoreboard` (v2): the play scoreboard, every player in score order (v13: in join order in a Hide scores room, each score the hidden-score mark, 16px in the portrait chips and the landscape rows, 18px in the computer rows, in the entry's text color on every fill below; the "Scores hidden" note: Components > Scores hidden note). Portrait: chips, 4 per row, at most 2 rows, the Locked tag a red badge on the chip's top-right corner. Landscape and computer: one row per player, the Locked tag inline before the score. Own entry `gray-800` with a `gray-500` border; claiming entry solid `yellow-400` with `gray-950` text; locked entry (v9): the dot at 45% opacity, the name and score at full opacity in muted text on a plain entry (dark `muted` on `gray-900`, 4.65:1; light `gray-500` on white, 4.84:1) and in secondary text on the player's own entry (dark `gray-400` on `gray-800`, 5.77:1; light `gray-600` on `gray-100`, 6.88:1), in the chips and both row layouts; the red Locked tag unchanged. Never the whole entry faded (Shared: Rules added in v9)
### players/controller/_status_panel
- `players/controller/_status_panel` (v2): one fixed slot above SET!, portrait 64px tall, landscape 144×104, computer 248×76. Variants:
  - claim bar: `yellow-400`, ring, "Your SET!", "Tap 3 cards", n/3
  - someone else claiming (v12): the caller's `tint` over the panel surface with a 2px `ring` border, the dot in the player's color, the name bold in `strong`, "is calling SET!" in `gray-300` dark and `gray-700` light; no ring of its own (Shared: Rules added in v12)
  - No Set: `purple-950` with a `purple-500` border, ring, "No Set called by Alex", "n/m agreed"
  - locked out: `red-950` with a `red-600` border, "Wrong! −1" or "Time's up! −1", the "−1" only when a point was lost (SPEC §8 Player screen, state 6), `animate-shake`. v13: in a Hide scores room never the "−1" while the game runs: it reads "Wrong!" or "Time's up!" alone, as for a player with nothing to lose (no board; derived)
  - refused (v4): `gray-900` with a `purple-500` border, laid out as someone else claiming in each layout: the refuser's dot, the name bold and "says there's a Set" in `gray-300`. No ring. `gray-900`, not `purple-950`, so it does not read as a call still running
  - idle: empty, the slot keeps its size
### players/controller/_found_banner
- `players/controller/_found_banner` (v2): `green-950` panel with a `green-500` border, the 3 cards small, the caller's dot, "Alex found a Set" and "+1" in `green-400`. Absolutely positioned over the top of the board area, over the scoreboard in portrait. `pointer-events: none`, `.found-set-flash`. v13: in a Hide scores room no "+1", nothing in its place, the text left-aligned (Shared: Rules added in v13)
### players/controller/_roster
- `players/controller/_roster` (v2): the Waiting roster, two columns, each a dot, the name, "you" for the player and a `green-400` ✓ once ready. v8: a bot's row carries the bot mark after the name, and its ✓ from the start. v10: on the host's own screen a bot's row ends with the remove control after the ✓ (Components > Remove control); the name truncates further, no row height changes
### players/controller/_invite
- `players/controller/_invite` (v2): the room code in display type, "or open onset.joaotorr.es and enter the code" (`join_host`), the link button (Copy link, Copied ✓, Couldn't copy, Share link), a Show QR button and the "Show on a big screen →" text link
### players/controller/_qr_sheet
- `players/controller/_qr_sheet` (v2): overlay `gray-950` at 85%. Portrait: a bottom sheet. Landscape: a centered card, QR on the left, code and Done on the right. Computer: a centered 352px modal. QR on a white tile, 288px in portrait and computer, 300px in landscape, the code under it, Done in `blue-600`
### players/controller/_standings
- `players/controller/_standings` (v2): game over rows, each rank, dot, truncated name, "you" for the player, score. Own row `gray-800` with a `gray-600` border, other rows transparent. Rows 32px portrait, 34px landscape, 44px computer (computer list in a `gray-900` panel)
### Landing mode toggle
- Landing mode toggle (v2): two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-700`, selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`
### Hide scores checkbox
- Hide scores checkbox (v13, ticket 109): "Hide scores until the end", a native checkbox in the Start a game form between the mode toggle and Start a game, unchecked by default, submitting `hide_scores` (SPEC §8 Landing). A 44px row, the whole row the target; 24px box, radius 6, 2px edge; 12px from the box to the 16px label (weight 500, primary text: 16.98:1 dark, 17.74:1 light); 4px inset on both sides, so the box lines up under the toggle's rounded edge. 14px gaps around it on desktop, 10px on the phone, as the form's. Looks, in both themes:
  - Unchecked: edge `gray-500` on the input fill (dark `gray-950`, light white). Dark 3.67:1 on the `gray-900` card and 4.16:1 on its own fill (on the phone page: 4.16:1 on `gray-950`, 3.67:1 on its `gray-900` fill); light 4.84:1 on white and on the card (4.63:1 on the `gray-50` phone page). The field border at rest of Shared: Rules added in v7
  - Checked: `blue-600` fill and edge with a white check (16px, 3.5px stroke): the edge 3.43:1 on the dark card (3.90:1 on the dark phone page), 5.17:1 on white (4.95:1 on the light phone page); the white check on the fill 5.17:1. `blue-600`, the one accent of the form; First to 5 keeps `violet-600` for the mode only
  - Keyboard focus: the focus outline, 2px `blue-500` at 2px offset, around the box (4.83:1 on `gray-900`, 5.48:1 on `gray-950`, 3.68:1 on white, 3.52:1 on `gray-50`); checked takes the same ring
  - The second row of the same kind under it is the Deck levels checkbox (v14, below). Boards `hide-landing-d-dark` (the three looks in both themes in a callout beside the frame) and `hide-landing-p-light`
### layouts/_byline_footer
- `layouts/_byline_footer` (v3): "by joaotorr.es" after `main` on the landing, How to play, the join page and the form pages (v16), never on the big screen or player screen. `gray-400` 14px weight 500 with a 1px red underline; on hover or keyboard focus the dot hops and the domain fades into the logo colours (`--wm-*`), held until the next page load. Styles in `app/assets/tailwind/application.css` (`.byline`, `.wm-*`), fixed across joaotorr.es apps
### Settings button
- Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:
  - Pages (landing, join page, How to play, the form pages since v16, stats) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon
  - Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height
  - Where it sits on each screen: Screens below
### Settings menu
- Settings menu (v6): a popover, 304×278, radius 16, panel fill, strong border, menu shadow, 16px padding, 14px gaps, `role="dialog"`, `aria-label="Settings"`. No overlay and no dimming. With its button in the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Top to bottom:
  - "Settings" (17px/700) with a close button on the right (36×36, × icon, `aria-label="Close settings"`)
  - Fieldset "Theme": legend 12px/600 uppercase, 0.08em tracking, secondary text. A segmented control like the landing mode toggle (track, strong border, radius 14, 4px padding and gap) of three 56px-tall segments, each an 18px icon over a 12px/600 label: Match device (a half-filled circle), Light (a sun), Dark (a moon)
  - Segment widths (v17, ticket 143): each control lays its segments out as `auto` grid columns (`grid-template-columns: repeat(N, auto)`), each segment with 12px side padding and its label on one line, so every segment is at least its label plus 12px a side and the rest of the track is shared equally. At 304px: Match device about 117px (its 78px label about 19px a side), Light about 70px, Dark about 67px; Classic about 120px, Color-blind about 138px. Was three and two equal columns, which left "Match device" almost edge to edge in its 85px segment
  - Width (v17): `width: 304px; max-width: 100%`, so under the button's `max-w-[calc(100vw-2rem)]` cap it narrows on viewports under 336px (288px at 320px); the free space shrinks and is still shared, and no label is squeezed until the menu is under about 259px (a 291px viewport). At 375px the cap is 343px and the menu stays 304px. Height, icons, type, colors, radii and the track's padding and gap are unchanged
  - Fieldset "Card colors": the same control with two segments, Classic and Color-blind, each a 54×16 chip on the card face (`#FAFAFA`) over a 13px/600 label. Classic shows three 9px dots in the Classic red, green and purple; Color-blind shows the three color marks in blue, orange and magenta
  - Each option is a radio. The current choice is the selected segment (dark `gray-700`, light `gray-800`, white text), its radio checked. Keyboard focus: a 2px `blue-500` outline, offset 2px, on the focused segment (boards `s-play-p-picked-light`, `me-settings-theme`)
  - Board `SettingsMenu`, the component every menu board imports (v17: its `focus` prop takes `device`, `light` or `dark`); `me-settings-theme` (each Theme option selected and Match device focused in both themes, and the menu at 375 and 320 wide)
  - Placement: it opens away from its button, right-aligned to it, 8px from it, 12px on the big screen (`mb-3`, 108px from the bottom over the 96px-high corner button, as Screens > Settings button placement gives): below a top-right button (landing, join page, How to play), above a footer or corner button (Screens below). It covers SET! and part of the board while open on the player screen
### Bot mark
- Bot mark (v8): the Lucide-style "bot" glyph (a rounded head with an antenna, two eyes and two ears), inline stroke SVG, 24 viewBox, stroke 2 (2.4 at 11px), round caps and joins, `stroke="currentColor"`. Not decorative: it is the one sign of a bot that does not rely on the name, so it carries accessible text (what it reads: SPEC, AI opponent). Its color and place: Shared: Rules added in v8. Contrast, as a graphic (3:1 bar):
  - `gray-600` light: 7.56:1 on white, 7.23:1 on `gray-50`, 6.8:1 on the `gray-100` own row
  - `gray-400` dark: 7.8:1 on `gray-950`, 6.8:1 on `gray-900`, 5.6:1 on the `gray-800` own entry
  - `gray-950` on the `yellow-400` claim fill: 13.2:1
  - Claiming band (v12): the caller's `strong` on its tint, 4.59:1 or more for every preset (Shared: Tokens, Caller shades), above the 3:1 bar
  - Found-set banner: `gray-400` on `green-950`, 5.8:1; `gray-600` on `green-50`, 7.2:1
- Sizes, per place; the gap to the name is the row's own (4 to 12px):
  - Big screen waiting pills: 26px at 1920 (30px names), 22px at 1280 (24px names), 18px on the small pill (20px names, v10: Screens > Big screen, Waiting pills)
  - Big screen rail scoreboard rows: 26px
  - Big screen announcement band (Claiming, Correct): 44px inline in the 60px headline, `vertical-align: -4px`, between the name and the rest, in the band's name color (Claiming: the caller's `strong` since v12, was `yellow-400` dark and `yellow-800` light; Correct `green-400` dark, `green-700` light)
  - Big screen ended headline: 72px between the name and "wins", in secondary text (the headline stays primary)
  - Big screen podium: 30px under the first place's 36px name, 26px under the 30px names
  - Player screen waiting roster: 14px portrait, 13px landscape, 16px computer
  - Player screen play scoreboard: 11px in portrait chips; 13px in landscape rows, 16px in computer rows, after the truncated name, before the Locked tag (never on a bot) and the score; `gray-950` on the claiming row
  - Status panel (someone else claiming): 16px, 4px closer to the name than the panel's 10px gap
  - Found-set banner: 14px, in secondary text after the name ("Easy bot [mark] found a Set")
  - Winner line: 16px, "★ Hard bot [mark] wins with 9"
  - Standings rows: 14px portrait and landscape, 16px computer
- Portrait chips are 83px wide, so a bot's name truncates there ("Easy…") like any long name; the mark and the dot still tell it apart
### Add-bot control
- Add-bot control (v8): a group of three equal buttons, one per level, Easy, Medium and Hard, each a 2.5-stroke "+" glyph then the level, in the Raised, bordered style of Copy link and Show QR (dark `gray-800`, `gray-700` border, `gray-50` text; light `gray-100`, `gray-300` border, `gray-900` text, 16.12:1). No picker and no open state. What a tap does, its accessible names and its disabled reason's words: SPEC, AI opponent
  - Big screen: a panel tile at the top of the rail while waiting, in the room tile's place (the room tile is hidden while waiting); gone once play starts. Panel, radius 24, padding 20, the light inset edge. "ADD A BOT" label 18px uppercase, 0.1em tracking, secondary text, as "ROOM" and "PLAYERS". Then the three buttons, 56px tall, radius 14, gap 10, 22px semibold, 18px "+". Tile 136px tall, 16px shorter than the room tile, so the rail is no taller while waiting than in play
  - Player screen, host only, while waiting: one row right under the roster, before the invite. The label "Add a bot" in a fixed column on the left, then the three buttons. Portrait: 44px tall, label column 72px, 14px semibold label, 15px buttons, 14px "+", radius 12, gap 8. Landscape: 40px tall, label column 64px, 13px label, 14px buttons, 13px "+", in the roster column. Computer: 48px tall, label column 88px, 16px label and buttons, 16px "+", inside the roster panel
  - Focus: the 2px `blue-500` outline at 2px offset on the focused button (boards `bot-big-botsonly-dark`, `bot-waiting-p-alone-light`)
  - Pressed or pending: none. The action answers 204 and the broadcast adds the bot; the control does not change
  - Disabled, every color taken: all three take the disabled gray button (`gray-800` + `gray-500` dark, `gray-200` + `gray-600` light, 6.10:1; labels exempt), the border set to the fill so nothing resizes, `disabled` and `aria-describedby` on the reason. The reason sits at the right of the big screen tile's label row (18px, secondary) and under "Add a bot" in the player screen's label column (12px, secondary) (boards `bot-big-waiting8-light`, `bot-waiting-p8-dark`)
  - No size moves between states
### Remove control
- Remove control (v10, ticket 48): an icon-only `<button>` on a bot's big screen pill and on a bot's row in the host's own waiting roster; nowhere else, never on a person. Rules: Shared: Rules added in v10. What a tap does, its rate limit and its accessible name's words: SPEC, AI opponent, Removing a bot
  - Glyph: the Lucide-style "x" (`M18 6 6 18M6 6l12 12`), inline stroke SVG, 24 viewBox, stroke 2.5, round caps, `stroke="currentColor"`, `aria-hidden="true"`: the same weight as the add-bot control's "+", so add and remove read as a pair
  - Accessible name: `aria-label="Remove Easy bot"`, the bot's name after "Remove"
  - Place: last in the pill or row, after the ✓. A bot's pill reads dot, name, bot mark, ✓, remove control. On a roster row the ✓ keeps its `margin-left: auto` and the control follows it
  - Box and hit area: a square, transparent at rest, that is both the hit area and what hover and focus draw on, `flex: none`, every size at least 24×24 CSS px (WCAG 2.2 AA, 2.5.8). The negative vertical margins keep a pill at its height; the negative right margin lets the box overhang the pill's padding or the row's right end by its own inner padding, so the glyph sits where the text edge would (on a roster row it ends where a person's ✓ ends):

  | Place | Box and hit area | Glyph | Radius | Margin |
  |---|---|---|---|---|
  | Big screen pill, 30px names (1080px tall and up, as at 1920×1080) | 44×44 | 24px | 12 | `-4px -10px -4px -4px` |
  | Big screen pill, 24px names (under 1080px tall, the built pill sizes) | 36×36 | 20px | 10 | `-2px -8px -2px -4px` |
  | Big screen pill, small size (20px names, Screens > Big screen, Waiting pills) | 28×28 | 16px | 8 | `0 -6px 0 -4px` |
  | Host's player screen, portrait (28px rows) | 28×28 | 14px | 8 | `0 -7px 0 -6px` |
  | Host's player screen, landscape (26px rows) | 26×26 | 13px | 8 | `0 -6px 0 -5px` |
  | Host's player screen, computer (36px rows) | 32×32 | 16px | 8 | `0 -8px 0 -4px` |

  - The phone rows have no room for a 44px target: the roster rows are 28px and 26px tall, 6px and 4px apart, and the control takes the row's full height. The 36×36 control on a 24px pill is derived from the table, not drawn: boards draw the 28×28 and the 44×44
  - Resting: no fill, the glyph in secondary text. Dark `gray-400` `#9CA3AF`: 6.99:1 on `gray-900` (big screen pill, computer roster panel), 7.93:1 on `gray-950` (portrait and landscape roster). Light `gray-600` `#4B5563`: 7.56:1 on white (big screen pill, computer roster panel), 7.23:1 on `gray-50` (portrait and landscape roster)
  - Hover (the big screen and the computer player screen only, none on phones): the box fills with Raised, borderless and the glyph goes to primary text. Dark `gray-800` `#1F2937` fill, glyph white on the big screen (14.68:1), `gray-50` on the player screen (14.05:1). Light `gray-200` `#E5E7EB` fill, glyph `gray-900` `#111827` (14.33:1)
  - Keyboard focus: the 2px `blue-500` outline at 2px offset on the box, glyph as resting. The ring is 3.68:1 on white, 3.52:1 on `gray-50`, 4.83:1 on `gray-900`, 5.48:1 on `gray-950`. On the small pill (34px tall) and on the roster rows the ring passes the pill's or row's edge by 1 to 4px into the gap between rows; nothing moves
  - Pressed, pending, disabled: none. The action answers 204 and the broadcast removes the bot, as the add-bot control. No error state: a refused or stale removal shows nothing
  - No size moves between states. Boards `bot-big-long800-light`, `bot-big-long720-dark`, `bot-big-one-light` (the 1920 callout), `bot-remove-p8-dark`, `bot-remove-l7-light`, `bot-remove-c7-dark`
### Hidden score
- Hidden score (v13, ticket 109): the placeholder for a points number in a Hide scores room while the game is waiting or playing (Shared: Rules added in v13). The eye-off mark, an eye with a slash, inline stroke SVG from the same 24px set as the bot mark and the settings gear, 24 viewBox, stroke 2.5, round caps and joins, `stroke="currentColor"`, one mark at every size. Its box is the number's line box, a square of the number's font size, in the same slot, so nothing shifts when the room ends. Not a dash (reads as zero or empty), dots (read as loading), "?" (reads as an error) or a lock (collides with the Locked tag)
- Accessible name, not drawn: "Score hidden" (`role="img"`), the same fixed string on every use, never a number (SPEC, Hide scores)
- Color: `currentColor`, the row's own text color, held to the 4.5:1 text bar though it is a graphic, because it stands in for text. So no new contrast case: the ratios are the rows' own text ratios
- Sizes, where each is used:

  | Place | Mark | Stands in for |
  |---|---|---|
  | Big screen rail, 1920 | 40px | the 48px score |
  | Big screen rail, 1280 | 30px | the 36px score |
  | Player screen portrait chip | 16px | the 15px score |
  | Player screen landscape row | 16px | the 15px score |
  | Player screen computer row | 18px | the 17px score |
  | Waiting header, portrait | 24px | the 24px score (landscape 22px, computer 28px) |

- Contrast on each row fill (callout on `hide-big-correct-dark`). Dark: big rail plain (white on `gray-950`) 20.13:1; header (`gray-50` on `gray-950`) 19.27:1; plain chip or row (`gray-50` on `gray-900`) 16.98:1; own entry (`gray-50` on `gray-800`) 14.05:1; claiming (`gray-950` on `yellow-400`) 13.15:1; locked plain, `muted` on `gray-900` 4.65:1 (on the rail's `gray-950` 5.28:1); locked own, `gray-400` on `gray-800` 5.77:1. Light: big rail plain and header (`gray-900` on `gray-50`) 16.98:1; plain chip or row (on white) 17.74:1; own (on `gray-100`) 16.12:1; claiming 13.15:1; locked plain, `gray-500` on white 4.84:1 (on the rail's `gray-50` 4.63:1); locked own, `gray-600` on `gray-100` 6.88:1. All at 4.5:1 or more; the claiming row is the same in both themes
- Boards `hide-big-correct-dark` (the callout beside the 1920 frame), `hide-big-waiting-light`, `hide-waiting-p8-dark`, `hide-play-p8-light`, `hide-play-l-dark-found`, `hide-play-c-light`
### Scores hidden note
- Scores hidden note (v13, ticket 109): the same eye-off mark (12 to 18px) and the words "Scores hidden" (SPEC's wording), sentence case, secondary text (dark `gray-400`: 7.93:1 on `gray-950`, 6.99:1 on `gray-900`; light `gray-600`: 7.23:1 on `gray-50`, 7.56:1 on white). The mark beside the words is the placeholder's legend: it is the symbol on the rows, so a placeholder never looks broken. It takes no height anywhere, so it never moves SET!, the pill slot or the board:
  - Big screen rail: on the "Players" heading's own 28px line, right-aligned over the score column, 18px at 1920 and 16px at 1280; at 1280×800 "PLAYERS" (about 100px) and the 16px note (about 130px) share 384px
  - Player screen portrait: 11px on a 14px line, centred, out of flow, 4px below the top of the board's box. With 8 players and 18 cards the 54×76 cards sit 23.5px below the scoreboard, so the note fits above them and no card moves. With fewer players or cards it goes below the scoreboard's last chip row, out of flow, whatever the number of rows (derived, no board)
  - Landscape: 11px, directly under the 8 rows in the scores column, before the deck line (30px spare in that column)
  - Computer: 12px on a 20px line, straddling the scoreboard panel's top border from 14px in, like a fieldset legend, its background the page above the border and the panel below it; the panel keeps its size, so the status panel, SET! and the pill do not move
  - Not on the Waiting screens: the player screen's Waiting has no scoreboard and carries the waiting line (Components > Hide scores line). The big screen's waiting rail has a scoreboard and carries the note (`hide-big-waiting-light`)
### Hide scores line
- Hide scores line (v13, ticket 109): "Scores are hidden until the game ends" with the same eye-off mark beside it (SPEC §8 Big screen, Waiting; Player screen, Waiting)
  - Big screen waiting hero: 16px on a 22px line, semibold, primary text, an 18px mark, the last line of the text column beside the QR, under the rules line. At 1280×800 the text column is 220px against the QR column's 240px, so one line costs no height: the hero keeps its 514px of the 552px play area, 38px for the pills. The cost is the rules line stepping from 20px to 16px in a room with an option line (Shared: Rules added in v13). Room code and QR do not change
  - Player screen Waiting, portrait: 13px on an 18px line, weight 500, body text (`gray-300` dark, `gray-700` light), a 14px mark, 4px under "You're in" as a subtitle of the title, not a flex child of its own, so the header, the invite and the "I'm ready" slot stay fixed. Landscape and computer: the same subtitle at 12px on 16px and 16px on 22px (derived; fit in Screens > Player screen, Waiting)
  - Boards `hide-big-waiting-light`, `hide-waiting-p8-dark`
### Deck levels checkbox
- Deck levels checkbox (v14, ticket 110): "Show the deck as levels", the second row of the Start a game form, directly under the Hide scores checkbox and before Start a game, unchecked by default, submitting `deck_levels=1` (SPEC §8 Landing). The label is SPEC's own phrase: a verb phrase like "Hide scores until the end", so the pair reads as two options of one kind, and it says what the room does, not what the game is. The v13 checkbox in every respect (Components > Hide scores checkbox): 44px row, 24px box, radius 6, 2px edge, 12px to the 16px label (weight 500, primary text), unchecked `gray-500` edge, checked `blue-600` with a white check, the focus outline, the same ratios in both themes. 14px gap above it on desktop, 10px on the phone. Boards `deck-landing-d-light` (Hide scores unchecked, Deck levels checked) and `deck-landing-p-dark` (both checked)
### Deck level marker
- Deck level marker (v14, ticket 110): three bars side by side, ascending, so it reads as a stair and a level; one, two or three lit for beginning, middle, end. A lit step is solid, filled with primary text; an unlit step is hollow, an edge in `gray-500` and no fill. Lit and unlit differ by fill and by lightness, never by hue, and the words repeat the level. No new token
  - Sizes and place:

    | Place | Bars | Heights | Edge | Radius | From the words |
    |---|---|---|---|---|---|
    | Big screen | 10px wide, 5px apart | 14, 22, 30px (30px in the 36px row) | 2.5px | 3px | 12px |
    | Player portrait and landscape | 5px wide, 3px apart | 6, 9, 12px | 1.5px | 1.5px | 8px portrait, 6px landscape |
    | Player computer | 6px wide, 3px apart | 7, 11, 15px | 1.5px | 1.5px | 8px |

  - Accessibility: `aria-hidden="true"`, no `title`, no label, no number. A screen reader reads "Deck: middle" and nothing more (SPEC, Deck levels, Never in the page)
  - Contrast. Dark, on `gray-950`: lit step `gray-50` 19.27:1 (white on the big screen, 20.12:1), unlit edge `gray-500` 4.16:1. Light, on `gray-50`: lit step `gray-900` 16.98:1, unlit edge `gray-500` 4.63:1. The lit steps clear the 3:1 graphic bar by a wide margin; the unlit steps measure 4.16:1 and 4.63:1, so the empty steps still show and the whole scale reads, though no bar requires it of them
  - Boards `deck-big-play-dark` (a callout beside the frame draws the three levels at the big screen's size in both themes, with the ratios) and `deck-play-p8-dark` (a callout draws them at the three player layouts' sizes)
### Deck level line
- Deck level line (v14, ticket 110): in a Deck levels room, "Deck:" in secondary text, the level word, then the marker, in the slot "N cards left in the deck" has in other rooms, in every layout. No transition between levels is drawn

  | Place | "Deck:" | Level word | Marker | Row it sits in |
  |---|---|---|---|---|
  | Big screen, top right | 20px, secondary (dark `gray-400` 7.93:1, light `gray-600` 7.23:1) | 30px display type, bold, primary (dark white 20.12:1, light `gray-900` 16.98:1) | 10px bars | the 36px row, right-aligned, as the count's |
  | Player portrait | 13px, secondary | 13px, weight 600, primary (dark `gray-50` 19.27:1, light `gray-900` 16.98:1) | 5px bars, 12px tall | the 24px slot under the board, centred |
  | Player landscape | 12px, secondary | 12px, weight 600, primary | 5px bars, 12px tall | one 16px line in the scores column, above the footer |
  | Player computer | 14px, secondary | 14px, weight 600, primary | 6px bars, 15px tall | the 28px line under the board, centred, the "Room CODE" footer directly under it |

  - Widths, estimated from the sizes, not measured: the widest level, "Deck: beginning", is about 255px with its marker on the big screen where the count was about 250px, in a row as wide as the play area (about 205px of 744px at 1280px wide, where the line keeps the count's sizes). Portrait about 130px against the count's 145px, in a 351px slot. Landscape about 117px against the 132px column, on one 16px line where the count wrapped to two (up to 31px). Computer about 137px against the count's 168px, in a 696px column
  - Boards `deck-big-play-dark` (1920×1080, dark, level middle), `deck-play-p8-dark` (375×667, dark, level beginning), `deck-play-l-light` (667×375, light, level end), `deck-play-c-dark` (1024×640, dark, level middle)
### Deck waiting line
- Deck waiting line (v14, ticket 110): "The deck shows as beginning, middle or end" with the marker in its scale form as its mark: three hollow steps, no lit one, edge and fill in the line's own text color, so it reads at the text's 4.5:1 and implies no level. The Hide scores line's counterpart (Components > Hide scores line): same size, weight and color, the mark where the eye-off mark is
  - Big screen hero: 16px on a 22px line, semibold, primary text, an 18px mark (bars 4px wide, 2px apart, 8, 13 and 18px tall, 1.5px edge). Under the Hide scores line when both are on
  - Player screen Waiting, portrait: 13px on an 18px line, weight 500, body text (dark `gray-300` 13.66:1, light `gray-700` 9.86:1), a 14px mark (bars 4px, 2px apart, 6, 10 and 14px tall). A subtitle under "You're in" like the Hide scores line, 2px under it when both are on. Landscape 12px on 16px and computer 16px on 22px, derived
  - Boards `deck-big-waiting-light`, `deck-waiting-p8-light`
### Back to the main screen link
- Back to the main screen link (v15, ticket 123): "Back to the main screen", one link reused on the big screen's Ended state and on every player screen's Game over (SPEC, Leaving after the game). A plain `<a>` to the landing, same tab, no confirmation, sans (not the display face), weight 600, underlined, no fill, no border, no icon or arrow. The color is the link role of Shared: Themes (v6), the one the join page's "Use this screen as the big screen instead" and the big screen's "Join from this computer →" use. It always sits on the page ground, never on the `gray-900` standings panel. Telemetry `main_screen_opened` is unchanged by the look
  - Big screen: 24px text on a 40px click box (padding 4px 8px, radius 8), underline 2px with a 6px offset, from 1010px tall up; under 1010px tall 20px text on a 24px click box (padding 0 4px, radius 6), underline 2px with a 4px offset. Gap above it 24px at 1080px tall and up, 16px from 1010 to 1079, 8px under 1010. Dark `blue-400` on `gray-950` 7.92:1, light `blue-700` on `gray-50` 6.41:1
  - Player screen, all three layouts: a block the full width of its column, 44px tall (the touch target for links), text centred, underline 1px with a 4px offset, no gap above it: it starts where the button or the voted line ends. Text 16px portrait, 15px landscape, 18px computer. Dark `blue-300` on `gray-950` 11.17:1, light `blue-700` on `gray-50` 6.41:1 (6.70:1 on white). The 44px target holds on the computer layout too, since the layout follows the viewport and a computer-width window can be a touch screen
  - Hover, only where the device hovers (`@media (hover: hover)`): the color steps one stop and the underline thickens by 1px. Big screen dark `blue-400` to `blue-300` (11.17:1), light `blue-700` to `blue-800` (8.35:1), underline 2px to 3px. Computer player screen dark `blue-300` to `blue-200` (14.17:1), light `blue-700` to `blue-800` (8.35:1), underline 1px to 2px. Portrait and landscape have no hover look
  - Keyboard focus, everywhere: the focus outline, 2px `blue-500`, offset 2px, radius 8 (6 on the 24px big screen box): 5.48:1 on `gray-950`, 3.52:1 on `gray-50`
  - Boards `back-big-ended-1920-dark` (with a callout beside the frame of the link at rest, hovered and focused in both themes, with the ratios), `back-big-ended-720-light`, `back-over-p-dark`, `back-over-l-light`, `back-over-c-dark`
### Form page shell
- Form page shell (v16, ticket 128): the page of `/login`, `/login/code`, `/login/link/:token`, and since v17 `/account/edit` and `/account/delete` (`/stats` left it for a content page in v17), the form class of SPEC §8 Views & UX, Width. The gutter wrapper (`px-5 sm:px-8 lg:px-10`) around a centred 448px box (`mx-auto max-w-md`; 335px at 375 wide). `main` is the viewport-tall column, the byline footer after it
  - Nav row, the first thing in the box, 44px tall: the "Onset" wordmark on the left as a link (display face, 28px, weight 800, -0.04em, primary text, no underline, a 44px tall target; where it leads is ticket 128's Design proposes, as How to play's nav row has the wordmark) and the settings button on the right (Components > Settings button, the 44×44 page size), so it sits at the box's top-right corner (Screens > Settings button placement)
  - Content top-aligned: 40px under the nav row on phones, 96px from 1024px (Shared: Rules added in v16)
  - Page heading: display face, 36px, weight 800, -0.02em, line-height 1.1, primary text, the same at every width
  - Sub-line: 16px, line-height 1.5, body text (`gray-300` 13.66:1 dark, `gray-700` 9.86:1 light), 12px under the heading. An email inside it is weight 600 in primary text and wraps anywhere (`overflow-wrap: anywhere`)
  - Form 32px under the sub-line. The field group (label, 8px, field, then the error line when there is one) has 24px to the button
  - Primary button (Send code, Log in, Save, Continue as NAME on the join page): the join page's Join, the full width of its box or column. 56px, radius 16, `blue-600`, white display text 22px weight 700 (5.17:1); keyboard focus shows the focus outline. No submitting look
  - Destructive button (v17, ticket 129; Delete account on the confirm page): the primary button with a `red-600` fill, white display text 22px weight 700 (4.83:1), the same in both themes, the focus outline as the primary button's (Shared: Rules added in v17)
  - Text link block under a button (Use a different email, Keep my account): the player screen's Back to the main screen block (v15): the full width, 44px tall, text centred, no gap above, 16px weight 600 in the link role (`blue-300` 11.17:1 on `gray-950`, `blue-700` 6.41:1 on `gray-50`), 1px underline at a 4px offset, focus outline radius 8
  - Inline text link (Get a new code; v17 Change name and colors on stats): the same type, color and focus, left-aligned and as wide as its text, 44px tall, 8px under the base error box (Get a new code) or right under the name line, no gap (Change name and colors)
  - Base error box above a form (v17, the name and colors page): 32px under the sub-line, the form 24px under it; radius 12, padding 12px 16px, 1px border, 14px weight 500, line-height 20px, `role="alert"`, the Base error box colors (Shared: Themes (v6))
### Email field
- Email field (v16, ticket 128): label "Email" (the words are ticket 128's Design proposes), 14px, weight 600, body text (13.66:1 dark, 9.86:1 light). One `type="email"` input, `autocomplete="email"`, 56px tall, radius 12, 16px side padding, 18px sans text, no placeholder
  - Fill and text: the input fill, `gray-900` on the phone and `gray-950` from 1024px in dark, white in light; text in primary (16.98:1 on `gray-900`, 19.27:1 on `gray-950`, 17.74:1 on white)
  - At rest: 2px `gray-500` in both themes, the field border at rest (dark 3.67:1 against the `gray-900` fill and 4.16:1 against the `gray-950` page and desktop fill; light 4.84:1 on the white fill, 4.63:1 on the `gray-50` page)
  - Focused: the border stays and the focus outline is added, 2px `blue-500` at a 2px offset (5.48:1 on `gray-950`, 3.52:1 on `gray-50`)
  - Error: the border turns `red-500` dark (5.35:1 on `gray-950`, 4.71:1 on `gray-900`) or `red-600` light (4.62:1). The message 8px under the field, 14px, weight 500, line-height 20px, `red-400` dark (7.28:1 on `gray-950`) or `red-700` light (about 6.2:1 on `gray-50`). The field takes `aria-invalid` and `aria-describedby` to the message. One error at a time: "Enter your email.", "That doesn't look like an email." or the wait ("Try again in 8 minutes", the email kept)
  - Board `acct-login-email-p-dark` (the field focused and with each error in both themes in a callout)
### Login code field
- Login code field (v16, ticket 128): label "Login code" (ticket 128's Design proposes). One input, not six boxes, so it pastes, autofills from `autocomplete="one-time-code"` and clears like any other: `inputmode="numeric"`, `autocomplete="one-time-code"`, `maxlength="6"`, no placeholder
  - The email field's box, fill, border, focus and error, with the room code field's text: display face, 24px, weight 700, letter-spacing 0.24em, tabular figures
  - Errors: "That code didn't work. Check it, or get a new one." and the wait ("Try again in 5 minutes"), each with the typed code kept
  - Board `acct-login-code-d-light` (the field focused, failed and waiting in both themes in a callout)
### Your name field
- Your name field (v17, ticket 145, the name and colors page): label "Your name" (SPEC's words), then the email field's box, fill, border, focus and error in every respect (Components > Email field): 56px, radius 12, 16px side padding, 18px sans text, `maxlength="20"`, no placeholder (the v16 form fields have none; the join page's own name field keeps "Enter your name"). Its error, "Name can't be blank", goes under the field as the email field's do
  - Board `me-name-p-dark` (the name error in both themes in a callout)
### Log out button
- Log out button (v16, ticket 128): a `<button>` in a form posting to `/logout`, drawn exactly as a link in the link role: weight 600, 1px underline at a 4px offset, no fill, no border, focus outline radius 8 (Shared: Rules added in v16)
  - In the landing's account line: 15px, inline, 44px tall
  - At the foot of stats (v17, ticket 144): 16px, line-height 20px, as wide as its text and left-aligned, 44px tall, 32px under the stats block or the empty panel, with Delete account right under it (Components > Delete account link). Was a full-width centred 44px block in the 448px box
### Account line
- Account line (v16, ticket 128): under the landing's actions card and under Join on the join page (SPEC, Accounts, Where an account shows). Never a fill or a border (Shared: Rules added in v16)
  - Guest: one link in the link role, 15px, weight 600, 1px underline at a 4px offset, 44px tall, centred: "Log in to keep your stats" (landing), "Log in to count this game in your stats" (join page)
  - Logged in, landing: two rows, 64px. Row 1 "Logged in as EMAIL", 14px secondary text (7.93:1 dark, 7.23:1 light, line-height 20px), the email in body text at weight 500. Row 2 Your stats (a link) and Log out (Components > Log out button), 15px weight 600, 44px tall, 24px apart, centred
  - Logged in, join page: two 14px secondary lines, "Playing as EMAIL." (the email in body text, weight 500) and "This game counts in your stats.", centred, 40px
  - A long email stays on one line, cut with an ellipsis at the line's width (`white-space: nowrap; overflow: hidden; text-overflow: ellipsis`), the full email in the element's `title`; the line never wraps or grows
  - Keyboard focus: the focus outline, radius 8
  - Boards `acct-landing-d-dark` (the guest line at rest and focused, and a long email, in both themes in a callout), `acct-landing-p-light`, `acct-join-p-dark` (the guest line and the creating browser's foot in both themes in a callout), `acct-join-continue-p-light`
### Stats block
- Stats block (v16, ticket 128): a `<dl>`, Games played, Sets found, Win rate, Fastest claim in that order, with 12px gaps. Since v17 (ticket 144) four across from 640px (tiles 227px in the 944px box, about 135px in the 576px box of a 640px window, where "Fastest claim" and "2.4 s" still fit) and 2×2 below 640px (161px tiles at 335). Was 2×2 at every width; in the 944px box a 2×2 grid of 466px tiles leaves the numbers lost in empty panels
  - Each tile the panel role (`gray-900` with a `gray-800` border dark, white with a `gray-200` border light), radius 16, padding 16px 18px 18px
  - Label (`<dt>`) on top: 14px, weight 500, secondary text (6.99:1 on `gray-900`, 7.56:1 on white)
  - Number (`<dd>`) 8px under it: display face, 40px, weight 700, primary text (16.98:1 dark, 17.74:1 light), tabular figures. In "2.4 s" the "s" is 22px, the same weight, 4px after the number
  - Fastest claim with finished games but no correct Set: words in place of the number ("None yet" as drawn; the words are ticket 128's Design proposes), in body type (20px, weight 600, body text: about 12:1 on `gray-900`, 10.31:1 on white) in place of the number, so it never reads as a time
  - Empty state: one panel of the same role in place of the grid, radius 16, padding 24, 16px body text, line-height 1.5: "No finished games yet. Your stats start with your next game."
  - Boards `me-stats-d-dark` (four across, 1280, v17), `me-stats-p-light` (the empty panel, v17); `acct-stats-p-dark`, `acct-stats-empty-d-light` (the 2×2 grid at 448px as built in ticket 134, with no correct Set yet in both themes in a callout)
### Content page nav row
- Content page nav row (v17, ticket 144): How to play's nav row as built, reused on stats. `flex justify-between`, 44px tall, the first thing in the 944px box; its top 16px from the page on phones and 28px from 1024px, as the form pages'
  - "← Back" at the left: a link to `/`, 44px tall, 14px weight 600 in body text (`gray-300` dark, `gray-700` light), no underline; hover to primary text only where the device hovers; focus outline radius 8
  - At the right: the "Onset" wordmark (display face, 20px, weight 800, -0.04em, primary text, a link to `/`), then the settings button (Components > Settings button, 44×44) 12px after it
  - Boards `me-stats-d-dark` (Back at rest and focused, both themes, in a callout), `me-stats-p-light`
### Name line
- Name line (v17, ticket 145, stats): 24px under the email, `flex-wrap`, at least 28px tall
  - The name: 20px, line-height 28px, weight 700, primary text. With no name, "No name yet": 20px, weight 600, secondary text (`gray-400` 7.94:1 on `gray-950`, `gray-600` 7.23:1 on `gray-50`)
  - The preferred colors after it, 12px on: 14px dots (the player color, full), 6px apart, in their order, an `<ol aria-label="Preferred colors">`, each dot `role="img"` named by its place in the preset order as the name and colors page names its swatches ("Color 6"). No colors: no dots and no gap
  - It wraps, so a 20-character name and three dots fit at 335px
  - Boards `me-stats-d-dark` (Ada, three dots), `me-stats-p-light` ("No name yet"; a name with one dot in a callout)
### Delete account link
- Delete account link (v17, ticket 129, stats): a link to `/account/delete` right under Log out, no gap, in Log out's look at 14px: weight 600, the link role (`blue-300` dark, `blue-700` light), 1px underline at a 4px offset, 44px tall, as wide as its text, left-aligned, focus outline radius 8. Quieter than Log out by size and by coming last, never by a gray (Shared: Rules added in v17)
  - Board `me-stats-d-dark` (at rest and focused, both themes, in a callout)
### Preference swatch grid
- Preference swatch grid (v17, ticket 145, the name and colors page): the fieldset "Preferred colors", `aria-describedby` to its hint
  - Legend "Preferred colors": 14px, weight 600, body text. The hint 4px under it: "Tap up to 3, in order. In a room you get the first one still free.", 14px, line-height 20px, muted text (`muted` `#7C8390` dark, `gray-500` light, both on the page). The grid 12px under the hint
  - The join page's 4×2 grid: 56px tall swatches, radius 12, 12px gaps, each preset at full color (the same under both card colors settings). Each swatch is a visually hidden checkbox in its label, named "Color 1" to "Color 8" by its place in the preset order and, while marked, "Color 4, preference 1" (SPEC Accounts, Name and colors). The checkbox sends nothing: the `color-preferences` controller's hidden `preferred_colors[]` fields carry the tap order
  - Marked: the join page's selected ring (3px page-colored gap, then a 3px ring: white dark, `gray-900` light) and, in place of the ✓, its number 1, 2 or 3 centred in a 24px round badge (Shared: Themes (v6), Preference swatch, marked), display face 14px weight 700. The badge keeps the number legible on every preset, which a white ✓ with a shadow is not on yellow
  - Unmarked: the preset alone. With three marked, the unmarked ones look exactly as at rest (Shared: Rules added in v17) and take `aria-disabled="true"`
  - Keyboard focus: the focus outline, 2px `blue-500` at 2px offset, on any swatch; on a marked one it lies inside the ring
  - Board `me-name-p-dark` (one marked; three marked, none marked and focus on an unmarked and a marked swatch, in both themes, in a callout)
### Landing notice
- Landing notice (v17, ticket 129): one line of news after a redirect, today "Your account and your stats are deleted.". The Notice panel (Shared: Themes (v6)): panel fill with the subtle border, radius 12, padding 12px 16px, 15px weight 500, line-height 22px, values text, no close button. Not red and not green (Shared: Rules added in v17)
  - Place: Screens > Landing, Notice after deleting
  - Board `me-landing-deleted-p-dark` (the whole phone page; the light notice and its place on the 1280 desktop landing in a callout)
### Stimulus controllers
- Stimulus: `card-selection` (picks sent to the server, tray, count, Submit and the freeze after it), `countdown` (rings and seconds), `settings` (v6: the settings button and menu; a pick writes the `theme` and `card_colors` cookies and changes the page at once, then sends both picks in one background `POST /display_preferences` so the server sends each cookie with a fresh year, one request out at a time, writing both cookies again from the page's picks when it fails; every page load takes the picks from the cookies; ticket 116, SPEC §8, Settings menu, The year, and §10, Themes), `color-preferences` (v17, SPEC Accounts, Name and colors: the preference numbers on the swatches and the hidden `preferred_colors[]` fields in tap order)

## Screens

Drawn for v2. Sizes are the boards': portrait 375×667, landscape 667×375, computer 1024×640, landing desktop 1280×800. v6 adds a light board of each screen beside the dark ones, Classic cards unless the board says Color-blind, and the settings button on every screen; the page boards with the byline footer are 375×727 and 1280×860.

### Settings button placement (tickets 40, 41)

- Landing: top-right, phone 20px from the top and 16px from the right, desktop 28px and 32px
- Join page: top-right, 16px and 16px
- How to play: in the nav row, after the "Onset" wordmark, 12px gap
- Stats (v17): as How to play, in the content page nav row after the wordmark (Components > Content page nav row)
- Form pages (v16): in the box's nav row, at its right end, so it sits at the box's top-right corner: 16px from the top and 20px from the right edge on the phone, 28px from the top from 1024px. The phone has no separate place for it
- Player screen, portrait: in the "Room CODE" footer, 8px from the right edge, in every state; the menu opens 8px from the right and 46px from the bottom
- Player screen, landscape: play, on the Room line at the foot of the scores column (that line becomes a 28px row); Waiting, on the Room line under the invite; Game over, on the Room line under Play again and the Back to the main screen link (v15)
- Player screen, computer: play, at the right end of the Room footer under the deck line, on the board column's right edge; the menu opens with its right edge there, 46px from the bottom. Waiting and Game over: 40px from the right of the 32px footer; the menu opens 40px from the right and 48px from the bottom
- Big screen: 56×56, bottom-right, 40px in from both edges, under the rail; the menu opens 40px from the right and 108px from the bottom

### Landing (ticket 08)

- Desktop: brand on the left (wordmark 136px, tagline 24px `gray-300`, three fanned cards with the caption in `gray-400`), actions on the right in a 448px `gray-900` card with a `gray-800` border: the mode toggle, Start a game (`blue-600`, 60px, display type), its sub-line in `gray-400`, a divider, then "Have a room code?", the code field and a `gray-800` Join button
- Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom
- Room not found: "Room not found" in `red-400` under the code field, the field empty with a `red-500` border
- Hide scores checkbox (v13, ticket 109): between the mode toggle and Start a game on both layouts (Components > Hide scores checkbox); phone order: the join form, the divider, the toggle, the checkbox, Start a game. Boards `hide-landing-d-dark` (1280×860, dark, unchecked, with a callout beside the frame of its three looks in both themes) and `hide-landing-p-light` (375×727, light, checked); both keep the byline footer and fit without scroll.
- Landing, Deck levels checkbox (v14, ticket 110): the second row, a 44px row directly under Hide scores (Components > Deck levels checkbox); phone order: the join form, the divider, the toggle, both checkboxes, Start a game. Boards `deck-landing-d-light` (1280×860, light, Hide scores unchecked, Deck levels checked) and `deck-landing-p-dark` (375×727, dark, both checked, default state), both with the byline footer and no scroll. Each row costs 44px plus the 14px form gap on desktop (58px, 116px for both; the figure of 102px v13 gave was a miscount): the card is about 485px tall in 800px of main, so no desktop part moves. On the phone the second row costs 44px plus a 10px gap (54px): the content is 660px of 667px, 7px to spare. With "Room not found" showing it is 686px, 19px over: the page grows to 746px and the footer follows the content (SPEC §8 Byline footer, Where), which is the rule as written; only the fanned cards and the byline sit 19px lower (Open questions). Since v16 the account line makes the phone landing taller than the window in every state (next bullet)
- Account line (v16, ticket 128; Components > Account line). Desktop: 448px wide and centred, hanging 16px under the actions card, absolutely positioned under it outside the grid's centring, so the card and the brand column do not move; logged in it ends about 724px down the 800px `main`. Phone: its own row in the column, right after Start a game's sub-line and before the fanned cards and caption, with the column's 20px gap. Guest: +64px, the content 724px of 667px, 57px over: the page is 784px tall and the footer follows the content, so the fanned cards cross the first screen's edge and the byline is below it. Logged in: +84px, 744px, 77px over, a page of 804px. With "Room not found" showing a further 26px (750px guest, 770px logged in, derived). Boards `acct-landing-d-dark` (1280×860, dark, logged in, both checkboxes unchecked) and `acct-landing-p-light` (375×784, light, guest, the whole page)
- Notice after deleting (v17, ticket 129; Components > Landing notice). Phone: its own row right under the tagline, with the column's 20px gap, so it is read first and stays clear of the settings button; it adds 66px (46px plus the gap), so the guest landing goes from 784px to 850px and the footer follows. Desktop: 448px wide, hanging 16px above the actions card, absolutely positioned outside the grid's centring, as the account line hangs 16px under it, so the card and the brand column do not move; it needs 62px clear above the card (Open questions). Board `me-landing-deleted-p-dark` (375×850, dark, guest, the whole page)

### Join page (ticket 08)

- "Joining room" in `gray-400`, the code at 60px in display type
- Base error (game already started): a `red-950` box with a `red-700` border and `red-200` text, under the code
- Field errors in `red-400` under their field, the field with a `red-500` border
- Color grid 4×2, 56px swatches. Selected: a white ring offset by `gray-950`, with a white ✓. Taken: the preset blended 30% over `gray-950`, the taker's initial in `gray-300` in display type
- Join at the bottom (`blue-600`, 56px). For the creating browser, "Use this screen as the big screen instead" under it as a `blue-300` text link
- Full room (every color taken, triage 08): "This room is full" in the base error box, no swatch selected, Join disabled as `gray-800` with `gray-500` text, as the big screen's disabled Start game. Wins over the join-full board, which shows no message
- Light (v6): selected swatch a `gray-900` ring offset by `gray-50`; taken swatches blended over `gray-50` with the initial in `gray-700` (Shared: Themes (v6))
- Account line (v16, ticket 128; Components > Account line): the last thing in the column's foot stack, 8px under the control above it. Join stays at the foot; the stack grows upward into the gap above the colors, which stays at least 32px at 667 with colors taken and the hint showing. Creating browser: Join, then "Use this screen as the big screen instead" 14px under it as built, then the account line 8px under the link, so the room action stays next to Join and the quietest line sits lowest. With the base error box and the account line the column runs about 40px past 667, so the page grows and the footer follows (derived). Board `acct-join-p-dark` (375×727, dark, logged in, not the creator, "Ada" prefilled, two colors taken, the muted hint)
- Continue (v16, ticket 128): "You're in this room as NAME" (17px, weight 500, body text, NAME in weight 600 primary, centred) and **Continue as NAME** (the Join button's look) replace the whole form, at the foot of the column under the thumb where Join was, the sentence 16px above the button and the account line 8px under it; between them and the code the page is empty. Board `acct-join-continue-p-light` (375×727, light, logged in, already in the room)

### Login, email step (ticket 128)

- `/login`, the form page shell (Components > Form page shell): "Log in to Onset", the sub-line, the email field (Components > Email field), **Send code**. Board `acct-login-email-p-dark` (375×727, dark, default)
- At 1280×860 the code step board's shell with this step's content (derived)

### Login, code step (ticket 128)

- `/login/code`: "Check your email", the sub-line with the email in primary weight 600, the login code field (Components > Login code field), **Log in**, then **Use a different email** as the text link block under the button. Board `acct-login-code-d-light` (1280×860, light, default)
- At 375×727 the email step board's shell; the sub-line wraps to about four lines at 335px and the step still fits the first screen (derived)

### Login link page (ticket 128)

- `/login/link/:token`: "Log in to Onset", "as EMAIL" (the email in primary weight 600, wrapping anywhere) as the sub-line, then **Log in** 32px under it. Over the per-IP try limit (built in ticket 132, derived): the wait ("Try again in 6 minutes") in the same base error box, 24px under the sub-line, above the button, which stays
- Expired, used, replaced or unknown, one look for every case: the heading stays, "This login link has expired or was already used." in the base error box 24px under it (`red-950`, `red-700` border, `red-200` text dark; `red-50`, `red-600` border, `red-800` text light; 15px weight 500), then **Get a new code** as the inline text link 8px under the box. No email, no Log in button
- Board `acct-login-link-p-light` (375×727, light, default, the expired state in both themes in a callout)

### Name and colors (ticket 145)

- `/account/edit`, the form page shell: "Your name and colors" (two lines at 335px), the sub-line "They fill in the join page, so joining a room takes one tap.", then the form 32px under it: the Your name field group (Components > Your name field), 24px to the Preferred colors fieldset (Components > Preference swatch grid), 24px to **Save** (the shell's primary button)
- A first login that claimed a guest Player: its name prefilled and its color marked 1. First time with nothing to claim: the field empty, nothing marked
- The name error under the field; "Pick up to 3 different colors." in the base error box above the form (Components > Form page shell)
- Fit: 684px at 375 wide with the shell's 24px bottom padding, 17px over 667, so the page scrolls and the footer follows; Save stays on the first screen (Shared: Rules added in v17). An error adds its own height
- Desktop 1280×860: the shell's 448px box with this content (derived, not drawn)
- Board `me-name-p-dark` (375×744, dark, Ada prefilled, her color marked 1; the other states in both themes in a callout)

### Delete account (ticket 129)

- `/account/delete`, the form page shell: "Delete your account?" (two lines at 335px), the sub-line with the email in weight 600 primary text wrapping anywhere, then 32px under it **Delete account** (Components > Form page shell, Destructive button) and right under it, no gap, **Keep my account** as the text link block, to `/stats`. No submitting look and no error state. Fits the first screen
- Desktop 1280×860: the shell's 448px box with this content (derived, not drawn)
- Board `me-delete-p-light` (375×727, light; the dark page and both controls focused in both themes in a callout)

### Stats (tickets 128, 129, 144, 145)

- `/stats`, a content page since v17 (Shared: Rules added in v17): the 944px box in the content page gutters, the content page nav row (Components > Content page nav row), then, all left-aligned:
  - "Your stats" as the heading (display face, 36px, weight 800, -0.02em, line-height 1.1, primary text), 64px under the nav row from 1024px, 40px on phones
  - The email 8px under it (16px, weight 500, body text, wrapping anywhere and never truncated: this is the page where the user reads it in full)
  - The name line 24px under the email (Components > Name line), **Change name and colors** right under it as the inline text link (Components > Form page shell)
  - The stats block 32px under the link (Components > Stats block), or the empty panel in its place with no finished game
  - **Log out** 32px under the block or panel, **Delete account** right under it (Components > Log out button, Delete account link)
- Fit: with numbers, a one-line email and the name line the phone page is 660px of 667, so it fits; a long email pushes everything below it down by its extra lines and the footer follows (v16 rule, unchanged)
- Boards `me-stats-d-dark` (1280×860, dark, 23 games, 87 sets, 35%, 2.4 s, Ada with three dots) and `me-stats-p-light` (375×727, light, no finished game, "No name yet"; a long email and a name with one dot in a callout). Until v17: `acct-stats-p-dark` (375×727, dark, 23 games) and `acct-stats-empty-d-light` (1280×860, light, no finished game), the 448px form page ticket 134 built, kept on the canvas as drawn

### How to play (tickets 39, 40, 41)

- First drawn in v6, as the code renders it, in the 944px content box with prose at 65ch that ticket 39 built (SPEC §8 Views & UX, Width): phone and desktop, light and dark (`l-htp-p`, `s-htp-p-dark`, `HowToPlayTh`, `d-htp-d`)
- Top to bottom: the nav row ("← Back", the "Onset" wordmark, the settings button), the header, Every card has four features (four panels), What makes a Set (two green-ringed panels), Almost, but not a Set (a red-ringed panel, then Quick check and Tip on blue tints), Playing Onset (four numbered panels, then No Set on the table? and End of the game), Ready to play?, the byline footer
- Color captions and the Not a Set row name the card colors of the current setting (Shared: Rules added in v6); `cb-htp-d-dark` and `cb-htp-d-light` draw the Color-blind words

### Big screen (tickets 21, 40, 47, 48, 73)

- Drawn in light for every state (`l-big-*`, `BigScreenTh`), and in dark for waiting and ended (`d-big-waiting4`, `d-big-waiting1`, `d-big-ended`), which had no dark board before v6
- The room tile, the player pills and the QR tile get the light inset edge; band panels follow the light tinted panel rows; the podium ★ is `yellow-700` in light
- Bots (v8): `bot-big-waiting8-light` (1280×800, 8 players with 3 bots, add-bot control disabled), `bot-big-botsonly-dark` (bots only, "Need a person to play", add-bot control focused), `bot-big-claiming-light` (Claiming band and rail row of a bot), `bot-big-ended-dark` (a bot wins, a bot on the podium). Waiting: the add-bot tile heads the rail, the Players scoreboard under it. Each board is self-contained and imports no themed component
- `bot-big-waiting8-light` draws the 1280×800 waiting state smaller than 1920: room code 80px, hero text 24px and 20px, pills 24px with 16px dots, Start game 80px tall, rail rows 52px (padding 8px 16px, 36px scores, 6px gaps) so 8 rows fit under the add-bot tile and clear the settings button. The code is the truth for how the built hero and rail shrink; the rail's clearance at 1280: SPEC §8 Big screen, Scoreboard (triage 67). v10: the board draws the hero from before ticket 72 (288px QR, 24px link, 24px pills for 8 players); the built hero and the long-name pills are `bot-big-long800-light` and `bot-big-long720-dark`, which win where they differ. The rail is the same on both
- Waiting pills, the long-name layout (v10, ticket 73): pills stay content-sized and wrap, as built. Two things are added, both keyed on what CSS knows (the window's height and the number of pills), never on measuring names
  - A cap on every pill's width, at every height, so 8 pills never take more rows than the window has room for. Under 1080px tall, half the row: `max-width: calc((100% - <the list's gap>) / 2)`; at 1280px wide the row is 744px, so 369px with the 6px gap, 366px with the built 12px gap; 8 pills take at most 4 rows, 6 pills at most 3. At 1080px tall and up, a third of the row: `calc((100% - 2 × 16px) / 3)`, 450px at 1920×1080 (8 pills at most 3 rows; not drawn, a proposal on ticket 73). Only the name gives (Shared: Rules added in v10)
  - The small pill: 34px tall, 20px semibold text on a 28px line, padding 3px 16px, radius 12, 10px between its parts, dot 14px, bot mark 18px, ✓ 18px, remove control 28×28, 6px between pills across and down (4 rows are 154px). Not-ready pills keep secondary text, the light pill its inset edge. Pills of rooms of up to 6 players keep the built pill (24px text, 16px dot; 48px tall with 12px gaps under 900px, 44px under 768px, rows 6px apart under 800px) with the cap, at most 3 rows. Where it applies, and the 1440×900 step below, SPEC §8 Big screen, Fit decides: the board draws 7 or 8 players on windows under 820px tall (`bot-big-long800-light`, `bot-big-long720-dark`)
  - What each window takes with 7 or 8 players (the play area is the window's height less 248px: two 40px paddings, the 24px gap, the 9rem band; the room for pills is that less the built hero, the two gaps and Start game, computed from `app/views/games/_board.html.erb`, not measured):

  | Window | Play area | Hero, gaps, Start game | Room for pills | Pills | Pill block |
  |---|---|---|---|---|---|
  | 1280×720 | 472px | 224 + 8 + 8 + 64 | 168px | small, cap half | 154px (4 rows) |
  | 1366×768 | 520px | 240 + 20 + 20 + 80 | 160px | small, cap half | 154px |
  | 1280×800 | 552px | 240 + 20 + 20 + 80 | 192px | small, cap half | 154px |
  | 1440×900 | 652px | 300 + 24 + 24 + 80 | 224px | 24px text, 44px tall (6px top and bottom, from 820px to 1009px tall, the size of the up-to-6 pill under 768px), 12px gaps, cap half | 212px |
  | 1280×1024 | 776px | 336 + 32 + 32 + 80 | 296px | as built (24px text, 56px tall, 16px gaps), cap half | 272px |
  | 1920×1080 | 832px | 384 + 48 + 48 + 96 | 256px | as built (30px text, 68px tall, 16px gaps), cap a third | 236px (3 rows) |

  - Where a name truncates: small pill at 1280px wide (cap 369px), a person's name has about 290px once ready and about 313px before, so every 20-character name in ordinary mixed case shows whole at 20px semibold ("Bartholomew Nakamura", the widest drawn, is about 226px) and only a name of wide capitals is cut (twenty W's, about 380px, end in an ellipsis after about 15). A bot's pill has about 234px for its name: "Medium bot 2" (about 129px) shows whole. Built 24px pill, cap half, at 1280px wide (up to 6 players at 1280×800 and 1280×720, 8 at 1280×1024): about 270px for a person's name, so a name wider than about 11em loses its last character or two. 1920×1080, cap a third (450px): about 334px for a person's name at 30px, the same threshold; names of up to 10 characters are untouched and a bot's pill with its remove control (about 400px for "Medium bot 2") fits whole
  - Boards 1 and 2 draw the hero as built (ticket 72): at 1280×800 a 176px QR on a 16px-padded tile, 16px link, 80px code, 80px Start game (36px text) and "6 of 8 ready" at 30px; at 1280×720 a 160px QR, 14px link, 64px code, 64px Start game and 8px gaps. The QR floor of 160px, the one-line link under its tile and the 9rem band stay. The 1280×720 board draws the rail with ticket 71's orientation sizes (12px under the add-bot tile, 6px under the label, 44px rows with 24px names and 30px scores, 4px apart): the code is the truth there
- Claiming in the caller's color (v12, tickets 104, 105): `claim-big-dark` (1920×1080, dark, Classic cards: a purple caller, 12 cards, 5 players, 2 picks ringed, countdown at 11) and `claim-big-bot-light` (light, Color-blind cards: Hard bot `#F1C40F` with its mark in the name color, countdown at 15, 15 cards, its three cards ringed at once). The band is the caller's tint, edge, countdown, seconds and name; the rail's claiming row stays solid yellow; the cards wear the pick ring at the 171×240 size (Components > Pick ring). Self-contained boards, imported by none. They win over `l-big-claiming` and `bot-big-claiming-light`, which still draw the yellow band and no rings (Open questions)
- Waiting after a removal (v10, ticket 48): `bot-big-one-light` draws 1920×1080 with one person left: no bots, Start game disabled with "Need at least 2 players", the add-bot control enabled (the removal freed a color), no remove control anywhere. It centres the play area above the 144px band as the code does (`bot-big-botsonly-dark` centres it in the full height). The remove control at 1920 is the 44×44 one, drawn in the board's callout beside the screen, outside its 1920×1080 frame
- Hide scores (v13, ticket 109): `hide-big-waiting-light` (1280×800, light, waiting, 8 players with long names and 3 bots, add-bot control disabled, from `bot-big-long800-light`): the hero carries "Scores are hidden until the game ends" and the rail's Players scoreboard runs in join order with the hidden-score mark and the "Scores hidden" note; and `hide-big-correct-dark` (1920×1080, dark, Classic cards, 12 cards, 5 players, the Correct panel without "+1", one row Locked), with a callout beside the frame of the mark at every place's size on every row fill in both themes, with the ratios. Self-contained boards, imported by none (Components > Hidden score, Scores hidden note, Hide scores line; Shared: Rules added in v13)
- Fit, 8 players, Hide scores (v13): the hero's text lines after the code take 16px on a 22px line in a room with an option line, the hero keeping its 514px of the 552px play area at 1280×800, so the pills' 154px block has 38px to spare (the Deck levels lines in v14: below). The rail's note adds no height: it is on the "Players" heading's own line, so every row, the add-bot tile and the clearance above the settings button are as built: at 1280×800 waiting the rail ends at y 694 against the button's top at 704 (52px rows, 10px of clearance), and the same at 1280×720 with ticket 71's rows. 1280×720 is not drawn: the claim rests on the note taking no height there
- Big screen, Deck levels (v14, ticket 110): `deck-big-play-dark` (1920×1080, dark, Classic cards, playing, idle with the empty band text, no panel, no rings, 12 cards, 5 players with real scores in score order, one Locked row, Hide scores off, level middle; from `claim-big-dark` with its claim removed; a callout beside the frame, 3020px wide in all, draws the line at beginning, middle and end in both themes with the ratios) and `deck-big-waiting-light` (1280×800, light, waiting, 8 players with long names and 3 bots, both options on, two option lines in the hero, Hide scores first; the rail keeps v13's hidden-score marks and "Scores hidden" note). The deck line is the 36px row's content at the top right, so no card, band or rail row moves (Components > Deck level line). Self-contained boards, imported by none
- Big screen, Fit, two option lines (v14; the first board is drawn, the rest derived). Rules line and both option lines at 16px on 22px with 8px between them. 1280×800 (drawn): the text column is 220 + 30 = 250px against the QR column's 240px, so the hero is 250px (240px with one line): 250 + 20 + 20 + 80 Start game = 370px plus the pills' 154px, 524px of the 552px play area, 28px spare. None of the three lines wraps (the option lines are about 333px and 375px, the rules line about 447px, of a 496px column); if the rules line wrapped, the column would be 272px and the spare 6px. 1280×720: the text column is 64 (scan line, two lines) + 76 (code 64px and its 12px margin) + 34 (rules line) + 30 + 30 = 234px against the QR column's 224px, so the hero grows 10px: 234 + 8 + 154 + 8 + 64 = 468px of 472px, 4px spare, with no room for the rules line to wrap (it measures about 447px of a 512px column, so it does not); with one option line the text column is 204px, no cost. 1920×1080 (24px lines): the text column is 36 + 172 + 56 + 2 × (8 + 32) = 344px, under the QR column's 384px, so the hero keeps its height and the pills their 236px block, 40px spare; the longer line is about 525px of a 992px column
- Big screen, Ended, Back to the main screen (v15, ticket 123): the link under Play again, on every big screen, the host's or not (the built Ended state draws Play again on every big screen). Boards `back-big-ended-1920-dark` (1920×1080, dark, Classic cards, "Alex wins", 5 players, podium of 3, Play again with the link under it; the board is 3020px wide, a callout beside the frame shows the link at rest, hovered and focused in both themes with the ratios) and `back-big-ended-720-light` (1280×720, light, 8 players, a 20-character winner whose headline is drawn wrapped, "MAXIMILIANO WOLFGANG" and "wins"; the podium's first-place name is cut with an ellipsis, "MAXIMILIANO WO…", and the headline carries the full name). Self-contained boards, imported by none (Components > Back to the main screen link; Shared: Rules added in v15)
- Big screen, Ended, Fit with the link (v15; the first two drawn, the rest derived from the boards' line heights, so the build's may differ by a few px). The play area is the window's height less 248px. The gap above the podium and the gap above Play again, as built (ticket 123, corrected in ticket 125): 48px and 56px only where the play area is 90rem (1440px) wide or more and the window is 1080px tall or more (a window about 1976px wide or more); 40px and 44px where the play area is narrower at 1080px tall or more, which includes every 1920×1080 window (its play area is 1384px); 32px and 40px from 900px to 1079px tall; 16px and 20px under 900px tall. 1920×1080: before the link 680px of 832px (the first drawing's 700px assumed 48px and 56px); the link and its 24px gap add 64px, 744px, 88px spare; the column stays centred, so everything in it, Play again included, rises 32px. 1280×720 with a wrapped headline: 472px of area; before the link 434px (28 label, 12, 96 two-line headline, 16, 206 podium, 20, 56 button), 38px spare; the 20px link on its 24px box with 8px above it adds 32px, 466px, 6px spare; nothing existing steps down, the link takes the step-down sizes. With a one-line headline 386px, 418px with the link, 54px spare. 1280×800: area 552px, used 402px (one line) or 450px (two lines), with the link 434px or 482px, 118px or 70px spare. 1366×768: area 520px, same used, 86px or 38px spare. 1440×900: area 652px, used 543px (one line, 60px headline) or 603px (two lines), with the 20px link 575px or 635px, 77px or 17px spare; a 24px link with 16px above it would cost 56px and overflow a wrapped headline by 7px, which is why the 20px step starts under 1010px tall and not under 900px. The link never makes the play area overflow at any height from 720px up, with a one-line or a two-line headline
- Big screen, Ended, a long podium name (v15): a name the 224px podium column cannot hold at 30px bold is drawn on one line with an ellipsis; the headline above always carries the full name (SPEC §8 Big screen, Fit: the winner's name is never cut). Wrapping it to two lines would add 36px to the podium and take the 6px of spare the 1280×720 wrapped case has (Open questions)

### Player screen, Waiting (tickets 10, 47, 48)

- Header, then "You're in", the roster, the invite and I'm ready (`green-700`). Once voted: "Ready ✓ · waiting for n more" as outlined `green-700` text on a 12% `green-700` tint, `green-300` text
- Landscape and computer put the roster and the invite side by side
- Host's screen (v8): the add-bot control's row right under the roster, before the invite in portrait, in the roster column in landscape and inside the roster panel on computer; no page scroll with 8 players in portrait and 7 in landscape and computer (the two-column roster is 4 rows at 7 as at 8). Boards `bot-waiting-p-alone-light`, `bot-waiting-p8-dark`, `bot-waiting-l7-dark`, `bot-waiting-c7-light`. Other players' screens: the roster as those boards draw it, bots with their mark and ✓, and no add-bot row (the roster runs straight into the invite)
- Host alone (v8): `bot-waiting-p-alone-light` draws "Waiting for more players to join…" as plain secondary text centred in the 56px I'm ready slot; the built `waiting-p-1` look wins where it differs. v10: it also stands as the host-alone state after a removal leaves one person, with the add-bot control enabled and no remove control, since no bot is left
- Remove control on the host's roster (v10, ticket 48): a bot's row ends dot, name, bot mark, ✓, remove control (Components > Remove control); the name truncates further, nothing else moves and no row height changes. In portrait (a 164px column) "Easy bot" and "Easy bot 2" still show whole and "Medium bot 2" is cut ("Medium bo…"). No page scroll with the controls: boards `bot-remove-p8-dark` (375×667, 8 players with 3 bots, I'm ready, add-bot control disabled with "Room full", one remove control focused), `bot-remove-l7-light` (667×375, 7 players with 2 bots, add-bot control enabled) and `bot-remove-c7-dark` (1024×640, 7 players with 2 bots, one remove control hovered and one focused). Other players' screens: no remove control and no add-bot row, bots with their mark and ✓ as the v8 boards draw them (no board)
- Hide scores (v13, ticket 109): the header's score is the hidden-score mark and "Scores are hidden until the game ends" is a subtitle under "You're in" (Components > Hidden score, Hide scores line). Board `hide-waiting-p8-dark` (375×667, dark, host, 8 players with 3 bots, voted, add-bot control disabled, remove controls): no page scroll. Landscape and computer, derived from `bot-waiting-l7-dark` and `bot-waiting-c7-light` (7 players, host): landscape's left column has 345px (375 − 6 − 24); the header 32, "You're in" 24, the roster 116, the add-bot row 40, I'm ready 50 and four 10px gaps make 302, so 43px are free and the 12px/16px subtitle, 4px under the title, costs 20px: 23px left, one line (about 252px of the column's 327px). Computer: the roster panel's inner height is 416px; "You're in" 36, the roster 168, the add-bot row 48, I'm ready 56 and three 18px gaps make 362, so 54px are free and a 16px/22px subtitle, 6px under the title, costs 28px: 26px left, 322px wide in a 454px panel. Neither Waiting screen scrolls
- Player screen Waiting, Deck levels (v14, ticket 110): the second line, "The deck shows as beginning, middle or end" (Components > Deck waiting line), under the Hide scores line when both options are on. Board `deck-waiting-p8-light` (375×667, light, host, 8 players with 3 bots, voted, add-bot control disabled, remove controls as v13, both options on): two lines under "You're in", 4px under the title and 2px apart, the body gap 12px for a body of 549px of 553px, no page scroll. Derived, not drawn: landscape (from `bot-waiting-l7-dark`) has 43px free in the 345px column, the first line costs 20px (4 + 16) and the second 18px (2 + 16), so 5px spare (3px with a 4px gap between the lines), each line one line of about 275px of 327px; computer (from `bot-waiting-c7-light`) has 54px free in the 416px panel, the first line costs 28px (6 + 22) and the second 24px (2 + 22), so 2px spare, one line each of about 358px of 454px, the thinnest margin of any screen: a build must add no pixel to that column. A third line on any Waiting screen would not fit
- The link button's feedback states (Copied ✓, Couldn't copy) stay neutral gray
- The QR sheet is `_qr_sheet`; the "Room CODE" footer stays

### Player screen, during play (ticket 09)

- Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill
- Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column
- Computer: the board on the left; a 248px side column with the scoreboard stacked above the status panel, SET! and its pill
- Deck: "N cards left in the deck" with the board; in a Deck levels room (v14) the deck level line in the same place, in every layout (Components > Deck level line)
- Claiming (mine): portrait, the claim bar takes the status slot and the 3-slot tray and Submit replace SET! and its pill. Landscape and computer: one yellow block replaces the panel and SET!, and Submit takes the pill slot (v5)
- Portrait tray (v5): a 128px row of three 72×101 slots, 14px apart, above the 44px pill slot holding Submit, 4px between, 176px in all, the height SET! and its pill take, so nothing else moves. An empty slot is a dashed `gray-700` box with its number (1, 2, 3) centred in display type, 24px/700 (`text-2xl`), in muted text (dark `#7C8390` since v7, light `gray-500`); a filled slot shows the picked card. Slots fill in pick order
- Submitted (v5): the board's cards are disabled, the three picks keep the selected ring, the tray and the n/3 count stay as at 3/3, the countdown ring keeps draining and Submit shows its submitted state. The board never dims, at 3 picks or after the tap
- Someone else claiming: the disabled SET! shows the seconds large with a small "SET!" label under them, inside the caller's ring (v12: progress in the caller's `strong`, was yellow). The status panel and the board's rings are in the caller's color too (Shared: Rules added in v12; Components > Pick ring). v12 boards, each self-contained and winning over the older `play-*-other` and `l-play-*-other` boards, which draw yellow and no rings: `claim-p8-dark` (375×667, dark, Classic, 8 players, 18 cards, a teal caller, 3 picks ringed, one also carrying the green arrival outline and two other cards the outline alone, countdown at 9), `claim-l-light` (667×375, light, Classic, a green caller, 1 pick, countdown at 14) and `claim-c-dark` (1024×640, dark, Color-blind, a cyan caller, 2 picks, countdown at 7)
- Read-only boards (someone else claiming, No Set, locked out) are not dimmed
- A bot claiming (v8, `bot-play-p8-other-dark`): its chip solid yellow with a `gray-950` mark, the status panel "Hard bot [mark] is calling SET!", the other bots' chips with the mark. v12: the panel and the SET! ring are in the bot's own color and its three cards are ringed from the broadcast that opens its claim (`claim-big-bot-light` draws it on the big screen)
- Caller shade samples (v12): `claim-colors-sheet` (1440×5344) is the source of the rule: the formula, the ring at the three card sizes in both themes with the arrival stack, and for each of the 8 player colors in dark and light side by side the band sample, the status panel with SET! ring, the pick ring on the six card colors, the ratios and the shade values
- No Set countdown, may refuse (v4): the No Set status panel, SET!, and the refusal pair in the pill slot. Locked out at the same time: the No Set panel keeps the status slot, since the call is the news; SET! shows the lockout ring with the seconds and "Locked", as in Locked out, and the chip shows the Locked tag
- No Set blocked after a refusal (v4): idle with the refused status panel and the blocked No Set pill; SET! stays round blue and enabled
- Found-set banner: in portrait it covers the scoreboard for its 3s; the board under it shows the replaced cards with the arrive outline
- Hide scores (v13, ticket 109): the scoreboard in join order with the hidden-score mark and the "Scores hidden" note on each layout (Components > Hidden score, Scores hidden note). Boards `hide-play-p8-light` (375×667, light, idle, 8 players, 18 cards, one own chip, one with the Locked tag), `hide-play-l-dark-found` (667×375, dark, the found-set banner "Alex found a Set" without "+1", the scores column with the note under the rows, one own row, one Locked row) and `hide-play-c-light` (1024×640, light, idle, 8 players, 18 cards, one own row, one Locked row, the note on the panel's top border). The portrait found-set banner is the landscape one narrower, covering the scoreboard and its note for its 3s (derived). Locked rows: muted text with the dot at 45%, the red Locked tag unchanged. Each layout keeps its no-scroll rule with 8 players and 18 cards
- Deck levels (v14, ticket 110): the deck level line replaces the count in the same slot (Components > Deck level line). Boards `deck-play-p8-dark` (375×667, dark, idle, 8 players, 18 cards, Classic cards, Hide scores off with real scores in score order, the viewer Ada with the own chip, one Locked chip in muted text with the dot at 45%, level beginning; a callout beside the frame, 1135px wide in all, draws the line at all three levels in the portrait, landscape and computer sizes, both themes, with the ratios; from `PlayPortraitTh` with the v9 and v11 entries applied), `deck-play-l-light` (667×375, light, idle, both options on, hidden marks and the "Scores hidden" note under the rows, level end) and `deck-play-c-dark` (1024×640, dark, idle, both options on, hidden marks, the note on the panel's top border, level middle). Portrait: the 24px deck slot holds a 16px line, the Hide scores note stays in the board's free band above the cards, nothing moves. Landscape: the scores column is 353px; eight rows 245px, an 8px gap, the note 14px make 267px, the deck line 16px, 4px and the footer 28px make 48px, so 38px spare (30px with the count's two lines); nothing, SET!, the pill slot or the board moves. Computer: the deck line is the 28px slot the count had, the "Room CODE" footer 28px directly under it, both centred in the board column so they share one centre; the note stays on the panel's top border and the panel keeps its size. Each layout keeps its no-scroll rule with 8 players and 18 cards

### Player screen, Game over (ticket 07)

- Header, the rank in display type (64px portrait, 60px landscape, 120px computer), "of N players · P points" in `gray-400`, the winner line, the standings, Play again (`green-700`) or "Ready ✓ · waiting for n more" as on Waiting
- Landscape: rank, winner line and Play again in a 250px left column, the standings on the right
- Computer: a 360px left column, the standings in a `gray-900` panel on the right
- The standings scroll inside themselves when they do not fit; the page never does
- A bot wins (v8, `bot-gameover-p-light`): "★ Hard bot [mark] wins with 9", 8 standings rows with 3 bots, ranks 1, 2, 3, 3, 5, 6, 7, 8
- Back to the main screen (v15, ticket 123): the link directly under Play again, or under the voted line once the player has voted, on all three layouts (Components > Back to the main screen link). It is the 44px block of the link, so Play again, the voted line and everything above rise by 44px (Shared: Rules added in v15); the "Game over" label is drawn on all three boards as built (12px uppercase on portrait and landscape, 14px on computer), which the older game over boards omit. Boards `back-over-p-dark` (375×667, dark, 8 players, 2nd, before voting: Play again, the link, then the "Room CODE" footer with the settings button), `back-over-l-light` (667×375, light, 8 players, 2nd, voted: the voted line, the link, then the Room line with the settings button) and `back-over-c-dark` (1024×640, dark, 8 players, 2nd, before voting: Play again, the link in the 360px column, the settings button staying in the 32px footer). Own row as the game over boards (dark `gray-800` with `gray-600`, light `gray-100` with `gray-400`)
- Game over fit with the link, 8 players (v15, arithmetic on the boards' line heights; the voted and not-voted boxes have the same height). Portrait 375×667: body content 553px (581 less 28 padding); the top block is 136px (16 label, 64 rank, 18, 20, three 6px gaps), two 12px gaps, Play again and the link 100px (56 + 44), so 553 − 136 − 24 − 100 = 293px for a list that needs 8 × 32 + 7 × 4 = 284px: all 8 rows show with no inner scroll, 9px spare on this arithmetic. As built it is 289px, so 5px spare (the arithmetic ran 4px long; measured in ticket 126), and the 12px gap above the Play again block shrinks to nothing before the list scrolls inside itself, which it then does under about 650px of screen height (about 662px without the shrinking gap). Landscape 667×375: content 345px (375 − 6 − 24); the left column is header 32 + 6 + label 16 + 6 + rank 70 + 6 + 18 + 6 + 20 = 180px, a 6px gap, then the voted line 50 + the link 44 + 2px + the Room line 28 = 124px, 310px, 35px spare (79px before); the standings column is untouched, 8 × 34 + 7 × 4 = 300px. Computer 1024×640: the left column's content is 474px; the centred group was 312px (14 label, rank 114, 22, 28, the 28px gap, button 60, plus 10px gaps) and is 356px with the link, 118px spare; the standings panel is unchanged (428px of 474px); the group is centred, so the rank, winner line and Play again rise 22px, and the settings button stays in the footer

### Static error pages (ticket 42)

- The five pages in `public/` (400, 404, 406 unsupported browser, 422, 500) keep the Rails scaffold's layout, sizes, font, header graphic and messages; only their colors change, to Onset's in each theme. No settings menu, no byline footer, no link, no wordmark (SPEC §10 Themes). Boards: `err-404-p-dark`, `err-404-p-light` (phone 375×667), `err-500-d-dark`, `err-500-d-light` (computer 1280×800, the line break after the first sentence shown); 400, 406 and 422 take the same values
- Layout as the scaffold: one column centred in the viewport (`min-height: 100dvh`), text centred, 2em padding, 1em gaps; the header graphic at most 12em wide (SVG, viewBox 480×172); one paragraph at most 30em wide at 75% of the body size, its first sentence bold; body the system sans stack at `clamp(1rem, 2.5vw, 2rem)`, line height 1.4
- The scaffold's one text color splits in two: the bold first sentence in primary, the rest of the paragraph in body

| Part | Dark | Light |
|---|---|---|
| Page | `gray-950` | `gray-50` |
| Bold first sentence | `gray-50`, 19.27:1 | `gray-900`, 16.98:1 |
| Rest of the paragraph | `gray-300`, 13.66:1 | `gray-700`, 9.86:1 |
| Numerals (the status code in the SVG) | `gray-800`, 1.37:1 | `gray-200`, 1.18:1 |
| Status name (in the SVG) | `red-400`, 7.28:1 on the page, 5.31:1 over the numerals | `red-700`, 6.19:1 on the page, 5.23:1 over the numerals |
| `theme-color` | `#030712` | `#F9FAFB` |

- The numerals take the subtle border role of each theme, as faint as the scaffold's (1.36:1, 1.14:1): a backdrop graphic under the status name, not text. The red status name and the paragraph carry the message, and the page title and the SVG's label name the code. SPEC §10 Themes exempts them from the 4.5:1 text rule (triage 42)

## Known gaps

None

## Open questions

- Answered by the owner on 2026-12-09 (ticket 129): the Delete account button stays filled `red-600`, and red gains the meaning "Delete account, the one destructive action". SPEC §10's red row took it at triage 129, and the quote in Shared: Visual rules with it. Not taken: the primary blue (no new meaning, but an ordinary go-ahead look on a page that cannot be undone) and an outlined red button (a second button style for one page)
- The landing notice on desktop (v17, ticket 129) hangs 16px above the actions card and needs 62px clear above it. The pass did not measure the built card's top at 1280×800, so the build checks the notice clears the window's top there; if it does not, the notice takes the account line's side, under the card, before the account line
- Which 20-character names wrap the big screen headline at 1280px wide (v15, ticket 123)? Not measured, since no render runs on the canvas. By estimate a name of capitals such as "MAXIMILIANO WOLFGANG" is about 660px at 48px extra bold, plus " wins" about 110px, against 744px of play area (1280 − 80 − 40 − 416), so it wraps; a mixed-case name of the same length is about 490px and does not. `back-big-ended-720-light` forces the wrap, so it shows the tight case either way. The build checks which 20-character names wrap before writing the fit tests for them
- A podium name wider than 224px (v15, ticket 123): the board truncates it with an ellipsis on one line (Screens > Big screen, Ended, a long podium name). If the build wraps it instead, the 1280×720 wrapped case loses 36px of its 38px spare and the 20px link no longer fits without a further step-down. SPEC could say which
- Answered by triage 126 in SPEC §8 Player screen, state 8: the portrait game over slack is 5px as built (the boards' 9px ran 4px long), so all 8 rows show at 375×667, and the 12px gap above the Play again block gives first, shrinking to nothing before the standings list scrolls inside itself, never the 44px link
- Answered by triage 109 in SPEC §8 Big screen, Waiting: the waiting hero's rules line steps from 20px to 16px only in a room with an option line, as v13 draws it; a room with no option keeps the built hero. The build takes this one, not the 16px-in-every-room-under-820px rule
- Answered by v14 (ticket 110's design): the headroom for the second lines holds on every screen, as Screens > Landing, Big screen and Player screen, Waiting give it: the landing desktop card grows 116px with both rows (not the 102px v13 gave), the 1280×800 hero 524px of 552px, portrait Waiting 549px of 553px with the body gap at 12px, landscape and computer Waiting 5px and 2px to spare. The one state left open is the next bullet
- Answered by triage 110 in SPEC §8 Byline footer, Where: landing phone, "Room not found" with both options on (not drawn): the content is 686px against 667px, 19px over, so the page grows to 746px and the footer follows the content. Nothing special is built: only the fanned cards and the byline sit 19px lower, a scroll of 19px at most, in a state a user is in for a moment. The alternative, dropping the fanned cards and caption in that state, was not taken
- The Deck levels waiting lines at 1280×720 (v14): the hero grows 10px to 468px of 472px, 4px spare, and the portrait, landscape and computer Waiting screens have 4px, 5px and 2px spare, so a build must add no height to those columns. Nothing drawn: the arithmetic is in Screens > Big screen, Player screen, Waiting
- A hex outside the presets (a room from before ticket 54): the caller shades are checked on the 8 presets only. A very light hex (near white) fails the dark tint's visibility and the light ring's 3:1; a very dark hex fails the dark ring's 3:1 on `gray-950`. Not designed for: for triage to decide whether the build clamps the lightness of an off-preset color (ticket 105's Comments)
- The arrival outline and the pick ring (ticket 104): `animate-arrive` fades to transparent and holds (`forwards`), so its class may stay on a card after the 3 seconds. The ring's extra 3px past the outline must end with the animation, not with the class's removal, or a card dealt earlier keeps a ring 3px further out. A build detail in ticket 104's scope (Components > Pick ring)
- On a phone two adjacent picked cards' rings overlap by 1px (5px gap, 2px ring). A build that prefers no overlap would have to drop the ring to 1.5px, thin on a 54px card; the design keeps the overlap (Components > Pick ring)
- The v12 claiming boards disagree with the older ones on purpose, and win: `l-big-claiming`, `bot-big-claiming-light`, `play-p8-other`, `play-p3-other`, `play-l-other`, `play-c-other`, `l-play-p-other`, `l-play-l-other`, `l-play-c-other` and `bot-play-p8-other-dark` draw the yellow band, panel and SET! ring and no pick rings, and the light band as a solid `#FEFCE8` fill with an `#EAB308` ring, now a 12% alpha tint with the player's darkened ring. The older player boards also show "Ada" as the viewer and locked entries at 45% opacity, which tickets 76 and 91 changed. The next brief that touches a claiming board redraws them
- Answered by triage 67 in SPEC §8 Big screen, Scoreboard: with 8 players the rail ends above the settings button in every state; under 1000px tall its rows take `bot-big-waiting8-light`'s 52px (padding 8px 16px, 36px scores, 6px gaps) and its spacing tightens. As built (a 152px room tile, 72px rows, 8px gaps) the play rail is 856px tall and cut the eighth row off at 1280×800
- The dark Locked out boards (`-wrong`, `-timeup`) still draw the 5-second ring, though lockout is now 3 s when the claim cost a point and 15 s otherwise (ticket 106; it was 15 s for everyone from ticket 20 to 106). The v6 light boards draw 15 s (12 s left), the length of a claim that cost no point. All the Locked out boards, dark and light, are redrawn in the next brief that touches lockout, with the ring at the right length and "−1" only when a point was lost (SPEC §8 Player screen, state 6)
- Answered by triage 40, then by v7: dark muted text (`gray-500`, 4.16:1 on `gray-950`, 3.67:1 on `gray-900`) and the dark field border at rest (`gray-700`, 1.72:1 on `gray-900`) stayed as built in ticket 40; ticket 46's design pass raises them to `muted` `#7C8390` and `gray-500` (Shared: Themes (v6), Shared: Rules added in v7)
- Answered by triage 42 in SPEC §10 Themes: the static error pages' status code numerals (1.37:1 dark, 1.18:1 light) are a backdrop graphic, not text, so the 4.5:1 text rule does not reach them; the status name, the page title and the graphic's accessible name carry the code
- Answered by triage 41 in SPEC §10 Palette: the Color-blind blue and orange stay at 2.91:1 against the card face, below 3:1 for graphics, as IBM sets them; the color marks keep them apart by form
- Answered by triage 40: the light field border at rest is `gray-500` (4.84:1 on white), not the boards' `gray-400` (Shared: Themes (v6))
- Answered by triage 40: the player screen settings button stays 40×28 (40×32 in the computer Waiting and Game over footers), above the WCAG 2.2 AA 24px minimum; the footer does not grow, so the board keeps its size
- A 20-character name at 1280px wide pushes a big screen headline (No Set, claiming) to three lines and out of the 9rem band. The design tool recommends truncating the name with an ellipsis so the headline stays within two lines. Triage 21 took it for the Refused headline in SPEC §8; the No Set and claiming headlines wait for a request of their own
- Answered by triage 07 in SPEC §8 Player screen > 8. Game over: a tied rank stays a plain "1st", and the winner line reads "★ You win with 7" when the viewer wins, as the code already does. Redraw the -win boards to match in the next brief that touches game over
- Answered by triage 73 in SPEC §8 Big screen, Fit: 1366×768 with 5 or 6 long names (three rows of the built pill, 168px in 160px of room) must fit too, since the fit holds for any room of up to 8; the code chooses how, the 8px row gap under 820px tall being the design tool's suggestion; built as a 6px row gap under 800px tall (ticket 73)
- Answered by triage 73 in SPEC §8 Big screen, Fit: the fit holds at every height from 720px, between the named windows too (740px to 761px, 820px to 887px, and 920px to 999px, where four rows of the built 56px pill are 272px against under 272px of room), so the code moves the hero's and the pills' height steps there, keeping the sizes at the named windows
- Answered by triage 73 in SPEC §8 Big screen, Fit: a window 1080px tall or more but narrow, under about 1770px wide, keeps the cap at a third of the row, so a bot's name truncates there; half the row would make 8 pills four rows of 68px, 320px against 256px of room at 1080px tall

---

## Changelog

- v17, 2026-12-10: ticket 164, the records corrected to SPEC, nothing new designed: the quoted SPEC §10 Palette's `card_colors` cookie gets its fresh year on every page load and the pick's background request (ticket 116), the Themes pointer names the `theme` cookie's renewal and that request, and the `settings` Stimulus controller line says a pick also sends `POST /display_preferences` and every page load takes the picks from the cookies; the rest of the quote matches SPEC again too: the selected card's sentence on the claimer's color, the big screen grid's ticket 107 size rule, and the form pages and stats in Themes' every page (Shared: Visual rules, SPEC §10 Palette, Component, Themes; Components > Stimulus controllers).
- v17, 2026-12-09: ticket 145, the account's name and preferred colors: the name line on stats (the name at 20px, or "No name yet" in secondary text, then the preferred colors as 14px dots in their order) with Change name and colors under it as the inline text link, and the name and colors form page (the Your name field in the email field's look, the join page's 4×2 swatch grid with a marked swatch's number 1 to 3 in a 24px badge inside the selected ring, unmarked swatches unchanged with three marked, the muted hint, Save, the name error and the base error box); the one form page that may pass 375×667, by 17px (Components > Name line, Your name field, Preference swatch grid, Form page shell, Stimulus controllers; Shared: Themes (v6), Preference swatch, marked; Shared: Rules added in v16, v17; Screens > Name and colors, Stats); boards `me-name-p-dark`, `me-stats-d-dark`, `me-stats-p-light`, no token.
- v17, 2026-12-09: ticket 144, stats as a content page: How to play's 944px box and nav row (← Back at the left, the 20px wordmark and the settings button at the right), the heading 64px under the nav row from 1024px and 40px on phones, everything left-aligned, the stats block four across from 640px (2×2 below), Log out as wide as its text; the form page shell no longer covers `/stats`, and `acct-stats-p-dark` and `acct-stats-empty-d-light` stay as the page built (Components > Content page nav row, Stats block, Log out button, Form page shell, Settings button; Shared: Rules added in v16, v17; Screens > Settings button placement, Stats); boards `me-stats-d-dark`, `me-stats-p-light`, no token.
- v17, 2026-12-09: ticket 143, the settings menu's segments sized to their labels: `auto` grid columns with 12px side padding in both the Theme and the Card colors control, so "Match device" has about 19px a side at 304px, and the menu's `max-width: 100%` so it narrows below 336px viewports (Components > Settings menu; Shared: Rules added in v17); the `SettingsMenu` component changed in place, so every menu board follows, and `me-settings-theme`, no token.
- v17, 2026-12-09: ticket 129, deleting an account: the quieter Delete account link under Log out on stats (14px in the link role), the confirm page in the form page shell with the Delete account button filled `red-600`, the one red button, and Keep my account as the text link block (red's new meaning decided by the owner, for SPEC §10 at triage), and the landing notice "Your account and your stats are deleted." in the panel role with values text, never red or green, under the tagline on phones (the guest landing 850px) and 16px above the actions card on desktop (Components > Delete account link, Form page shell, Landing notice; Shared: Themes (v6), Notice; Shared: Rules added in v17; Screens > Delete account, Landing, Stats; Open questions); boards `me-delete-p-light`, `me-landing-deleted-p-dark`, `me-stats-d-dark`, no token.
- v16, 2026-12-08: ticket 128, accounts: the form page shell for the four form pages (a nav row with the "Onset" wordmark and the settings button at the 448px box's top-right corner, top-aligned content 40px under it on phones and 96px from 1024px, a 36px display heading and a 16px body sub-line), the email field and the one-input login code field (56px, the `gray-500` border at rest, the focus outline, `red-500`/`red-600` with the message under the field on an error), the full-width `blue-600` primary button, the text link block and inline text link, Log out as a button drawn in the link role, the account line under the landing's actions card and under Join (a 15px link for a guest; the email in 14px secondary text with Your stats and Log out on the landing, two 14px lines on the join page; a long email cut with an ellipsis), Continue as NAME at the join page's foot, the login link page's expired state in the base error box, and the stats block (a 2×2 grid of panel tiles with 40px display numbers, the empty panel); the phone landing grows 64px (84px logged in) and its footer follows (Components > Form page shell, Email field, Login code field, Log out button, Account line, Stats block, layouts/_byline_footer, Settings button; Shared: Rules added in v16; Screens > Settings button placement, Landing, Join page, Login, email step, Login, code step, Login link page, Stats); nine boards, no token.
- v15, 2026-12-04: ticket 126, the records corrected to the build, nothing new designed: the portrait game over's slack at 375×667 with 8 players is 5px as built, not 9px, so all 8 rows still show, and the 12px gap above the Play again block gives first (it shrinks to nothing before the list scrolls inside itself, from under about 650px of screen height) (Screens > Player screen, Game over, Fit with the link; Open questions).
- v15, 2026-12-04: ticket 125, the records corrected to the build, nothing new designed: the ended big screen's gap above the podium and above Play again are 40px and 44px, not 48px and 56px, wherever the play area is under 90rem wide (every 1920×1080 window), and the 1920×1080 Ended fit arithmetic follows (680px before the link, 744px with it, 88px spare) (Screens > Big screen, Ended, Fit with the link).
- v15, 2026-12-03: ticket 123, a way back to the main screen once the game ends: the Back to the main screen link under Play again (or the voted line) on the big screen's Ended state and on every player screen's Game over, a plain semibold underlined text link in the existing link role (`blue-400`/`blue-700` on the big screen, `blue-300`/`blue-700` on the player screen) with no icon or arrow, a 44px full-width tap target on the player screen and a 40px (24px under 1010px tall) click box on the big screen that steps with the window's height, a hover look only where the device hovers and the focus outline everywhere; Play again keeps its size, look and order and rises as the link is added; the Ended fit and the three Game over no-scroll rules with arithmetic (all 8 rows still show in portrait, 9px spare) (Components > Back to the main screen link, Shared: Rules added in v15, Screens > Big screen, Player screen, Game over); five boards, no token.
- v14, 2026-12-03: ticket 110, the Deck levels option: the landing's second checkbox "Show the deck as levels" (the v13 checkbox, directly under Hide scores), the deck level line "Deck: beginning, middle or end" in the slot "N cards left in the deck" has in every layout (the words in secondary and primary text, no number) with the three-step marker beside it (ascending bars, solid steps lit in primary text and hollow steps unlit in `gray-500`, `aria-hidden`, 10px bars on the big screen and 5 to 6px on the player screen), and the second waiting line "The deck shows as beginning, middle or end" with the marker's hollow scale as its mark, under the Hide scores line; no transition between levels (Components > Deck levels checkbox, Deck level marker, Deck level line, Deck waiting line, players/controller/_board_strip; Shared: Rules added in v14; Screens > Landing, Big screen, Player screen, Waiting and during play); the second option's fit on every screen with arithmetic, and the v13 Open question on headroom answered; eight boards, no token.
- v13, 2026-12-03: ticket 109, the Hide scores option: the landing's "Hide scores until the end" checkbox (a 44px row, 24px box, `gray-500` edge, `blue-600` when checked, the focus outline), the hidden-score mark (an eye-off glyph in the row's text color, 16 to 40px by place, accessible name "Score hidden") in the same slot as every points number on the big screen's rail and the player screen's chips, rows and Waiting header, the "Scores hidden" note that takes no height (on the rail's heading line, in the portrait board's free band, under the landscape rows, on the computer panel's top border), the line "Scores are hidden until the game ends" (a hero text line at 16px on 22px, which steps the rules line from 20px in a room with an option line, and a subtitle under "You're in"), and the Correct panel and found-set banner without "+1", nothing in its place (Components > Hide scores checkbox, Hidden score, Scores hidden note, Hide scores line, games/_scoreboard, games/_announcement, players/controller/_header, _scoreboard, _status_panel, _found_banner; Shared: Rules added in v13; Screens > Landing, Big screen, Player screen, Waiting and during play); eight boards, no token.
- v12, 2026-12-02: ticket 104, the pick ring: a two-part ring (the theme's page color, then the caller's `ring` shade) as two `box-shadow` spreads on the wrapper of each card another player has picked, 3px gap and 6px ring on the big screen, 2 and 3px on the computer, 1 and 2px on the phones, with how it sits with the light card edge, the arrival outline and the blue selected ring, which never shares a screen with it (Components > Pick ring, Shared: Tokens, Pick ring gap, Shared: Rules added in v12); five claiming boards and the colors sheet.
- v12, 2026-12-02: ticket 105, the call's announcement in the caller's color: three shades computed from `Player#color` per theme with `color-mix` (`tint`, `ring`, `strong`), checked on the 8 presets, replacing the yellow of the big screen's Claiming band, the other players' status panel and the SET! ring; scoreboard rows and the claimer's "Your SET!" bar stay yellow (Shared: Tokens, Caller shades, Shared: Themes (v6), Shared: Rules added in v12, Components > games/_announcement, players/controller/_status_panel, players/controller/_button_ring, Bot mark); the SPEC §10 quote's yellow row and player colors line corrected to SPEC; on `claim-colors-sheet` and the five claiming boards.
- v11, 2026-12-02: ticket 113, the records corrected to SPEC, nothing new designed: the Open questions note on the Locked out boards gives the lockout as 3 s when the claim cost a point and 15 s otherwise (ticket 106), and says all the Locked out boards, dark and light, are redrawn in the next brief that touches lockout.
- v11, 2026-12-02: ticket 111, the records corrected to the build, nothing new designed: the locked-out `_status_panel` variant reads "Wrong! −1" or "Time's up! −1" with the "−1" only when a point was lost (Components > players/controller/_status_panel).
- v11, 2026-12-02: ticket 108, parts removed, nothing added: the game ends as the deck empties, so the Deck is empty pills (the big screen's row in the meaning fills, the player screen's deck line), the End game vote in `players/controller/_secondary_action` and the orange meaning row with `orange-700` in the meaning fills are gone (Shared: Rules, Components, Screens > Player screen).
- v10, 2026-11-30: ticket 97, the records corrected to the build, nothing new designed: Waiting pills give the up-to-6 pill's steps as built (48px with 12px gaps under 900px, 44px under 768px, rows 6px apart under 800px) and the 1440×900 row's 44px pill for 7 or 8 players runs from 820px to 1009px tall (Screens > Big screen).
- v10, 2026-11-30: ticket 91, the records corrected to the build, nothing new designed: the play scoreboard's locked entry no longer says the bot mark and "you" take its color, since the play scoreboard shows no "you" and a bot is never locked (Components > Bot mark).
- v10, 2026-11-24: ticket 48, the remove control: an "×" icon button on a bot's big screen pill and on a bot's row in the host's own waiting roster, last after the ✓, transparent at rest in secondary text, a raised borderless fill and primary glyph on hover (where the device hovers), the focus outline on keyboard focus, never red or green, at 44, 36 and 28px on the big screen and 28, 26 and 32px on the host's roster in portrait, landscape and computer, all at least 24px (Components > Remove control, Shared: Rules added in v10, Screens > Big screen, Screens > Player screen, Waiting); the one-person state after a removal; six boards in both themes.
- v10, 2026-11-24: ticket 73, the big screen's waiting pills for long names: a cap on every pill's width (half the row under 1080px tall, a third from 1080px), the name truncating with an ellipsis while the dot, bot mark, ✓ and remove control stay in full, the small 34px pill with 20px text and an 18px bot mark, and what 1280×720, 1366×768, 1280×800, 1440×900, 1280×1024 and 1920×1080 take with 7 or 8 players (Screens > Big screen, Waiting pills; the 18px bot mark in Components > Bot mark), on `bot-big-long800-light` and `bot-big-long720-dark`.
- v9, 2026-11-24: ticket 82, the records corrected to the build, nothing new designed: the portrait tray's empty slot number is 24px (`text-2xl`), as built, not 22px.
- v9, 2026-11-24: ticket 76, a small visual fix, not from a design pass: a locked entry on the player screen's play scoreboard keeps its name and score at full opacity in muted text, secondary on the player's own entry, so both read at 4.5:1 or more in both themes; only the dot stays faded (Components > players/controller/_scoreboard, Shared: Rules added in v9).
- v8, 2026-11-20: ticket 65, the records corrected to SPEC, nothing new designed: the quoted SPEC §10 Visual system matches SPEC again (the `muted` token bullet, the History line's ending) and the Themes pointer names every bullet the quote leaves out.
- v8, 2026-11-20: ticket 47, bots: the bot mark after a bot's name in every place a player's name shows, at each place's size and color (Components > Bot mark, Shared: Rules added in v8); the add-bot control, three level buttons in the raised bordered style, on the big screen's waiting rail and under the host's own waiting roster in every layout, with its focus and disabled states (Components > Add-bot control); Start game's "Need a person to play" in `_start_button`; room left for ticket 48's remove control; ten boards in both themes.
- v7, 2026-11-19: ticket 42, the static error pages in Onset's dark and light: page, the bold first sentence in primary and the rest in body, faint numerals in the subtle border shade and the status name in the red text shade, layout and messages as the scaffold has them (Screens > Static error pages), with boards of 404 on a phone and 500 on a computer in both themes.
- v7, 2026-11-19: ticket 46, dark contrast: the new `muted` token `#7C8390` for dark muted text and placeholders (5.28:1 on `gray-950`, 4.65:1 on `gray-900`), kept a step below secondary; the dark field border at rest `gray-500`; the player screen settings icon following muted; disabled labels and non-field borders as built (Shared: Themes (v6), Shared: Rules added in v7), on the `DarkSheet` board.
- v6, 2026-11-17: ticket 53, the records corrected to the build, nothing new designed: `.byline-footer` holds the dark logo colours in the dark theme and the light ones under the light theme, How to play's 944px box is built, the settings menu opens 12px from the big screen's corner button, and the quoted SPEC §10 Palette matches SPEC again.
- v6, 2026-11-15: ticket 49, the records corrected to the build, nothing new designed: the settings button and menu sit in the `layouts/_settings` partial each page's own view renders, the menu measures 304×278, and on the player screen it opens 46px from the bottom in portrait and computer play, 48px in the computer Waiting and Game over footers.
- v6, 2026-11-15: ticket 40, a light theme and the settings menu: the light value of every surface, border, text and meaning color (Shared: Themes (v6)), the card wrapper's edge and inset panel edges in light, the settings button on every screen and the settings menu with its Theme option, light boards of every screen, the readable disabled No Set pills in both themes.
- v6, 2026-11-15: ticket 41, card colors: the Classic red, green and purple as the default card palette, the Color-blind palette with the color mark in `cards/_card`, the Card colors option in the settings menu, and Color-blind boards of every place a card renders in both themes.
- v5, 2026-10-25: ticket 37, Submit for a claim: `_submit` in the pill slot in every layout (disabled below 3 picks, enabled at 3, submitted after the tap), the portrait tray resized to fit it, the submitted state of the claiming screen and the disabled filled pill rule.
- v4, 2026-10-16: ticket 21, refusing a No Set call: the refusal pill pair and the blocked No Set pill in `_secondary_action`, the refused `_status_panel` variant, the Refused `_announcement` panel, the lockout ring on SET! during a No Set countdown, and the first big screen board.
- v3, 2026-10-16: ticket 24, the byline footer `_byline_footer` and the `--wm-*` logo colours, taken from the cross-app byline brief as built in d7f1cc8, not from a design pass.
- v2, 2026-10-12: ticket 07, game over standings on the player screen in portrait, landscape and computer: `_standings`, own row `gray-800`, Play again on `green-700`.
- v2, 2026-10-12: ticket 08, devices-first landing (mode toggle, one Start a game, phone order) and the join page with the creator's big screen link, field and base errors, and taken swatches blended over `gray-950`.
- v2, 2026-10-12: ticket 09, the player screen during play stands alone in portrait, landscape and a new computer layout: `_scoreboard`, `_status_panel`, `_found_banner`, the card size rule with no landscape sideways scroll, the 128px SET! slot, filled purple pills on `purple-700`.
- v2, 2026-10-12: ticket 10, the waiting invite on every player screen: `_roster`, `_invite`, `_qr_sheet`, I'm ready on `green-700`, neutral Copy link feedback.
- v1, 2026-10-12: taken from the code and SPEC §10 as built at deploy-20261011-1849.
