Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md version 21, 2026-12-11.

# Design brief: the big screen on small windows, phones and tablets, portrait and landscape (ticket 205)

## Context

Onset is a real-time multiplayer version of the card game Set, a Rails and Hotwire web app. Each player plays on their own **player screen** (a phone or a computer); a **big screen** (`/games/:code`) is an optional shared display of the same room, the board, the scores and the announcements, for everyone at the table. The big screen was designed from 1280×720 up only: two columns, the play area and a 26rem rail. Opened on a phone it overlaps its panels and breaks the hero's "Scan to join, or open HOST and enter" one letter per line. The owner wants it to work on a phone and a tablet too, portrait and landscape.

Who looks at these screens: a table of up to 8 players, when the only screen to hand is a phone or a tablet set on the table, or a laptop window split beside another; and the host, who taps Start game, Play again and the bot controls on it.

Glossary terms these screens show: **big screen**, **player screen**, **room** (with its code), **host**, **bot** and its **bot mark**, **add-bot control**, **level control**, **remove control**, **board** (the face-up cards), **claim** (a player's SET! call and the cards it picks), **No Set call**, **refusal**, **lockout** (the red **Locked** tag), **Found Set**, **ready vote** (the ✓), **standings** and the **podium**, **Hide scores** (the hidden-score mark and "Scores hidden"), **Deck levels** (the deck line "Deck: beginning / middle / end"), **settings menu** (**Theme**, **Card colors**).

## What to design

Two new layouts of the big screen, for every window narrower than 1280px or shorter than 720px, down to 360px on its shorter side: **portrait** (narrower than tall, or square) and **landscape** (wider than tall). The viewport alone picks the layout, as the player screen's portrait and landscape do. Every part of the wide layout stays in every state (Spec facts, Small windows); only where each sits and its sizes change. Decide where the rail's contents go (the room tile once play starts, the add-bot tile while waiting, the Players scoreboard with all 8 rows), where the settings button sits and how its menu opens, and the band's height steps by window height.

Draw these six boards, at most six this round. Each is one screen in one state at one width, drawn with the worst case SPEC names: 8 players, 20-character names (mixed case, and one name of wide capitals where a name truncates), 18 cards in play. Name each board with the `small-big-` prefix, as the boards below suggest.

1. `small-big-waiting-p-dark`, **portrait 375×667, dark, waiting**: 8 players with 3 bots, one 20-character person name of capitals, both option lines on (Hide scores and Deck levels), so the hero carries the QR at 160px or more, the **Join from this computer →** link on one line under its tile, "Scan to join, or open HOST and enter" wrapping between words, the room code, the rules line and both option lines; the 8 pills, each bot's with its ✓, level control and remove control; the add-bot control disabled with "Room full"; Start game with "5 of 8 ready"; the Players scoreboard with the hidden-score marks and the "Scores hidden" note; the settings button; no page scroll
2. `small-big-waiting-l-light`, **landscape 667×375, light, waiting**: the same room with one option line (Hide scores) and 2 bots, Start game enabled. The band's step for a window under 500px tall applies (below)
3. `small-big-claiming-p-dark`, **portrait 390×844, dark, playing, claiming**: 18 cards, a caller with a 20-character name (the band's name truncates with an ellipsis so the headline stays within two lines), countdown at 11, one pick wearing the yellow claim border at the card size this layout gives, the caller's rail row solid yellow, one row Locked, the room tile and the "N cards left in the deck" line
4. `small-big-noset-l-light`, **landscape 667×375, light, playing, No Set countdown**: 18 cards, a Deck levels room (the deck level line at middle), "Bartholomew Nakamura called No Set", "Agree on your screen, or find one first", "3/8 agreed", the ring at 9; the band at its short-window step
5. `small-big-ended-p-light`, **portrait 375×667, light, ended**: 8 players, a 20-character capitals winner, the headline wrapped ("MAXIMILIANO WOLFGANG" / "wins"), the podium of three in 2-1-3 order with the first place's name cut with an ellipsis, **Play again**, **Back to the main screen** under it, the Players scoreboard in score order, the settings button
6. `small-big-menu-l-dark`, **landscape 844×390, dark, playing, idle, settings menu open**: 18 cards, Hide scores on (hidden marks in the rail, "Scores hidden" note), the empty band text "Spot a Set? Hit SET! on your screen.", the settings menu open (Theme Dark selected, Card colors Classic) fully inside the window and never moving the board

States not drawn, given as arithmetic in the return under `## New or changed rules`, per layout: the waiting state with no bots and with 2 bots (the two reported broken rows), playing idle, Refused, Correct, Wrong / Time's up, Start game disabled ("Need at least 2 players", "Need a person to play"), and the ended state in landscape. And per window, the fit of every state at 360×640, 640×360, 375×667, 390×844, 667×375, 844×390, 768×1024, 1024×768 and a split laptop window (640×800, and 1280×600, shorter than 720px), with the band's height on each. Where the arithmetic shows a state cannot hold every part without page scroll, say so under `## Open questions` with the options; never drop a part.

No Favicon board: the design system has no Favicon section.

## Spec facts

All from SPEC.md, quoted.

### §8 Big screen (`/games/:code`), the opening paragraph

> Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide, and a tablet or a phone, portrait and landscape (Small windows, below). From 1280×720 up, two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload. The join hero holds the only QR on the screen: once play starts, late joining is blocked, so nothing needs one.

### §8 Big screen, Small windows (the rule this brief draws)

> **Small windows**: a window narrower than 1280px or shorter than 720px, down to 360px on its shorter side (phones from 360×640 and 640×360, the `bin/screens` phones at 375×667, 390×844, 667×375 and 844×390, tablets at 768×1024 and 1024×768, a split laptop window), takes one of two layouts in place of the two columns, chosen by the viewport alone, as the player screen's are: **portrait** (narrower than tall, or square) and **landscape** (wider than tall). Every part the bullets above name stays, in every state: the room tile once play starts, the Players scoreboard with every player's row, the deck line, the board, the announcement band, the waiting hero with its QR, the **Join from this computer →** link and the option lines, the pills with their ✓, bot mark, level and remove controls, the add-bot control, Start game, the ended headline, podium, **Play again** and **Back to the main screen**, and the settings button. Where each sits and its sizes come from the design pass (the design system's Screens > Big screen), as the player screen's layouts do: the 26rem rail, the 14rem podium columns, the 288px QR and the 10rem room code are the wide layout's numbers, not floors. What holds everywhere still holds here, with 8 players of 20-character names and 18 cards, waiting, playing and ended: no page scroll, the cards shrinking to fit (§10, Component); nothing overlaps; no line breaks inside a word, so the hero's "Scan to join, or open HOST and enter" wraps between words or shrinks, never one letter per line; a name that does not fit truncates with an ellipsis, as the rail's rows do, the band's included, so each band panel's headline stays within two lines; the QR is never under 160px. The announcement band keeps one fixed height on a window, so the grid never jumps, but steps down on short windows, under 9rem only where the window is under about 500px tall, the design pass naming the steps: the band needs room for its lines and ring, the QR for a phone to scan it. A window under 360px on its shorter side is not designed for. History: until ticket 205 the big screen was decided from 1280×720 up only, and on a phone it overlapped its panels and broke the hero's text one letter per line.

Ticket 205's triage recorded the same as Decided lines: the 360px floor on the shorter side, portrait and landscape below 1280×720, tablets and split windows included; no page scroll on any window, in any state; every part stays, the wide layout's numbers are not floors; the band keeps a fixed height per window and goes under 9rem only under about 500px tall, the design pass naming the steps, the QR's 160px floor holding everywhere; no line breaks inside a word, names truncate with an ellipsis, band headlines included, each within two lines.

The announcement band in the waiting and ended states: as built it is the band's empty box, holding no text (the empty-band text shows while playing only), and the wide layout keeps its height under the waiting hero and the ended podium. Small windows lists the band among the parts that stay in every state, so keep its box at the window's band height in those states too; if that is what makes a state not fit, raise it under `## Open questions`.

### §8 Big screen, Scoreboard

> **Scoreboard**: rows sorted by score, dot, name, big score. In a Hide scores room the rows run in join order and each score is the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag. With 8 players every row shows in full and the rail ends above the settings button (Settings menu below), waiting, playing and ended alike, on laptops down to 1280×720 and 1366×768 as at 1280×800 and 1920×1080: on a screen under 1000px tall the rows and the rail's spacing shrink, the rows as the design system's 1280×800 board draws them, and under 800px tall they shrink again (shorter rows, smaller names and scores, a tighter room tile), the code choosing the sizes.

### §8 Big screen, Waiting

> **Waiting**: a join hero with a 288px QR (smaller on shorter windows: Fit, below) and, under it, a **Join from this computer →** link that opens the join page in a new tab, for someone playing on the same computer as the big screen. A browser holds one player (one `player_token` cookie), so a second player on that computer needs a private window or another browser. Beside the QR, "Scan to join, or open HOST and enter" and the room code at up to 10rem, shrinking with the viewport so it never runs past the play area into the rail. In a Hide scores room the hero also says "Scores are hidden until the game ends" (Hide scores), where the design pass puts it within the Fit rules below. In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels), placed the same way. The hero's text wraps or shrinks the same way: a room with no game option keeps the hero's text as it is, and only a room with an option line steps its text lines down to make room for it, on 1280×800 and shorter windows (the design system's Screens > Big screen). Player pills with a ✓ once ready, bots included with their bot mark (AI opponent). `#start_button`: **Start game** with "n of m ready" beside it, or disabled with "Need at least 2 players", or with "Need a person to play" when every player is a bot. The **add-bot control** (AI opponent) sits in the waiting state, and each bot's pill carries a **level control** (AI opponent, Changing a bot's level) and a **remove control** (AI opponent, Removing a bot), all shown on every big screen and accepted from the host only, as Start game is.

### §8 Big screen, Playing

> **Playing**: "N cards left in the deck" top right; in a Deck levels room the deck level instead, "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker beside the words, in the same place and with no number (Deck levels). The card grid (§10). Cards dealt by the last replace get a green outline that fades over 3s. While a claim runs, the cards its player has picked wear the yellow border (§11, Everyone else sees the picks, live), then its result's border, green or red (§11, The result on the board).

### §8 Big screen, Announcement band

> **Announcement band**: always 9rem tall from 1280×720 up, shorter only on short windows (Small windows, below), so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen." Otherwise one tinted panel:
>   - Claiming (the caller's color): countdown ring, "Alex is calling SET!". The panel takes the caller's player color (`Player#color`, a bot's included) in place of yellow: the tint, the ring and countdown, the seconds and the name; the other words stay in the neutral text colors. The shades come from the design pass, one per player color and theme, so the name and the seconds hold the text contrast of §10 on the tint for all 8 colors, light yellow, green and teal among them. A color close to a meaning color (a red, green or purple player) does not change what the panel says: the words do. The scoreboard row keeps solid yellow (Scoreboard above).
>   - No Set (purple): ring, "Alex called No Set", "Agree on your screen, or find one first", and "n/m agreed".
>   - Refused (purple): ring counting the block down, "Alex says there's a Set", "No Set is back when the ring runs out". The name is truncated with an ellipsis so the headline stays within two lines at 1280px wide. Shown for the `NO_SET_TIMEOUT` block after a refusal (§2) while no claim runs (a claim shows the Claiming panel instead), then the empty-band text returns.
>   - Correct (green): "Alex found a Set", "+1", for the found Set's 5 seconds (`Game::RESULT_TIME`), then it fades. No cards: the board shows them, bordered green.
>   - Wrong / Time's up (red): "Alex · Wrong!" or "Alex · Time's up!", under it the reason with the lockout's real length, 3 or 15 seconds (§2 Round flow), and "−1" when a point was lost (`Claim#penalized`), for `Game::RESULT_TIME`. The reason: "Not a Set" for a wrong claim; for a time's up the picks it held, "2 cards picked, not 3", "1 card picked, not 3" or "No cards picked", so the line says what the red border on the board marks. As in "Not a Set · locked out for 3 seconds". No cards: the board shows the picks, bordered red. A claim started meanwhile takes the band at once with its Claiming panel, as the red border clears.
>   - In a Hide scores room the Correct and Wrong panels carry no "+1" or "−1" while the game runs (Hide scores); every other word stays.

### §8 Big screen, Ended

> **Ended**: "Game over", then "Alex wins" or "It's a tie". Podium in 2-1-3 order; bars carry the real rank, so a tie reads #1 #1, and only a sole winner gets the ★. **Play again**, which restarts the room at once whatever the player screens have voted. Under it the **Back to the main screen** link (Leaving after the game), shown on every big screen, the host's or not.

### §8 Big screen, Fit (the wide layout's rules; the ones marked hold on small windows too)

From the Fit bullet, the parts that are not tied to 1280px and up:

> The QR is never under 160px, so a phone still scans it, and the link stays on one line under its tile, no wider than it, whatever the device's sans font: the link's font size is at most its tile's width divided by 13.8, room for a font 15% wider than macOS's (the link measures about 12 times its font size there, 12.7 times in Linux's fallback sans), so the fit goes by the tile's width and never by measuring the text, as the pills' rule below does.

> Each pill shows its whole name where that layout fits it; a name that still does not fit truncates with an ellipsis, as the rail's rows do, while the dot, the ✓, the bot mark, the level control and the remove control always show in full.

> The winner's name is never cut in the headline: a long one wraps the headline to a second line, and the play area still fits. On the ended podium each name takes one line and is cut with an ellipsis where it is wider than its column (14rem, 224px), the bot mark and the points always showing in full, so the podium never grows taller for a long name and the headline above is the one place the whole name shows.

The fit goes by what CSS knows (the window's size and the number of players), never by measuring a name: the Fit bullet says the pill rule "goes by the number of players and the window's height, which the page knows without measuring any text". Keep that for the small layouts.

### §10 Component, Big screen grid

> **Big screen grid**: 3 rows flowing into columns, centered, no horizontal scroll at 18 cards. A card takes the largest size at which `cards / 3` columns fit the play area's width and 3 rows the height left between the deck line and the announcement band, with the 24px gap, and never more than `15rem` tall. So the grid stays inside the play area at 12, 15 and 18 cards on every window: it never runs into the rail (the room tile and the scoreboard) or under the announcement band, and it follows the window as it is resized, with no reload.

On small windows the 24px gap and the 3-row flow are the wide layout's; the design pass may name the gap and the rows for portrait (the player screen's portrait board flows the cards into rows at the full width). Say which under `## New or changed rules`.

### §8 Player screen (the precedent the small layouts follow)

> **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.

> **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.

> **Scoreboard**: ... Portrait fits 8 players in at most two rows.

### §8 Settings menu

> **Opening it**: a settings button with the accessible name "Settings", always in the same place on a screen. On the pages that carry the account links (Accounts, Where an account shows), they sit beside it. Where it sits on each screen and how the menu opens (a sheet, a popover) comes from the design pass. It never moves SET!, the pill slot or the board, and it keeps the player screen's and the big screen's no-page-scroll rules (§8, Player screen; §10 Component)

> **Closing it**: Escape, a tap outside it or its close button. A tap outside only closes the menu and never reaches what it lands on, so it cannot press SET!, pick a card or follow a link: a stray SET! costs a point.

> **The game carries on under it**: an open menu never pauses play. Broadcasts keep updating the board, the scores and the status panel, and the menu stays open

The **Name and colors** link is "not on the big screen or the player screen", so the big screen's menu is the 290px one.

### §8 Byline footer

> The big screen and the player screen have none: they are full-screen views with no page scroll.

### Other limits

- A name is at most 20 characters; a room holds at most 8 players, bots included (§4, §8 Join page)
- A board holds 12 to 18 cards (§2)
- The host's actions (Start game, Play again, adding, changing and removing a bot) answer `204` and the broadcast updates every screen (§5, §7): no pending, error or success state is drawn for them

## Design rules, quoted verbatim from docs/design-system.md v21

### Shared: Tokens

> Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

> Caller shades (v12, tickets 104, 105): three shades computed from `Player#color` (the hex, `C`) by a fixed percentage per theme, so no markup depends on the theme and a room from before ticket 54, whose player may hold any hex, gets the same rule. CSS computes each with `color-mix`, keyed on `<html>` (Shared: Themes (v6)). Drawn and checked on `claim-colors-sheet`:

| Shade | Dark | Light | Used for |
|---|---|---|---|
| `tint` | `color-mix(in srgb, C 10%, transparent)` | `color-mix(in srgb, C 12%, transparent)` | The band's fill and the status panel's fill. An alpha fill, so it sits on what is under it: the page (band) or the panel surface (status panel: `gray-900` dark, white light) |
| `ring` | `C` | `color-mix(in srgb, C 70%, black)` | The band's 2px edge, the status panel's 2px border (v19: no longer the cards' mark: Components > Claim border) |
| `strong` | `color-mix(in srgb, C 70%, white)` | `color-mix(in srgb, C 55%, black)` | The name and the seconds, the countdown progress, the SET! ring's progress |

> Claim border colors (v19, ticket 185), from the Tailwind palette, one per meaning, the light theme taking darker shades for contrast (SPEC §10 Themes). Ratios against the page, then against the `#FAFAFA` face:

| Border | Dark | Light |
|---|---|---|
| Pick (yellow), a claim in progress | `yellow-400` `#FACC15`, 13.2:1, 1.5:1 | `yellow-700` `#A16207`, 4.7:1, 4.7:1 (`yellow-400` or `-500` on `gray-50` is 1.5 to 2.0:1) |
| Found (green), a found Set | `green-500` `#22C55E`, 8.8:1, 2.2:1 | `green-700` `#15803D`, 4.8:1, 4.8:1 |
| Miss (red), a wrong claim or a time's up | `red-500` `#EF4444`, 5.4:1, 3.6:1 | `red-600` `#DC2626`, 4.6:1, 4.6:1 |

### Shared: Themes (v6), the rows these screens use

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
| Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |

| Panel | Dark | Light |
|---|---|---|
| Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |
| Band, Claiming (v12, replaces the yellow band) | the `tint` (10%) over the page, 2px edge in `ring` (`C`), countdown progress, seconds and name in `strong`, track `gray-700`; "is calling SET!" stays primary text; the bot mark takes the name color | the `tint` (12%) over the page, 2px edge in `ring` (`C` 70% + black), progress, seconds and name in `strong` (`C` 55% + black), track `gray-300` |
| Band, No Set and Refused | `purple-500` 10%, `purple-500` ring, name `purple-400`, seconds `purple-300` | `purple-50`, `purple-600` ring, name `purple-700`, seconds `purple-800` |
| Band, Correct | `green-500` 10%, `green-500` ring, `green-400` | `green-50`, `green-600` ring, `green-700` |
| Band, Wrong / Time's up | `red-500` 10%, `red-500` ring, `red-400` | `red-50`, `red-600` ring, `red-700` |
| Big screen Locked pill | `red-500` 15%, `red-400` | `red-100`, `red-700` |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |
| Podium ★ | `yellow-400` | `yellow-700` | 4.70:1 |

| Role | Dark | Light |
|---|---|---|
| Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
| Countdown progress | the caller's `strong` (v12: the Claiming band and the SET! ring while someone else claims), `red-500`, `purple-400` | the caller's `strong`, `red-600`, `purple-600` |
| Countdown track | `gray-800` (player screen), `gray-700` (big screen) | `gray-300` |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Arrive outline, 3px | `green-400` | `green-600` (3.15:1) |
| Card wrapper edge | none | `0 0 0 1px #D1D5DB, 0 1px 3px rgba(3, 7, 18, 0.12)`; v19: dropped on a card wearing a claim border, whose gap covers it |
| Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
| QR tile | white, dark modules | the same, plus the 1px `gray-200` inset edge |
| Shadows | cards `rgba(0, 0, 0, 0.55)`; menu `rgba(0, 0, 0, 0.6)` (the banner's went with it in v19) | cards `rgba(3, 7, 18, 0.16)`, none on a card wearing a claim border (v19); menu 0.18 |

### Shared rules that apply

> - A panel with no border (big screen room tile and player pills, How to play panels, the QR tile) gets a 1px `gray-200` inset edge in light, as a `box-shadow`, so nothing resizes. Panels that already have a border keep it, recoloured

> - The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the "Room CODE" footer row

> - A bot shows the bot mark (Components > Bot mark) right after its name everywhere a player's name shows: big screen pills, rail scoreboard rows, the announcement band, the ended headline and the podium; player screen roster, play scoreboard chips and rows, the status panel (the Set found panel since v19, which replaces the found-set banner), the winner line and the standings. It comes after "you" where both show, and before the ✓, the Locked tag and the score, so it never moves those

> - A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground. Muted on a plain entry, as the big screen's locked row; secondary on the player's own entry, since muted never sits on `gray-800` (dark) or `gray-100` (light). Only the player's dot keeps the 45% fade

> - On a pill or a roster row the name is the only part that gives: it truncates with an ellipsis (`min-width: 0`, one line) while the dot, the bot mark, the ✓ and the remove control are `flex: none` and always show in full. v20: the level control joins them, between the ✓ and the remove control (Shared: Rules added in v20); v21: on the host's roster it is the level meter (Shared: Rules added in v21)

> - The remove control's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), so a tap on a phone leaves no stuck hover look

> - Every points number is replaced by the hidden-score mark (Components > Hidden score), in the same slot and the number's size, so no row, chip, header or panel changes height or position when the room ends: the big screen's rail rows (waiting and playing), the player screen's chips and rows, and the Waiting header. The name, which truncates, absorbs the few pixels of width a one-digit score had

> - The "Scores hidden" note (Components > Scores hidden note) takes no height on any screen: on the heading line (big screen), in the board's free band above the cards (portrait), under the rows (landscape), on the scoreboard panel's top border (computer). Never a new row inside a scoreboard, so it never moves SET!, the pill slot or the board

> - In a Deck levels room the deck line replaces "N cards left in the deck" in the same slot of every layout (the big screen's top right, the player screen's Deck line in portrait, landscape and computer), and no number of cards left shows anywhere on a screen (Components > Deck level line, Deck level marker). No row, board, SET!, pill slot or footer changes size or place in any layout

> - The link's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), the rule of v10 extended to it; its keyboard focus look is on every screen

> - One mark for a claim's cards, the claim border (Components > Claim border), on the big screen and every player screen, the claimer's own included: yellow while the claim runs, then green for a found Set or red for a wrong claim or a time's up. The yellow turns green or red in place: same width, same gap, same cards.

> - The level control (Components > Level control) sits on every bot's big screen pill and on every bot's row in the host's own waiting roster, after the ✓ and before the remove control, never on a person. A bot's pill or row reads dot, name, bot mark, ✓, level control, remove control. It exists only while waiting, as the remove control, so it never moves SET!, the pill slot or the board

> - On the host's roster, portrait, landscape and computer, the level control shows the level as the level meter (Components > Level control, Roster variant), a square holding three rising bars, one, two or three filled for Easy, Medium and Hard, in place of the word. The big screen pill keeps the word.

The last rule is about the player screen's roster; whether the big screen's small layouts keep the word on a bot's pill or take the meter is yours to decide and say.

> QR codes: dark modules on a white tile. Inverted codes fail on some phone cameras.

> - **Same in both themes:** the cards (the `_card` partial is never restyled, its near-white face and border included; on light surfaces the design pass may give the card's wrapper an edge so it reads), the card palettes (which one shows is the card colors setting, Palette above, not the theme), the player colors, what each color means (the meaning table above; the light theme may use other shades of the same color for contrast), the QR tile (dark modules on white), the layouts, sizes and animations

### Components > cards/_card and Claim border

> - `cards/_card`: the card SVG, 200×280 viewBox, sized only by its 5:7 wrapper.

> - Claim border (v19, ticket 185; the v12 pick ring of tickets 104 and 105, recolored): ... Two `box-shadow` spreads on the card's wrapper, so it follows the wrapper's corner radius (radius plus spread) and the card, its shapes, its colors and its size are never touched and the board never moves. Top first: `0 0 0 {k}px <page>, 0 0 0 {k+w}px <border>`, where `<page>` is the gap color (Shared: Tokens, Claim border gap) and `<border>` the pick, found or miss color of the theme (Shared: Tokens, Claim border colors). No scale, the claimer's picks included.
>   - Widths, scaled to the card, the same for all three colors:

| Place | Card | Gap between cards | `k` (gap) | `w` (ring) | Reaches from the card | Half the gap |
|---|---|---|---|---|---|---|
| Big screen | 171×240 | 24px | 3px | 6px | 9px | 12px |
| Computer player screen | 106×148 | 12px | 2px | 3px | 5px | 6px |
| Phone portrait | 54×76 | 5px | 1px | 2px | 3px | 2.5px |
| Phone landscape | 55×77 | 5px | 1px | 2px | 3px | 2.5px |

Name the small layouts' `k` and `w` per card size under `## New or changed rules`.

### Components > games/*

> - `games/_ring`: big screen countdown ring, size-24, seconds inside

> - `games/_scoreboard`: big screen score rows, sorted by score. v13: in a Hide scores room (while waiting or playing) the rows run in join order, each score is the hidden-score mark (40px at 1920, 30px at 1280, in place of the 48px and 36px scores) and the "Players" heading line carries the "Scores hidden" note (Components > Hidden score, Scores hidden note; Shared: Rules added in v13)

> - `games/_start_button`: Start game with "n of m ready", or disabled with the reason. v8: the reason "Need a person to play" while every player is a bot, in the disabled gray button with the reason beside it in secondary text at the size of "Need at least 2 players", tied to the button with `aria-describedby` (board `bot-big-botsonly-dark`)

> - `games/_announcement`: the 9rem announcement band and its tinted panels. Claiming (v12): the caller's shades, not yellow: the `tint` fill, a 2px `ring` edge, the countdown ring's progress, the seconds and the name in `strong`, "is calling SET!" in the primary text color, the bot mark in the name color; rows in Shared: Themes (v6), tinted panels. Refused (v4): the No Set panel's tint, ring and type; the ring counts the block down (`purple-400` progress, `purple-300` seconds), "Alex says there's a Set" in 48px display bold with the name in `purple-400`, "No Set is back when the ring runs out" in 24px `gray-300`, nothing on the right. At 1280px wide the headline wraps onto two balanced lines inside the band, as "Alex called No Set" does. ... v19: the Correct and Wrong / Time's up panels carry no cards; the board shows them, bordered green or red (Components > Claim border). Correct shows "Alex found a Set" and "+1" for `Game::RESULT_TIME`, holding 4s and fading over the last 1s (`.found-set-flash`) (`result-big-correct-light`); Time's up reads "<name> · Time's up!" with the name in the band's red name color, no "−1" for a player at 0 (`result-big-timeup-dark`). A claim started meanwhile takes the band at once with its Claiming panel

### Components > Settings button and Settings menu

> - Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:
>   - Pages (landing, join page, How to play, the form pages since v16, stats) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon
>   - Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height

> - Settings menu (v6): a popover, 304×278 (290px tall as `SettingsMenu` draws it since v17; 355px with the v20 Name and colors link), radius 16, panel fill, strong border, menu shadow, 16px padding, 14px gaps, `role="dialog"`, `aria-label="Settings"`. No overlay and no dimming.

> - Width (v17): `width: 304px; max-width: 100%`, so under the button's `max-w-[calc(100vw-2rem)]` cap it narrows on viewports under 336px (288px at 320px); the free space shrinks and is still shared, and no label is squeezed until the menu is under about 259px (a 291px viewport).

> - Placement: it opens away from its button, right-aligned to it, 8px from it, 12px on the big screen (`mb-3`, 108px from the bottom over the 96px-high corner button, as Screens > Settings button placement gives): below a top-right button (landing, join page, How to play), above a footer or corner button (Screens below). It covers SET! and part of the board while open on the player screen

Screens > Settings button placement:

> - Big screen: 56×56, bottom-right, 40px in from both edges, under the rail; the menu opens 40px from the right and 108px from the bottom

> - Player screen, portrait: in the "Room CODE" footer, 8px from the right edge, in every state; the menu opens 8px from the right and 46px from the bottom
> - Player screen, landscape: play, on the Room line at the foot of the scores column (that line becomes a 28px row); Waiting, on the Room line under the invite; Game over, on the Room line under Play again and the Back to the main screen link (v15)

### Components > Bot mark (sizes)

> - Big screen waiting pills: 26px at 1920 (30px names), 22px at 1280 (24px names), 18px on the small pill (20px names, v10: Screens > Big screen, Waiting pills)
> - Big screen rail scoreboard rows: 26px
> - Big screen announcement band (Claiming, Correct): 44px inline in the 60px headline, `vertical-align: -4px`, between the name and the rest, in the band's name color (Claiming: the caller's `strong` since v12, was `yellow-400` dark and `yellow-800` light; Correct `green-400` dark, `green-700` light)
> - Big screen ended headline: 72px between the name and "wins", in secondary text (the headline stays primary)
> - Big screen podium: 30px under the first place's 36px name, 26px under the 30px names

### Components > Add-bot control

> - Add-bot control (v8): a group of three equal buttons, one per level, Easy, Medium and Hard, each a 2.5-stroke "+" glyph then the level, in the Raised, bordered style of Copy link and Show QR (dark `gray-800`, `gray-700` border, `gray-50` text; light `gray-100`, `gray-300` border, `gray-900` text, 16.12:1). No picker and no open state. What a tap does, its accessible names and its disabled reason's words: SPEC, AI opponent
>   - Big screen: a panel tile at the top of the rail while waiting, in the room tile's place (the room tile is hidden while waiting); gone once play starts. Panel, radius 24, padding 20, the light inset edge. "ADD A BOT" label 18px uppercase, 0.1em tracking, secondary text, as "ROOM" and "PLAYERS". Then the three buttons, 56px tall, radius 14, gap 10, 22px semibold, 18px "+". Tile 136px tall, 16px shorter than the room tile, so the rail is no taller while waiting than in play
>   - Player screen, host only, while waiting: one row right under the roster, before the invite. The label "Add a bot" in a fixed column on the left, then the three buttons. Portrait: 44px tall, label column 72px, 14px semibold label, 15px buttons, 14px "+", radius 12, gap 8. Landscape: 40px tall, label column 64px, 13px label, 14px buttons, 13px "+", in the roster column. Computer: 48px tall, label column 88px, 16px label and buttons, 16px "+", inside the roster panel
>   - Disabled, every color taken: all three take the disabled gray button (`gray-800` + `gray-500` dark, `gray-200` + `gray-600` light, 6.10:1; labels exempt), the border set to the fill so nothing resizes, `disabled` and `aria-describedby` on the reason. The reason sits at the right of the big screen tile's label row (18px, secondary) and under "Add a bot" in the player screen's label column (12px, secondary) (boards `bot-big-waiting8-light`, `bot-waiting-p8-dark`)
>   - No size moves between states

### Components > Remove control

> - Box and hit area: a square, transparent at rest, that is both the hit area and what hover and focus draw on, `flex: none`, every size at least 24×24 CSS px (WCAG 2.2 AA, 2.5.8).

| Place | Box and hit area | Glyph | Radius | Margin |
|---|---|---|---|---|
| Big screen pill, 30px names (1080px tall and up, as at 1920×1080) | 44×44 | 24px | 12 | `-4px -10px -4px -4px` |
| Big screen pill, 24px names (under 1080px tall, the built pill sizes) | 36×36 | 20px | 10 | `-2px -8px -2px -4px` |
| Big screen pill, small size (20px names, Screens > Big screen, Waiting pills) | 28×28 | 16px | 8 | `0 -6px 0 -4px` |
| Host's player screen, portrait (28px rows) | 28×28 | 14px | 8 | `0 -7px 0 -4px` (v21, was `0 -7px 0 -6px`) |
| Host's player screen, landscape (26px rows) | 26×26 | 13px | 8 | `0 -6px 0 -4px` (v21, was `0 -6px 0 -5px`) |

> - Resting: no fill, the glyph in secondary text.

### Components > Level control

> - Look: 1px strong border, no fill, body text, weight 600, `white-space: nowrap`, `flex: none`

| Place | Height | Text | Side padding | Radius |
|---|---|---|---|---|
| Big screen pill, 30px names (1920×1080) | 44px | 22px | 14px | 10 |
| Big screen pill, small size (20px names) | 28px | 16px | 9px | 8 |

| Place | Box | Meter | Radius |
|---|---|---|---|
| Host's player screen, portrait (16px names, 28px rows) | 24×24 | 16px | 6 |
| Host's player screen, landscape (15px names, 26px rows) | 24×24 (the word control was 22px tall) | 16px | 6 |

### Components > Hidden score, Scores hidden note, Hide scores line

| Place | Mark | Stands in for |
|---|---|---|
| Big screen rail, 1920 | 40px | the 48px score |
| Big screen rail, 1280 | 30px | the 36px score |
| Player screen portrait chip | 16px | the 15px score |
| Player screen landscape row | 16px | the 15px score |

> - Big screen rail: on the "Players" heading's own 28px line, right-aligned over the score column, 18px at 1920 and 16px at 1280; at 1280×800 "PLAYERS" (about 100px) and the 16px note (about 130px) share 384px

> - Big screen waiting hero: 16px on a 22px line, semibold, primary text, an 18px mark, the last line of the text column beside the QR, under the rules line.

### Components > Deck level marker, Deck level line, Deck waiting line

| Place | Bars | Heights | Edge | Radius | From the words |
|---|---|---|---|---|---|
| Big screen | 10px wide, 5px apart | 14, 22, 30px (30px in the 36px row) | 2.5px | 3px | 12px |
| Player portrait and landscape | 5px wide, 3px apart | 6, 9, 12px | 1.5px | 1.5px | 8px portrait, 6px landscape |

| Place | "Deck:" | Level word | Marker | Row it sits in |
|---|---|---|---|---|
| Big screen, top right | 20px, secondary (dark `gray-400` 7.93:1, light `gray-600` 7.23:1) | 30px display type, bold, primary (dark white 20.12:1, light `gray-900` 16.98:1) | 10px bars | the 36px row, right-aligned, as the count's |

> - Big screen hero: 16px on a 22px line, semibold, primary text, an 18px mark (bars 4px wide, 2px apart, 8, 13 and 18px tall, 1.5px edge). Under the Hide scores line when both are on

### Components > Back to the main screen link

> - Big screen: 24px text on a 40px click box (padding 4px 8px, radius 8), underline 2px with a 6px offset, from 1010px tall up; under 1010px tall 20px text on a 24px click box (padding 0 4px, radius 6), underline 2px with a 4px offset. Gap above it 24px at 1080px tall and up, 16px from 1010 to 1079, 8px under 1010. Dark `blue-400` on `gray-950` 7.92:1, light `blue-700` on `gray-50` 6.41:1
> - Player screen, all three layouts: a block the full width of its column, 44px tall (the touch target for links), text centred, underline 1px with a 4px offset, no gap above it: it starts where the button or the voted line ends. Text 16px portrait, 15px landscape, 18px computer. Dark `blue-300` on `gray-950` 11.17:1, light `blue-700` on `gray-50` 6.41:1 (6.70:1 on white). The 44px target holds on the computer layout too, since the layout follows the viewport and a computer-width window can be a touch screen

### Screens > Big screen, the sizes the wide layout steps down to (the smallest drawn)

> - The small pill: 34px tall, 20px semibold text on a 28px line, padding 3px 16px, radius 12, 10px between its parts, dot 14px, bot mark 18px, ✓ 18px, remove control 28×28, 6px between pills across and down (4 rows are 154px). Not-ready pills keep secondary text, the light pill its inset edge.

> - Boards 1 and 2 draw the hero as built (ticket 72): at 1280×800 a 176px QR on a 16px-padded tile, 16px link, 80px code, 80px Start game (36px text) and "6 of 8 ready" at 30px; at 1280×720 a 160px QR, 14px link, 64px code, 64px Start game and 8px gaps. The QR floor of 160px, the one-line link under its tile and the 9rem band stay. The 1280×720 board draws the rail with ticket 71's orientation sizes (12px under the add-bot tile, 6px under the label, 44px rows with 24px names and 30px scores, 4px apart): the code is the truth there

> - Level control on a bot's pill (v20, ticket 194; Components > Level control): a bot's waiting pill reads dot, name, bot mark, ✓, level control, remove control, on every big screen, the host's or not, as the remove control. Fit at 1280×720, 8 players with 3 bots, small pills (cap 369px): the controls take about 210px, so a bot's pill has about 125px for its name at 20px and "Medium bot 2" shows whole; a person's pill is unchanged.

> - Big screen, Ended, a long podium name (v15): a name the 224px podium column cannot hold at 30px bold is drawn on one line with an ellipsis; the headline above always carries the full name (SPEC §8 Big screen, Fit: the winner's name is never cut). Wrapping it to two lines would add 36px to the podium and take the 6px of spare the 1280×720 wrapped case has (Open questions)

### Screens > Player screen (the phone precedent)

> - Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill
> - Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column

> - Portrait: the 24px deck slot holds a 16px line, the Hide scores note stays in the board's free band above the cards, nothing moves. Landscape: the scores column is 353px; eight rows 245px, an 8px gap, the note 14px make 267px, the deck line 16px, 4px and the footer 28px make 48px, so 38px spare (30px with the count's two lines); nothing, SET!, the pill slot or the board moves.

### Open questions this brief touches

> - A 20-character name at 1280px wide pushes a big screen headline (No Set, claiming) to three lines and out of the 9rem band. The design tool recommends truncating the name with an ellipsis so the headline stays within two lines. Triage 21 took it for the Refused headline in SPEC §8; the No Set and claiming headlines wait for a request of their own

SPEC Small windows now settles it for every band panel on small windows: the name truncates so each headline stays within two lines. Draw it so on boards 3 and 4.

### Changed since the boards

None. The canvas was last handed off at v21, the design system's current version.

## Boundaries

- Change no existing board. Every big screen board on the canvas (`BigScreen`, `BigScreenTh`, `l-big-*`, `d-big-*`, `s-big-*`, `bot-big-*`, `claim-big-*`, `hide-big-*`, `deck-big-*`, `back-big-*`, `result-big-*`, `lvl-big-720-dark`) draws the wide layout from 1280×720 up, which ticket 205 does not change: they stay as drawn, and for that layout the code is the truth. Your six boards are new, beside them
- Draw only the big screen's small layouts. The player screen, the join page and the landing are out of scope; their boards are the precedent, not something to change
- Keep every component's look (colors, borders, radii, glyphs, type face, the cards); give each its small-layout sizes. A new size is a rule to return, a new look is a proposal under `## Open questions`
- The wide layout's numbers are not floors here, but these are: the QR's 160px, the 24×24 hit area, the text contrast bars, the one-line link under its QR tile (font at most the tile's width divided by 13.8)
- Size by what CSS knows (the window's width and height, the number of players), never by measuring a name

## The return

When the design is done, return exactly this, writing `None` under a heading with nothing in it. Begin the return with the `Design return` line itself: no command such as `/request` or `/design-entry` before it, since a pasted command does not run.

```
Design return for tickets 205.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Under `## New or changed rules`, give for each layout where every part sits and its sizes, the band's height steps by window height, the card grid's gap and flow, and the per-window fit arithmetic asked for in What to design.

## How every reply ends

End every reply with:

1. **Pending decisions:** what you need from me before going on, each
   a bold title on a line of its own, not a bullet, explained so I can
   decide without opening anything else, then each option a line of its
   own starting with its bold number, `**1.**`, never a list item, your
   recommendation first.
   The numbers run on through all the decisions, never restarting, so I
   can answer with numbers alone ("1, 4"). `None` when there are none.
2. Only once the design is done: the line `Paste this into Claude
   Code:`, then the return alone, in the format above, in a fenced
   block of its own. Nothing after that block.
