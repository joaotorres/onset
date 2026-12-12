Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v24, 2026-12-12.

# Design brief: tickets 215, 219

## Context

Onset is real-time multiplayer Set: each player plays on their own phone or computer (the player screen), and an optional shared big screen (a TV or laptop the table can see) shows the board, the announcement band and the scoreboard. It is a Rails app with Hotwire: every game action answers `204` and a broadcast redraws every screen.

- **215** moves the big screen's settings button from the bottom right to the top right, in every state (waiting, playing, ended) and every layout (the two columns from 1280×720 up, and the small windows' portrait and landscape), as the player screen did in v24 (ticket 214).
- **219** gives every control two looks that answer a tap at once, before the server answers: a pressed look and a pending look, on every page and both game screens, in both themes.

Glossary terms these screens show:

- **Big screen**: An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player.
- **Settings menu**: The menu on every page Onset renders, all but the static error pages, where a player chooses how Onset looks on their browser, such as the theme or the card colors.
- **Pressed look**: The instant change a control shows while a finger or the mouse is down on it, on every control the app renders but plain text links. _Avoid_: Active state, tap highlight.
- **Pending look**: The look a tapped control takes once the request it sent has been out 100 ms, until the request answers. It never shows the tap's result: that waits for the server. _Avoid_: Loading state, busy state, optimistic update.
- **Add-bot control**: The host's three buttons, Easy, Medium and Hard, each adding one bot at that level to a waiting room, on the big screen and on the host's own player screen. Disabled, with "Room full", once every color is taken.
- **Level control**, **Remove control**: the host's buttons on each bot, changing its level (Easy to Medium to Hard and back) and removing it, while waiting.

## What to design

Six boards, all new, in a new canvas row under row 25 (the `top-*` boards), labelled "215, 219". Each board is self-contained and imports no themed component, as the recent big screen boards are.

| # | Board | Ticket | Size | State |
|---|---|---|---|---|
| 1 | `cog-big-wait720-dark` | 215 | 1280×720 | Big screen, dark, waiting, host's big screen, 8 players with 20-character names and 3 bots, Hide scores and Deck levels on (two option lines in the hero), add-bot tile disabled with "Room full", 6 of 8 ready. The settings button at the top right, the add-bot tile and the 8 rail rows around it. Start from `lvl-big-720-dark` (and `deck-big-waiting-light` for the two option lines) |
| 2 | `cog-big-play720-light` | 215 | 1280×720 | Big screen, light, playing, idle (empty band text), 8 players with 20-character names, 18 cards, Deck levels on at "Deck: middle", one row Locked. The settings button at the top right beside the room tile and the deck line. A callout beside the frame: the settings menu open from the button at its new place, and the same corner at 1920×1080 |
| 3 | `cog-small-wait-p-dark` | 215 | 375×667 | Big screen small window, portrait P1, dark, waiting, host, 8 players with 3 bots, Hide scores and Deck levels on, add-bot disabled with "Room full", 5 of 8 ready. The settings button leaves the footer row for the top right. Start from `small-big-waiting-p-dark` |
| 4 | `cog-small-play-l-light` | 215 | 667×375 | Big screen small window, landscape L1, light, playing, idle, 8 players, 18 cards, Deck levels on at "Deck: middle", Hide scores on. The settings button at the top right beside the deck line and the right column's room tile. A callout beside the frame: the menu open at 667×375 and at 640×360. Start from `small-big-noset-l-light` and `small-big-menu-l-dark` |
| 5 | `tap-sheet-dark` | 219 | free (a reference sheet) | Dark: every control family at rest, pressed, pending and disabled (where it has a disabled look), at the sizes it is built at on each screen (list below) |
| 6 | `tap-sheet-light` | 219 | free | The same sheet in light |

No Favicon board: the design system has no `## Favicon` section.

**215, what the boards must settle.** Where the button sits in the top right corner of each layout, its size there, and how the room tile (playing, ended), the add-bot tile (waiting), the Players scoreboard and the deck line make room for it, so that it overlaps nothing and every fit rule holds. Then where the menu opens from it (below it now, as on the player screen since v24, or as you decide). The four boards draw the tightest cases; in the return, give the fit arithmetic for every window the design system's fit tables name (1280×720, 1366×768, 1280×800, 1440×900, 1280×1024, 1920×1080; and 360×640, 375×667, 390×844, 640×800, 768×1024, 640×360, 667×375, 844×390, 1280×600, 1024×768), waiting, playing and ended, and the rule for the ended state and the steps not drawn (P2, L2, L3).

**219, what the sheet must show.** For each family below, at rest, pressed, pending (where it has one) and disabled (where it has one, showing that a disabled control takes no pressed look). Draw each at its built size on the screens it lives on (phone and big screen sizes where they differ). One look per family is the aim; the return states the rule that derives each control's look from it.

- Player screen game controls: SET! (104px, 108px on computer, `blue-600` with its glow; pending only, a tap on it is SET!'s request); a card's wrapper on an idle board (pressed and pending, since a tap on an idle card calls SET!) at the 54×76 portrait size; a card's wrapper during the claimer's own claim (pressed only: picks have no pending look); No Set and I agree, no Set (filled `purple-700` pills); There's a Set (outlined purple); I'm ready and Play again (`green-700`); Submit (pressed only, the "Submitted" look unchanged from the tap)
- Big screen: Start game (`green-700`, 80px at 1280×800, 36px on P1), Play again, the add-bot buttons (56px on the wide big screen, 36px on P1, 30px on L1), a bot pill's level control (the word, 28px small pill) and remove control (28×28)
- Host's player screen roster: the add-bot buttons (32px phones, 36px computer), the level meter button (40×24 phones, 52×32 computer), the remove control (28×28 portrait, 26×26 landscape, 32×32 computer)
- Pages: Start a game, the landing's Join and the join page's Join, the primary button (Send code, Log in, Save, Continue as NAME: 56px `blue-600`), Delete account (destructive button), Log out, Copy link and Show QR (pressed only), the QR sheet's Done
- Choices (pressed only, no pending): the landing mode toggle's segments, A bot choice's segments, the Hide scores and Deck levels checkboxes, the settings button, the settings menu's segments and close button, a join page color swatch, a name and colors preference swatch
- Plain text links (Join from this computer →, Show on a big screen →, Back to the main screen, the byline footer): no pressed look; draw one at rest to show it stays so

## Spec facts

### 215: big screen settings button

SPEC §8 Big screen (opening paragraph):

> Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide, and a tablet or a phone, portrait and landscape (Small windows, below). From 1280×720 up, two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload. The join hero holds the only QR on the screen: once play starts, late joining is blocked, so nothing needs one.

SPEC §8 Big screen, The settings button:

> **The settings button** (Settings menu) sits at the top right of the screen in every state and every layout, the two columns and the small windows alike, as on the player screen and every other page. How it shares that corner with the rail's room tile, and in the small windows with the deck line, the scoreboard and the right column, comes from the design pass; it never overlaps them, and every fit rule below (the 8-player rail, the play area's Fit, the Small windows' no page scroll) holds with it there. History: until ticket 215 it sat at the bottom right, under the rail, and the rail ended above it.

SPEC §8 Big screen, Scoreboard:

> With 8 players every row shows in full and nothing in the rail runs under the settings button at the top right (above), waiting, playing and ended alike, on laptops down to 1280×720 and 1366×768 as at 1280×800 and 1920×1080: on a screen under 1000px tall the rows and the rail's spacing shrink, the rows as the design system's 1280×800 board draws them, and under 800px tall they shrink again (shorter rows, smaller names and scores, a tighter room tile), the code choosing the sizes.

SPEC §8 Big screen, Playing:

> "N cards left in the deck" top right; in a Deck levels room the deck level instead, "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker beside the words, in the same place and with no number (Deck levels).

SPEC §8 Big screen, Small windows (excerpt):

> Every part the bullets above name stays, in every state: the room tile once play starts, the Players scoreboard with every player's row, the deck line, the board, the announcement band while playing (while waiting and once ended it shows nothing, so on small windows its empty box takes no room and its height goes to the hero, the pills and the podium; triage 205), the waiting hero with its QR, the **Join from this computer →** link and the option lines, the pills with their ✓, bot mark, level and remove controls, the add-bot control, Start game, the ended headline, podium, **Play again** and **Back to the main screen**, and the settings button, at the top right in both layouts (The settings button, above). Where each of the others sits and its sizes come from the design pass (the design system's Screens > Big screen), as the player screen's layouts do: the 26rem rail, the 14rem podium columns, the 288px QR and the 10rem room code are the wide layout's numbers, not floors. What holds everywhere still holds here, with 8 players of 20-character names and 18 cards, waiting, playing and ended: no page scroll, the cards shrinking to fit (§10, Component); nothing overlaps; no line breaks inside a word [...]; a name that does not fit truncates with an ellipsis [...]; the QR is never under 160px. The announcement band keeps one fixed height on a window, so the grid never jumps, but steps down on short windows, under 9rem only where the window is under about 500px tall [...]. A window under 360px on its shorter side is not designed for.

SPEC §8 Settings menu, Opening it:

> a settings button with the accessible name "Settings", always in the same place on a screen. [...] on the player screen it sits at the top right, in the top row (§8, Player screen), as on the pages with account links; on the big screen it sits at the top right too, in every state and layout, the two columns and the small windows alike (§8, Big screen). History: until ticket 215 the big screen's sat at the bottom right, under the rail. It never moves SET!, the pill slot or the board, and it keeps the player screen's and the big screen's no-page-scroll rules (§8, Player screen; §10 Component)

The Settings menu section also says it closes with Escape, a tap outside (which never reaches what it lands on) or its close button, the game carries on under it, and it sits outside every broadcast target.

### 219: tap feedback

SPEC §8 Views & UX, Tap feedback (in full):

> **Tap feedback** (ticket 219). A tap or click answers at once on the screen it was made on, before the request reaches the server, in two looks whose form comes from the design pass (`docs/design-system.md`), in both themes:
>
> - **Pressed**: while a finger or the mouse is down on a control, on touch screens as with a mouse. Every control the app renders has it, on every page and both game screens: buttons, links styled as buttons, the board's cards wherever a tap on them does something (idle and claiming (mine), §8 Player screen), the settings menu's options and close button, the landing's mode toggle, checkboxes and bot choice, and the color swatches of the join page and the name and colors page. A disabled control has none. A card's look sits on its wrapper, as the pick borders do: the card itself is never restyled (§10 Component). Plain text links (**Join from this computer →**, **Show on a big screen →**, **Back to the main screen**, the byline footer) keep their hover and focus looks only
> - **Pending**: while the request a tap sent is out. Every form submit and every game-screen action has it: SET! and a tap on an idle board's card (which calls SET!, on that card's wrapper), No Set, I agree, no Set, There's a Set, I'm ready, Play again on both screens, Start game, the add-bot control, a bot's level and remove controls, Start a game, the landing's and the join page's Join, Continue as NAME, the login steps, the login link page's Log in, Save, Delete account and Log out. It shows on the tapped control once its request has been out 100 ms, so an answer within 100 ms shows nothing, and it ends when the request answers: the `204` of a game-screen action, its broadcast normally landing with it, so an ignored action leaves nothing stuck; the next page, or the page back with its error, for a page form. A redraw that replaces the control ends it too, the new control at rest. A request that fails (no connection, `403`, `404`, `422`, `429`) gives the control back at rest, the screen otherwise as it was (§5, Rate limits). The look waits its 100 ms, but the control is marked `aria-disabled` with its clicks cancelled from the tap, as today (§7, Keyboard focus survives a redraw): the pending look is that state's look
> - **Not pending**: Submit keeps its own "Submitted" look and freeze from the tap (§8 Player screen, state 3), with no pending look on top. A claim's picks (§11), the settings menu's picks (Settings menu) and Copy link show their result at once and send no form, so they have no pending look
> - **Nothing shows its result early.** What a tap changes (a ready ✓ and "Ready ✓ · waiting for n more", a bot's level, a new bot, a claim, a vote count) still waits for the server: the broadcast for a game-screen action (§7, Actions answer 204), the next page for a page form. The server stays the one source of truth (§7, Why this works), and a refused or ignored tap never shows a state that then jumps back. The two looks answer the tap meanwhile. Decided by the owner, 2026-12-12 (ticket 219)
>
> History: until ticket 219 a few controls had a pressed look of their own and none a pending look; the add-bot, level and remove controls had neither.

SPEC §7, Actions answer 204:

> Every action a player screen or the big screen sends (SET!, a card pick, Submit, No Set, agree, There's a Set, ready, Start game, Play again, adding a bot, changing its level and removing it) answers `204 No Content`. [...] Turbo leaves the page alone, and the broadcast the action triggers updates every screen, including the one that acted. Meanwhile the control tapped shows the pressed look and, once the request has been out 100 ms, the pending look, never the action's result (§8 Views & UX, Tap feedback).

SPEC §7, Keyboard focus survives a redraw (excerpt):

> While its request is on its way a submitting button is marked `aria-disabled`, its clicks cancelled, not `disabled` (Turbo's `config.forms.submitter`), since a disabled button loses the focus before its own redraw arrives. That state wears the pending look after 100 ms (§8 Views & UX, Tap feedback).

So a pending control keeps the keyboard focus, and its focus outline shows with the pending look.

SPEC §11 AI opponent, Levels (excerpt):

> the control does not change while the add is on its way: the broadcast shows the bot (§7).

Read with Tap feedback, the newer decision, which names the add-bot control among the pending ones: no bot shows before the broadcast, and the add-bot button takes the pending look meanwhile.

SPEC §8 Player screen, state 3, Claiming (mine): the hint reads "Judging…" from the Submit tap until the claim resolves; Submit's submitted look is the design system's `_submit` submitted state (quoted below).

### As built today (code, for reference)

- Turbo marks a submitting button `aria-disabled` (`app/javascript/application.js`); nothing styles it.
- About 19 controls carry `active:scale-95` as their only pressed look: the big screen's board and Start game, How to play, the landing's buttons, the player screen's status actions, invite, QR sheet, secondary actions, Submit and the join page. Keep, replace or extend it as the design decides; the return names which.

## Design rules (quoted verbatim from docs/design-system.md v24)

### Shared: Themes (v6), the rows these controls use

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
| Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
| Disabled filled pill (v5 rule) | `purple-700` 35% + `purple-200`; `blue-600` 35% + `blue-200` | `purple-100` + `purple-700` (5.92:1); `blue-100` + `blue-700` (5.49:1) |
| Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
| Segmented control, unselected text | `gray-400` | `gray-600` |
| Join swatch, selected | 3px `gray-950` gap, 3px white ring | 3px `gray-50` gap, 3px `gray-900` ring |

### Shared rules

- v2: "White text on green uses `green-700` (`#15803D`); `green-600` is about 3.3:1. I'm ready and Play again on the player screen"
- v2: "Filled purple pills (No Set, I agree, no Set) use `purple-700` with white text. The waiting text after agreeing is outlined `purple-500` with `purple-200` text"
- v2: "SET! slot 128×128 in every layout, the button 104px (108px on computer). Ring states put a 128px ring around a 100px disabled `gray-800` button"
- v2: "Copy link feedback stays neutral gray: green and red are reserved by the meaning table"
- v6: "Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)"
- v6: "Light tinted panels use the 50 tint of their color, a 600 border or ring and text in 700 or 800 (v12: the Claiming panels, which take the caller's shades, excepted). Meaning fills with white text are the same in both themes"
- v6: "The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the top row with "Room CODE" (v24; was the "Room CODE" footer row)"
- v10: "The remove control (Components > Remove control) sits on a bot's big screen pill and on a bot's row in the host's own waiting roster, last after the ✓, nowhere else, never on a person. It exists only while waiting, so it never moves SET!, the pill slot or the board. It is never red or green, in any state: red means wrong or locked, green means ready"
- v10: "The remove control's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), so a tap on a phone leaves no stuck hover look"
- v16: "The form page buttons have no submitting look: each form is a plain page submit" (219 replaces this)
- v22: "The viewport alone picks the layout: below 1280px wide or 720px tall, the small-window layout, portrait when the height is at least the width, landscape otherwise. No page scroll in any state"
- v22, Layout steps:
  - "Portrait P1, under 600px wide: 12px page padding, 8px to 12px gaps, a 44px footer row, the settings button 44×44 (radius 12, 20px icon)"
  - "Portrait P2, 600px wide and up: 24px padding, 16px gaps, a 56px footer row, the settings button 56×56"
  - "Landscape L1, under 420px tall: 12px padding, a 224px right column, the settings button 36×36 (radius 10, 18px icon, as the L1 boards draw it)"
  - "Landscape L2, 420px to 719px tall: 20px padding, a 288px right column"
  - "Landscape L3, 720px tall and up while under 1280px wide: 24px padding, a 320px right column"
- v22: "Portrait, top to bottom: the Players scoreboard, the state area (the deck line and the board, the waiting hero, or the ended view), the band, the footer row: the room tile (the add-bot control while waiting, since the hero carries the QR, code and address) at the left and the settings button at the right"
- v22: "Landscape: the play area at the left (the deck line, the board, the band); the right column holds the room tile (playing, ended) or the add-bot tile (waiting), then the Players scoreboard, then the settings button at its foot, right-aligned"
- v22: "Players scoreboard rows, portrait: 28px under 780px tall (2px apart), 36px from 780px (4px apart), 44px on P2 from 900px; 8 rows in 2 columns of 4, filled column first. Landscape: one column of 8, 24px rows on L1 (22px under 370px tall, 2px apart), 36px on L2, 44px on L3"
- v22: "The settings button sits at the bottom right in every small layout; the menu opens above it, right-aligned 12px from the window's right and 8px above the button, and overlays the board without moving it (Screens > Settings button placement)" (215 replaces this)

### Components

- Settings button: "Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:"
  - "Pages (landing, join page, How to play, the form pages since v16, stats) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon. Big screen on small windows (v22): 44×44 on P1, 56×56 on P2, 36×36 (radius 10, 18px icon) on L1"
  - "Player screen: 40×28 in portrait and landscape, 40×32 on computer in every state (v24; was 40×28 in computer play), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the top row with "Room CODE" (v24, Shared: Rules added in v24; was the "Room CODE" footer row), outside `#controller_status`, at the row's right end, and adds no height"
- Settings menu, Placement: "it opens away from its button, right-aligned to it, 8px from it, 12px on the big screen (`mb-3`, 108px from the bottom over the 96px-high corner button, as Screens > Settings button placement gives): below a top-right button (landing, join page, How to play, and the player screen since v24), above a corner button (Screens below). On the player screen it covers part of the board, or of the Waiting and Game over body, while open; since v24 it no longer covers SET! in portrait (Open questions)"
- Settings menu, options: "Each option is a radio. The current choice is the selected segment (dark `gray-700`, light `gray-800`, white text), its radio checked. Keyboard focus: a 2px `blue-500` outline, offset 2px, on the focused segment"; its close button is "36×36, × icon, `aria-label="Close settings"`"
- `players/controller/_submit` (v5): "the Submit pill in the pill slot during the player's own claim, at the slot's usual size (portrait 220×44, landscape 144×44, computer 248×46), body font 16px/700 (15px in landscape). States:"
  - "disabled, fewer than 3 picks: `blue-600` at 35% with `blue-200` text, "Submit""
  - "enabled, exactly 3 picks: `blue-600`, white text, "Submit", glow `0 0 24px rgba(37, 99, 235, 0.55)` (SET!'s glow without the 8px ring)"
  - "submitted, from the tap until the resolving broadcast: `blue-600`, white text, disabled, an inline check icon (18px, stroke 3) then "Submitted", `aria-label` "Submitted, waiting for the result". Full strength, not the disabled look, so a frozen screen reads as sent, not as not yet allowed"
- `players/controller/_secondary_action`, refusal pair: "There's a Set on the left (outlined, 2px `purple-400` border, no fill, white bold text), I agree, no Set on the right (filled `purple-700`, white text)"
- Landing mode toggle (v2): "two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-700`, selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`"
- A bot choice, Track: "the mode toggle's exactly: 4px padding, 4px gap, 1px strong border, radius 14, four 44px segments, No bot, Easy, Medium, Hard, labels 16px/600. Each is a native radio. Selected: dark `gray-700`, light `gray-800`, white text; unselected: secondary text on transparent. No bot selected by default. No violet: that is First to 5's alone"
- Hide scores checkbox: "A 44px row, the whole row the target; 24px box, radius 6, 2px edge"; "Checked: `blue-600` fill and edge with a white check (16px, 3.5px stroke)"; "Unchecked: edge `gray-500` on the input fill (dark `gray-950`, light white)"
- Form page shell, Primary button: "(Send code, Log in, Save, Continue as NAME on the join page): the join page's Join, the full width of its box or column. 56px, radius 16, `blue-600`, white display text 22px weight 700 (5.17:1); keyboard focus shows the focus outline. No submitting look" (219 replaces "No submitting look")
- Preference swatch grid: "Marked: the join page's selected ring (3px page-colored gap, then a 3px ring: white dark, `gray-900` light) and, in place of the ✓, its number 1, 2 or 3 centred in a 24px round badge"; "With three marked, the unmarked ones look exactly as at rest (Shared: Rules added in v17) and take `aria-disabled="true"`"
- Add-bot control (v8): "a group of three equal buttons, one per level, Easy, Medium and Hard, each a 2.5-stroke "+" glyph then the level, in the Raised, bordered style of Copy link and Show QR (dark `gray-800`, `gray-700` border, `gray-50` text; light `gray-100`, `gray-300` border, `gray-900` text, 16.12:1). No picker and no open state."
  - "Big screen: a panel tile at the top of the rail while waiting, in the room tile's place (the room tile is hidden while waiting); gone once play starts. Panel, radius 24, padding 20, the light inset edge. "ADD A BOT" label 18px uppercase, 0.1em tracking, secondary text, as "ROOM" and "PLAYERS". Then the three buttons, 56px tall, radius 14, gap 10, 22px semibold, 18px "+". Tile 136px tall, 16px shorter than the room tile, so the rail is no taller while waiting than in play"
  - "Player screen sizes (v23, ticket 218), replacing the three above for the buttons: each button `flex: none`, sized to its content, never under 24×24, the label column unchanged. Portrait and landscape: 32px tall, padding 0 10px, radius 8, 13px weight 600, a 12px "+", 4px inside, 6px between buttons, the row 32px. Computer: 36px tall, padding 0 12px, radius 10, 15px weight 600, a 14px "+", 5px inside, 8px between buttons, the row 36px. Colors, the disabled look and "Room full" unchanged."
  - "Pressed or pending: none. The action answers 204 and the broadcast adds the bot; the control does not change" (219 replaces this)
  - "Disabled, every color taken: all three take the disabled gray button (`gray-800` + `gray-500` dark, `gray-200` + `gray-600` light, 6.10:1; labels exempt), the border set to the fill so nothing resizes, `disabled` and `aria-describedby` on the reason."
  - "No size moves between states"
- Remove control (v10):
  - "Box and hit area: a square, transparent at rest, that is both the hit area and what hover and focus draw on, `flex: none`, every size at least 24×24 CSS px (WCAG 2.2 AA, 2.5.8)."
  - "Resting: no fill, the glyph in secondary text. Dark `gray-400` `#9CA3AF`: 6.99:1 on `gray-900` (big screen pill, computer roster panel), 7.93:1 on `gray-950` (portrait and landscape roster). Light `gray-600` `#4B5563`: 7.56:1 on white (big screen pill, computer roster panel), 7.23:1 on `gray-50` (portrait and landscape roster)"
  - "Hover (the big screen and the computer player screen only, none on phones): the box fills with Raised, borderless and the glyph goes to primary text. Dark `gray-800` `#1F2937` fill, glyph white on the big screen (14.68:1), `gray-50` on the player screen (14.05:1). Light `gray-200` `#E5E7EB` fill, glyph `gray-900` `#111827` (14.33:1)"
  - "Pressed, pending, disabled: none. The action answers 204 and the broadcast removes the bot, as the add-bot control. No error state: a refused or stale removal shows nothing" (219 replaces "Pressed, pending")
- Level control (v20): "Look: 1px strong border, no fill, body text, weight 600, `white-space: nowrap`, `flex: none`"; "Hover (hover devices only): the raised borderless fill (dark `gray-800`, light `gray-200`) and primary text, the border unchanged"; "Pressed, pending, disabled, error: none. Never red or green. The broadcast shows the new level and the new name, as the add-bot control's broadcast shows a bot" (219 replaces "Pressed, pending")
  - Roster variant as a button (v23): "Look at rest: the raised bordered fill of Copy link and Show QR (dark `gray-800` fill, `gray-700` border; light `gray-100` fill, `gray-300` border), holding the meter then a cycle arrow (two strokes of a circular arrow, stroke 2.5, round caps) in secondary text, centred."; "Hover (hover devices, so the computer): dark `gray-700` fill and `gray-600` border, light `gray-200` fill; the filled bars and the arrow go to primary text, the empty bars unchanged"; "Sizes: portrait and landscape 40×24, radius 6, a 16px meter, a 12px arrow, 4px side padding, 2px between them; computer 52×32, radius 8, a 20px meter, a 14px arrow, 6px side padding, 2px between"
- Deck level line (v14): "in a Deck levels room, "Deck:" in secondary text, the level word, then the marker, in the slot "N cards left in the deck" has in other rooms, in every layout. No transition between levels is drawn"

### Screens

- Settings button placement, Player screen (v24): "top right in every state and layout, with "Room CODE" before it; no footer. [...] The menu opens below it, 8px under it and right-aligned"
- Settings button placement, Big screen (215 replaces both): "Big screen: 56×56, bottom-right, 40px in from both edges, under the rail; the menu opens 40px from the right and 108px from the bottom" and "Big screen, small windows (v22, ticket 205): bottom right, at the end of the portrait footer row (44×44 on P1, 56×56 on P2) and at the foot of the landscape right column (36×36 on L1). Open: the raised fill with the icon in primary text. The menu opens above it, right-aligned 12px from the window's right, 8px above the button (64px from the bottom on P1, 56px on L1), over the board; at 844×390 its top is 44px down, at 640×360 14px (`small-big-menu-l-dark`)"
- Big screen, `bot-big-waiting8-light`: "draws the 1280×800 waiting state smaller than 1920: room code 80px, hero text 24px and 20px, pills 24px with 16px dots, Start game 80px tall, rail rows 52px (padding 8px 16px, 36px scores, 6px gaps) so 8 rows fit under the add-bot tile and clear the settings button."
- Big screen, Fit, 8 players, Hide scores (v13): "The rail's note adds no height: it is on the "Players" heading's own line, so every row, the add-bot tile and the clearance above the settings button are as built: at 1280×800 waiting the rail ends at y 694 against the button's top at 704 (52px rows, 10px of clearance), and the same at 1280×720 with ticket 71's rows."
- Big screen, `result-big-timeup-dark`: "At 1280×800 with 15 cards: 40px padding and gap, the 416px rail, a 744px play area, 5 columns of 106×148 cards 24px apart, the 36px deck line, the 144px band."
- Big screen, Deck levels: "The deck line is the 36px row's content at the top right, so no card, band or rail row moves (Components > Deck level line)."
- Small windows, the parts: "Room tile: portrait footer, 44px tall, panel, radius 12, padding 4 12, "ROOM" 11px and the code 20px display on one line, the address 12px under. L1: 64px tall, padding 9 12, "ROOM" 10px and the code 22px, the address 11px"
- Small windows, the parts: "Add-bot control: in the portrait footer while waiting, in the room tile's place, a 72px label column ("Add a bot" 14px semibold, the disabled reason 12px secondary under it) and the three level buttons, 36px tall, radius 10, 6px apart, 13px semibold with a 12px "+". L1: a 64px tile at the top of the right column, "ADD A BOT" 10px then three 30px buttons, radius 8, 12px with an 11px "+"."
- Small windows, the parts: "Deck line: right-aligned, a 24px row (20px on L1), 13px secondary (12px on L1), the number or level word 18px display bold (16px on L1); the deck marker's bars 5px wide, 3px apart, 6, 9 and 12px tall, 1.5px edge, 8px from the words"
- Small windows, Fit, playing with 18 cards (rows to re-check with the button moved): "360×640 | P1 [144] | 218px tall | 48×67 | fixed 422 (padding 24, scoreboard 142, deck 24 + 8, band 144, footer 44, gaps 36); grid 328 of 336 wide"; "375×667 | P1 [144] | 245px | 51×72 | width-limited, 346 of 351"; "640×360 | L1, 22px rows [80] | 380 × 222 | 48×68 | right column 326 of 336"; "667×375 | L1 [80] | 407 × 237 | 52×73 | right column 342 of 351"; "844×390 | L1 [80] | 584 × 252 | 56×78 | right column 342 of 366"
- Small windows, Fit, waiting: "P1 scoreboard 142 + 12 + hero 188 + 8 + rules 32 + 8 + pills 108 + 8 + start 36 + 12 + footer 44 = 598 of 643 at 375×667 (45 spare); 360×640 about 3 spare; 390×844 (36px rows) 636 of 820. [...] L1: hero 188 + 8 + pills 108 + 8 + start 36 = 348 of 351 at 667×375 and of 366 at 844×390; at 640×360 (under 370 tall) gaps 4, start 32, pills 3px apart, 333 of 336."

Note for 215: with the button gone from the portrait footer row, the row holds the room tile (or the add-bot control) alone; at 360×640 waiting there are about 3px spare today, so whatever the top right takes must come from the footer row's freed width or height or from elsewhere. In landscape the right column's foot frees the button's height.

## Boundaries

- Change no existing board. Draw the six boards above as new ones in a new row; copy from the boards named, never edit them.
- The big screen boards are older than the build in places: the code is the truth for every part this brief does not touch (the hero, the pills, the band, the cards, the podium), as the boards' own notes say (`bot-big-waiting8-light`: "The code is the truth for how the built hero and rail shrink").
- 219 changes the look of controls only, never a size, a place or what a tap does. Every control keeps its size and position in every state ("No size moves between states"). No look may show a tap's result before the server answers (no ✓, no new bot, no new level, no count).
- The pending look must read in both themes on every fill it sits on, with the focus outline shown with it on a focused control.
- If a look moves (a spinner, a pulse), say what it does under `prefers-reduced-motion: reduce` in Decisions the spec does not cover.

## Return

At the end of the work, return exactly this, writing `None` under a heading with nothing in it. Begin the return with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

```
Design return for tickets 215, 219.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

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
