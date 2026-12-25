Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v31, 2026-12-25.

# A way out of a room on the big screen and the TV screen (ticket 271)

## Context

Onset is a real-time multiplayer version of the card game Set, played in the browser. People join a room with its code or QR on their phones or computers; a shared screen, a laptop or a TV, can show the same room to the whole table. Guests only, 8 players at most, bots allowed.

Today the big screen has a way out only once a game has ended (the link **Back to the main screen** under Play again), and the TV screen has none at all. Someone standing at a shared screen that shows a room, a game people walked away from included, has to change the address by hand. This ticket adds one text link to each: **Back to the main screen** on the big screen while it waits and plays, and **Back to the start page** on the TV screen in every state. Nothing else is added.

Who uses it: anyone at the shared screen, with a mouse, a finger, a keyboard or a TV remote, seen from about 2 m by everyone else. The people watching the game should barely notice it; the person looking for it should find it.

Glossary terms these screens rest on:

- **Big screen** (`/games/:code`): "An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player."
- **TV screen** (`/tv` and `/tv/:code`): "The big screen's simpler version, at `/tv`, for smart TV browsers too old for the big screen. Its start page creates a room with one press, or opens one by its code, and holds the card colors choice; the room it then shows has no controls, only a link back to the start page. The TV is never the host: the first person to join is."
- **Player screen**: each person's own screen. It gains nothing here
- **Main screen**: the landing, `/`. **Start page**: the TV screen's own first page, `/tv`

## What to design

Six boards, no more. Each is one screen in one state at one width; everything else is a callout beside the frame, on the same board. In a callout of another size or state, draw only the part of the screen around the link unless the brief asks for the whole. Sample data: room code `K7M2QX`, host name `onset.joaotorr.es`. Suggested names are in code type.

**The one question of this pass is where the link sits.** Its words, its target and its look on the big screen are settled (Design rules). For each layout below, settle a place that:

- is the same while waiting and while playing on the big screen, and the same in all three states on the TV screen. The place may differ between the wide layout, the portrait and the landscape small windows
- moves nothing that is there today, or moves as little as you can, and then says what moved and by how much, in px
- is never in the announcement band, its empty box while waiting included
- never overlaps anything, with 8 players of 20-character names, all three option lines and 18 cards
- reads as quieter than Start game and than anything the game says

Say in the return, for each layout: the place in px from which edge, the text size, the click box, and the spare left in the tightest window.

### 1. Big screen, waiting, 1280×720, dark: `leave-big-wait720-dark`

The tightest wide case: the host's big screen, 8 players with 20-character names, 3 of them bots, 6 of 8 ready, "Room full" under the add-bot buttons, all three option lines on. As `win-big-wait720-dark` and `cog-big-wait720-dark` draw it, plus the link.

What the room is like there, from the design system and the code:

- 40px padding on all sides; the play area at the left is 744px wide and 472px tall, then a 24px gap, then the 144px band; a 416px rail at the right, 40px from the play area
- While waiting, the hero, pills and Start game are centred in the 472px and take 458px to 468px, so no 24px row fits inside the play area
- The settings button is 56×56 at the top right. While waiting the 344px to its left, at the rail's top, are empty, since the add-bot tile is under it. While playing the room tile takes those 344px
- The rail while waiting ends 14px above the bottom padding at 1280×720 and 10px at 1280×800

Places worth trying: the 40px top padding above the play area, at its left edge, where the deck line's row also leaves the left end free while playing; the bottom padding under the band. Not a third thing in the rail at 1280×800 playing: the button above the tile there fails by 2px (Design rules, v25). Choose what reads best, these or another.

Callouts:

- The same screen at 1920×1080, whole, small: where the link lands with room to spare
- The link at rest, hovered and with keyboard focus, in both themes, at both of its sizes, with the ratios

### 2. Big screen, playing, 1280×720, light: `leave-big-play720-light`

8 players, 18 cards, a claim running (the caller's tint in the band, two cards in the yellow border), a Locked row, "12 cards left in the deck" at the play area's top right. The link in the same place as on board 1.

Callouts:

- 1920×1080 playing, the area around the link, dark, with "Deck: middle" and its marker in the deck line's place
- The link with keyboard focus on this ground, its outline whole and touching nothing
- The settings menu open, only if the link's place is near it: the menu opens over the link as over any content

### 3. Big screen on a small window, portrait 375×667, dark: `leave-small-p-dark`

P1, waiting, the host, 8 players with 3 bots, Hide scores and Deck levels on, "Room full", 5 of 8 ready. As `cog-small-wait-p-dark` draws it, plus the link.

What the room is like there: 12px page padding; a 44px top row holds the add-bot control (the room tile once play starts) and the 44×44 settings button, full across; under it the "PLAYERS" line, 20px tall, with "Scores hidden" at its right in a Hide scores room. 45px are spare while waiting at 375×667 and about 3px at 360×640. While playing at 360×640 the cards fill the height, so a row of its own there would make them smaller.

Places worth trying: the "PLAYERS" line, which is there in both states and has free width between the label and the note; a row of its own is the costly answer.

Callouts:

- 375×667 playing with 18 cards, the area around the link
- 360×640 waiting, whole: the tightest portrait window
- In words, no drawing: P2 (600px wide and up), the link's place and size there

### 4. Big screen on a small window, landscape 667×375, light: `leave-small-l-light`

L1, playing, 18 cards, 8 players, Hide scores off, an idle band. As `cog-small-play-l-light` draws it, plus the link.

What the room is like there: 12px padding; a 224px right column headed by the 36×36 settings button. While playing the 180×64 room tile sits beside the button and the column takes 298 of 351px (282 of 336 at 640×360). While waiting the 180px beside the button are empty, the add-bot tile sits under it, and the column takes 342 of 351px. The waiting play area takes 348 of 351px (333 of 336 at 640×360). The deck line is a 20px row at the play area's top right while playing.

Places worth trying: beside the settings button at the head of the right column, in both states, the room tile going under the button while playing at full width, as the add-bot tile does while waiting (by the numbers above that is 342 of 351px, and 326 of 336 at 640×360). It moves one built tile, so take it only if no place that moves nothing reads as well.

Callouts:

- 667×375 waiting, 8 players with 2 bots, whole
- 640×360 playing, the area around the link: the smallest landscape window
- In words, no drawing: L2 and L3, the link's place and size there

### 5. TV screen, playing, 1280×720, dark: `leave-tv-play-720-dark`

8 players with 20-character names, 18 Classic cards, a claim running, a Locked and a Forfeited row, "Reconnecting…" showing. As `tv-play-720-dark` draws it, plus **Back to the start page**, with nothing focused.

What the room is like there: a 5% margin on every side, which a TV may crop, so nothing goes in it. The left column (787px) is full by design: status row 4.5vh, gap 2, board 65.5, gap 2, band 16, the whole 90vh. The rail (333px) has 14px spare while playing. The status row is there in every state: the connection message at its left end, the deck line at its right end while playing, nothing at the right while waiting and once ended.

The place most worth trying is the status row, which costs no height. Its catch, worked out by eye and not measured: at 16:9 the row holds "Reconnecting…", the link and the deck line, but "This screen needs JavaScript to update.", the link and the deck line together come to more than its 61.5vw at the built 2.7vh. With scripts off all three can show at once, so settle how they share it: a smaller size for that one message, another place for it, or another place for the link, such as the rail's foot with the scoreboard rows a little shorter. The link never moves when a message comes or goes.

Callouts:

- The link focused, after the remote's first arrow press: the start page's ring, 0.6vh in `tv-focus` past a 0.5vh gap, whole, touching nothing and not cut
- The same row with "This screen needs JavaScript to update." in place of "Reconnecting…", with the deck line as a number and as "Deck: beginning" with its marker
- The link at rest and hovered (a TV with a pointer remote), with the ratios

### 6. TV screen, waiting, 1920×1080, dark: `leave-tv-wait-1080-dark`

8 players with 3 bots, 6 of 8 ready, all three option lines, no connection message. The link in the same place as on board 5, and quieter than the vote line.

Callouts:

- 1920×1080 ended, "Alex wins", 3 still to vote, whole: the link in the same place, not under the vote line
- A room nobody has joined, the area around the link

### Not drawn, and unchanged

- The big screen's ended state, on every window: the link under Play again stays as built, and the new one is not shown there, so there is never more than one
- The player screen, the TV start page and every other page
- No confirm, no message to the players, no loading, empty or error state: the link is an ordinary link and sends nothing to the server

## Spec facts

Quoted from SPEC.md; the heading each sits under is in bold.

### Both screens

**Leaving a shared screen**

- "The big screen and the TV screen have a way out in every state, so whoever is at a shared screen can take it off a room and start or open another one, a game people walked away from included."
- "**On the big screen**: the link **Back to the main screen**, to the landing (`/`), while the room waits and while it plays, in one place for both. Once the game has ended the link under Play again (Leaving after the game) is the way out and this one does not show, so there is never more than one"
- "**On the TV screen**: the link **Back to the start page**, to `/tv`, while the room waits, while it plays and once it has ended, always in the same place. Its words differ because it leads to the TV screen's own start page, where a new room is one press away, and not to the landing, which an old TV cannot open"
- "**What it does to the room**: nothing, as after the game. Only this screen leaves: play goes on, nobody's score or vote changes and nobody is told. It is a plain link, not an action on the room, so it needs no host check, no route and no rate limit, and anyone at the screen can use it, the TV, which is never the host, included."
- "**How it opens**: in the same tab, with no confirmation in any state, since nothing is lost and the room can be opened again"
- "**How it reads**: a text link, quieter than Start game and than anything the game says, never in the announcement band. It overlaps nothing and holds to each screen's fit rules (§8 Big screen, Fit and Small windows; TV screen, Size). Its look and place come from the design pass"
- "**The keyboard on the big screen**: it is reached with Tab like any link, takes no focus of its own as the page opens, and keeps the focus through every room update until the game ends"
- "**The remote on the TV screen**: the link is the only thing there that takes the focus. The page opens with nothing focused, so an OK pressed by accident does nothing. The first press of an arrow key or Tab puts the focus on the link, the arrow by the screen's own script, and its focus ring shows as on the start page's controls. OK then follows it. The link stands outside what a poll replaces (TV screen, How it updates), so it keeps the focus through every room update, and it works with scripts off, by Tab or a pointer"
- "**The player screen** gains nothing: its way out stays the game over link"

### Big screen (boards 1 to 4)

**8. Big screen (`/games/:code`)**

- "Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide, and a tablet or a phone, portrait and landscape (Small windows, below). From 1280×720 up, two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload."
- "**The settings button** (Settings menu) sits at the top right of the screen in every state and every layout, the two columns and the small windows alike [...] it never overlaps them, and every fit rule below (the 8-player rail, the play area's Fit, the Small windows' no page scroll) holds with it there."
- "**Playing**: "N cards left in the deck" top right; in a Deck levels room the deck level instead, "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker beside the words, in the same place and with no number (Deck levels)."
- "**Announcement band**: always 9rem tall from 1280×720 up, shorter only on short windows (Small windows, below), so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen.""
- "**The way out**: while waiting and playing the same **Back to the main screen** link shows too, on every big screen, in one place for both states, which comes from the design pass (Leaving a shared screen)."
- "**Fit**: with up to 8 players, their names up to the 20 characters a name may have (§4), the play area keeps everything inside its own box, under the top padding and above the announcement band, waiting and ended alike, on every window from 1280×720 up (1280×720, 1366×768, 1280×800, 1440×900 and 1280×1024 among them, as at 1920×1080), at every height between those too. It holds with any of the option lines on, up to all three, and with the address players really open (`onset.joaotorr.es`)"
- "The Back to the main screen link (Leaving after the game) is inside this fit too, down to 1280×720 with 8 players and a wrapped headline, and so is the same link while waiting and playing (The way out), with the three option lines on and with 18 cards."
- "The QR is never under 160px"

One reading to follow: "inside this fit" means the link fits the window and overlaps nothing, with every part above still whole. It may sit in the screen's own padding.

**8. Big screen, Small windows**

- "a window narrower than 1280px or shorter than 720px, down to 360px on its shorter side (phones from 360×640 and 640×360, the `bin/screens` phones at 375×667, 390×844, 667×375 and 844×390, tablets at 768×1024 and 1024×768, a split laptop window), takes one of two layouts in place of the two columns, chosen by the viewport alone, as the player screen's are: **portrait** (narrower than tall, or square) and **landscape** (wider than tall). Every part the bullets above name stays, in every state: the room tile once play starts, the Players scoreboard with every player's row, the deck line, the board, the announcement band while playing [...], the waiting hero with its QR, the **Join from this computer →** link and the option lines, the pills with their ✓, bot mark, level and remove controls, the add-bot control, Start game, the ended headline, podium, **Play again**, **Back to the main screen** in every state (The way out), and the settings button, at the top right in both layouts"
- "What holds everywhere still holds here, with 8 players of 20-character names and 18 cards, waiting, playing and ended: no page scroll, the cards shrinking to fit (§10, Component); nothing overlaps; no line breaks inside a word"

**Tap feedback**

- "Plain text links (**Join from this computer →**, **Show on a big screen →**, **Back to the main screen**, the byline footer) keep their hover and focus looks only"

### TV screen (boards 5 and 6)

**TV screen > What it shows**

- "The room's screen has one link, **Back to the start page**, to `/tv`, in every state (Leaving a shared screen), and no control: no Start game, Play again, add-bot, level, remove or options control, **Join from this computer →**, **Back to the main screen**, settings button or byline footer."
- "**Waiting**: the QR, "Scan to join, or open HOST and enter" with the room code, the room's option lines and the player pills with their ✓ and bot mark. Where Start game stands, one line: "n of m ready" and "Tap I'm ready on your screen to start", or, while the room cannot start, "Need at least 2 players" or "Need a person to play" alone. In a room created on the TV screen that nobody has joined yet, that line is "The first to join picks the game options""
- "**Playing**: the room tile, the scoreboard with its claiming row and its Locked and Forfeited tags, the deck line, the board and the announcement band with every panel."
- "**Ended**: "Game over", the headline and the podium, the room tile and the final scoreboard. Where Play again stands, one line: "Tap Play again on your screen", followed once someone has voted by "waiting for n more""

**TV screen > How it updates**

- "**Lost connection.** The last screen stays. After 3 failed requests in a row a small line, "Reconnecting…", shows until a request succeeds, at the top left in a row of its own that is always there, so it covers nothing and moves nothing."
- "**Scripts off**: the page shows the room as it was when it loaded, with the line "This screen needs JavaScript to update." in that same row"

**TV screen > How it is built and drawn**

- "**Not used in its CSS or script**, since Chromium 69 lacks them: flex `gap`, `aspect-ratio`, `min()`, `max()`, `clamp()`, `inset`, `:is()`, `:where()`, `:has()`, `:focus-visible`, `@layer`, container queries, `oklch()`, `color-mix()`, CSS nesting, `dvh`, optional chaining, `??`, private fields and ES modules."
- "**Dark theme only**, whatever the `theme` cookie says, in the dark theme's colors (§10, Themes)"
- "**Size.** Landscape only, one layout sized in `vw` and `vh`, inside a margin of 5% of the screen on every side, since a TV may crop its edges. It fits 1920×1080, 1920×980, 1536×780 and 1280×720 with 18 cards and 8 players with 20-character names, in every state, with all three option lines and the **Back to the start page** link: no page scroll, nothing overlapping, a name that does not fit cut with an ellipsis. The QR is never under 160px."

## Design rules

Quoted verbatim from docs/design-system.md, v31. The boards were last handed off at v31, so nothing has changed since them in the design system.

### Tokens

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |
| Focus outline, 2px, offset 2px (v30: the TV screen's code form takes a thicker ring in `tv-focus` instead, Shared: Rules added in v30) | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) | |

- `tv-focus` (v30, dark only), `#93C5FD` (blue-300): "The focus ring on the TV screen's code form, nowhere else: 9.8:1 on the `gray-900` card and the `gray-900` Card colors track, 11.2:1 on the `gray-950` page around Create a room"

The spec now gives the same ring to the TV room's link, so "nowhere else" ends: return the token's new use under New or changed rules.

### Back to the main screen link (Components)

- "Back to the main screen link (v15, ticket 123): "Back to the main screen", one link reused on the big screen's Ended state and on every player screen's Game over (SPEC, Leaving after the game). A plain `<a>` to the landing, same tab, no confirmation, sans (not the display face), weight 600, underlined, no fill, no border, no icon or arrow. The color is the link role of Shared: Themes (v6), the one the join page's "Use this screen as the big screen instead" and the big screen's "Join from this computer →" use. It always sits on the page ground, never on the `gray-900` standings panel."
- "Big screen: 24px text on a 40px click box (padding 4px 8px, radius 8), underline 2px with a 6px offset, from 1010px tall up; under 1010px tall 20px text on a 24px click box (padding 0 4px, radius 6), underline 2px with a 4px offset. Gap above it 24px at 1080px tall and up, 16px from 1010 to 1079, 8px under 1010. Dark `blue-400` on `gray-950` 7.92:1, light `blue-700` on `gray-50` 6.41:1"
- "Hover, only where the device hovers (`@media (hover: hover)`): the color steps one stop and the underline thickens by 1px. Big screen dark `blue-400` to `blue-300` (11.17:1), light `blue-700` to `blue-800` (8.35:1), underline 2px to 3px."
- "Keyboard focus, everywhere: the focus outline, 2px `blue-500`, offset 2px, radius 8 (6 on the 24px big screen box): 5.48:1 on `gray-950`, 3.52:1 on `gray-50`"
- Small windows, ended: ""Back to the main screen" 15px on a 24px box, 4px under"
- "The link is a plain text link in the existing link role, never a quieter gray (a gray link under a filled button reads as a label) and never filled or bordered, so Play again stays the one primary action" (Shared: Rules added in v15)

These sizes are the ended link's. The new link keeps its color, weight, underline and states; its text may be smaller than the ended link's where that makes it quieter or lets it fit, never under a 24px tall click box.

### Settings button placement, and the corner it shares

- "Big screen (v25, ticket 215; Shared: Rules added in v25): 56×56, top right, 40px in from the top and the right, the room tile beside it at 344px wide (playing, ended) or the add-bot tile under it (waiting); the menu opens below it, 12px under, its top at y 108 at 1280×720. Small windows: at the page padding's corner, the v22 sizes (56×56 on L2 and L3); portrait in the top row above Players, landscape heading the right column beside the room tile (180, 224, 256px) or above the add-bot control; the menu 8px under it (top 64px on P1, 56px on L1)"
- "Wide, Waiting: the add-bot tile's three 22px buttons need the full 416px, so the tile sits under the button at full width and the rail starts 72px lower (56 + 16). Fit (window height less 80): 626 of 640 at 1280×720 (14 spare), 626 of 688 at 1366×768, 710 of 720 at 1280×800 (10 spare), 710 of 820 at 1440×900, 912 of 944 at 1280×1024, 912 of 1000 at 1920×1080. Playing and ended keep 550, 654 and 856 as before. Not taken: the button above the rail in every state, which fails 1280×800 playing by 2px"
- "Small windows, landscape (L1, L2, L3): the room tile sits beside the button at 180px on L1 (224 − 36 − 8), 224px on L2 (288 − 56 − 8) and 256px on L3 (320 − 56 − 8); while waiting the add-bot control sits under the button. [...] Playing and ended, the right column shrinks by the button and its gap: 44px on L1 (640×360 326 to 282 of 336, 667×375 342 to 298 of 351, 844×390 342 to 298 of 366), 64px on L2 and L3. Waiting is unchanged (667×375 342 of 351), the button and its 8px moving from the foot to the head. The left column is unchanged"
- "Small windows, portrait (P1, P2): the v22 footer row (the room tile or the add-bot control, and the button) moves to the top, above the Players section, the first thing on the screen, at the same height (44px P1, 56px P2) and gap (12px, 16px). Every portrait total is unchanged (375×667 Waiting 598 of 643, 390×844 636 of 820)"

### Big screen, wide: fit

- "What each window takes with 7 or 8 players (the play area is the window's height less 248px: two 40px paddings, the 24px gap, the 9rem band [...])":

| Window | Play area | Hero, gaps, Start game | Room for pills | Pills | Pill block |
|---|---|---|---|---|---|
| 1280×720 | 472px | 224 + 8 + 8 + 64 | 168px | small, cap half | 154px (4 rows) |
| 1366×768 | 520px | 240 + 20 + 20 + 80 | 160px | small, cap half | 154px |
| 1280×800 | 552px | 240 + 20 + 20 + 80 | 192px | small, cap half | 154px |
| 1440×900 | 652px | 300 + 24 + 24 + 80 | 224px | 24px text, 44px tall (6px top and bottom, from 820px to 1009px tall, the size of the up-to-6 pill under 768px), 12px gaps, cap half | 212px |
| 1280×1024 | 776px | 336 + 32 + 32 + 80 | 296px | as built (24px text, 56px tall, 16px gaps), cap half | 272px |
| 1920×1080 | 832px | 384 + 48 + 48 + 96 | 256px | as built (30px text, 68px tall, 16px gaps), cap a third | 236px (3 rows) |

- "Big screen hero with three option lines: compact steps that apply only when three lines show. Under 800px tall (1366×768, 1280×720): the scan line 20px on 24px, two lines, 48px (saves 16), the code 52px not 64px (12), the rules line's top margin 6px (6), each option line's top margin 4px (6), 40px in all; the text column comes to about 218px to 224px, no taller than the 224px QR column, so 1280×720 keeps its 4px spare."
- "1280×900 (build 258, the tightest of the taller windows): the text column 307px against the QR column's 300px, 4px spare."
- The deck line while playing is "the 36px row's content at the top right, so no card, band or rail row moves"

### Big screen, small windows

- "The viewport alone picks the layout: below 1280px wide or 720px tall, the small-window layout, portrait when the height is at least the width, landscape otherwise. No page scroll in any state"
- "Portrait P1, under 600px wide: 12px page padding, 8px to 12px gaps, a 44px footer row, the settings button 44×44 (radius 12, 20px icon)" (the footer row is the top row since v25)
- "Portrait P2, 600px wide and up: 24px padding, 16px gaps, a 56px footer row, the settings button 56×56"
- "Landscape L1, under 420px tall: 12px padding, a 224px right column, the settings button 36×36 (radius 10, 18px icon, as the L1 boards draw it)"
- "Landscape L2, 420px to 719px tall: 20px padding, a 288px right column"
- "Landscape L3, 720px tall and up while under 1280px wide: 24px padding, a 320px right column"
- "The band's height, the same in every playing state on one window: 144px (9rem, as built) at 500px tall and up, 112px from 420px to 499px, 80px under 420px."
- "Players scoreboard rows, portrait: 28px under 780px tall (2px apart), 36px from 780px (4px apart), 44px on P2 from 900px; 8 rows in 2 columns of 4, filled column first. Landscape: one column of 8, 24px rows on L1 (22px under 370px tall, 2px apart), 36px on L2, 44px on L3"
- "Scoreboard, portrait: "PLAYERS" 11px, 0.1em, secondary on a 20px line, the "Scores hidden" note (12px, 14px mark) at its right in a Hide scores room; [...] L1: "PLAYERS" 10px, the note 11px with a 12px mark"
- "Room tile: portrait footer (the top row since v25), 44px tall, panel, radius 12, padding 4 12, "ROOM" 11px and the code 20px display on one line, the address 12px under. L1: 64px tall, padding 9 12, "ROOM" 10px and the code 22px, the address 11px; 180px wide beside the 36px button since v25"
- "Add-bot control: in the portrait footer (the top row since v25) while waiting, in the room tile's place, a 72px label column ("Add a bot" 14px semibold, the disabled reason 12px secondary under it) and the three level buttons, 36px tall, radius 10, 6px apart, 13px semibold with a 12px "+". L1: a 64px tile at the top of the right column (under the settings button since v25), "ADD A BOT" 10px then three 30px buttons, radius 8, 12px with an 11px "+"."
- "Deck line: right-aligned, a 24px row (20px on L1), 13px secondary (12px on L1), the number or level word 18px display bold (16px on L1); the deck marker's bars 5px wide, 3px apart, 6, 9 and 12px tall, 1.5px edge, 8px from the words"
- Fit, waiting: "P1 scoreboard 142 + 12 + hero 188 + 8 + rules 32 + 8 + pills 108 + 8 + start 36 + 12 + footer 44 = 598 of 643 at 375×667 (45 spare); 360×640 about 3 spare; 390×844 (36px rows) 636 of 820. P2: 640×800 688 of 752, 768×1024 720 of 976. L1: hero 188 + 8 + pills 108 + 8 + start 36 = 348 of 351 at 667×375 and of 366 at 844×390; at 640×360 (under 370 tall) gaps 4, start 32, pills 3px apart, 333 of 336. L2 1280×600 458 of 560; L3 1024×768 490 of 720."
- Fit, playing with 18 cards (the right column figures here are from before v25; since v25 they are 44px less on L1 and 64px less on L2 and L3):

| Window | Step | Board area | Card | Note |
|---|---|---|---|---|
| 360×640 | P1 [144] | 218px tall | 48×67 | fixed 422 (padding 24, scoreboard 142, deck 24 + 8, band 144, footer 44, gaps 36); grid 328 of 336 wide |
| 375×667 | P1 [144] | 245px | 51×72 | width-limited, 346 of 351 |
| 390×844 | P1, 36px rows [144] | 384px | 54×76 | fixed 460, width-limited |
| 640×800 | P2, 36px rows [144] | 288px | 63×88 | fixed 512 |
| 768×1024 | P2, 44px rows [144] | 480px | 108×152 | gap 12, fixed 544 |
| 640×360 | L1, 22px rows [80] | 380 × 222 | 48×68 | right column 326 of 336 |
| 667×375 | L1 [80] | 407 × 237 | 52×73 | right column 342 of 351 |
| 844×390 | L1 [80] | 584 × 252 | 56×78 | right column 342 of 366 |
| 1280×600 | L2, 36px rows [144] | 932 × 368 | 80×112 | gap 16, right column 504 of 560 |
| 1024×768 | L3, 44px rows [144] | 632 × 524 | 92×129 | gap 16, width-limited, right column 576 of 720 |

### TV screen

- "Units: heights, text, paddings and radii in `vh`, column widths in `vw`, inside a margin of 5vw at the sides and 5vh at the top and bottom. One layout, no steps by window size, and no size is "the smaller of two", since `min()` is missing there."
- "Fixed heights with `box-sizing: border-box`: nothing in the playing column grows with its content, so the board never jumps"
- "Focus, on the code form only: a 0.6vh ring in `tv-focus` past 0.5vh of the ground the control sits on, a `box-shadow` of two spreads with `outline: none`, on `:focus`, since `:focus-visible` is missing there. It replaces the 2px `blue-500` outline on this page only. The control's own border does not change" (the room's link now takes it too)
- "The room, every state: a left column of 61.5vw and a rail of 26vw, 2.5vw between them"
  - "Left, playing: status row 4.5vh, gap 2, board 65.5, gap 2, band 16, the whole 90vh"
  - "Left, waiting and ended: status row 4.5vh, gap 2, then the content centred in 83.5vh"
  - "Rail, playing and ended: the room tile 16vh (`gray-900`, radius 2.4vh, padding 1.6vh 1.8vh), gap 2.4, "Players" 4, then rows of 7.6 with 0.7 between, radius 1.6vh. Waiting has no tile, so "Players" is at the top"
- ""Scores hidden" sits at the right of the "Players" line, 2.4vh"
- **TV status row**: "The first row of the room's left column in every state, 4.5vh tall, always there, so nothing moves when its words come or go."
  - "Left end: "Reconnecting…" after 3 failed requests in a row, or "This screen needs JavaScript to update." with scripts off, 2.7vh semibold `gray-300`. In a place of its own, so it covers nothing in any state"
  - "Right end, while playing: the deck line (the number or level 4vh, the words 2.7vh), with the deck level marker in a Deck levels room (Components > Deck level line). Empty while waiting and once ended"
- **TV vote line**: "One 5vh line where the big screen has Start game or Play again. Text, never a button look: no fill, no border." Waiting: ""6 of 8 ready" (display, 4vh, bold, white), then "Tap I'm ready on your screen to start" (3vh, `gray-300`), 2.2vh apart". Ended: ""Tap Play again on your screen" (display, 4vh, bold, white), then, once someone has voted, "waiting for 3 more" (3vh, `gray-300`)"

| Part | Unit | 1920×1080 | 1280×720 |
|---|---|---|---|
| Margin, sides / top and bottom | 5vw / 5vh | 96 / 54px | 64 / 36px |
| Focus ring, width / gap | 0.6 / 0.5vh | 6.5 / 5.4px | 4.3 / 3.6px |
| Left column / rail | 61.5vw / 26vw | 1181 / 499px | 787 / 333px |
| Status row, height / text | 4.5 / 2.7vh | 49 / 29px | 32 / 19px |
| "Players", height / text | 4 / 2.4vh | 43 / 26px | 29 / 17px |
| Scoreboard row, height / between | 7.6 / 0.7vh | 82 / 7.6px | 55 / 5px |
| Row: name / score / hidden mark | 3 / 4.5 / 3.8vh | 32 / 49 / 41px | 22 / 32 / 27px |
| Row: dot / bot mark / side padding / between parts | 2.2 / 2.7 / 1.8 / 1.4vh | 24 / 29 / 19 / 15px | 16 / 19 / 13 / 10px |
| Locked and Forfeited pill, height / text / side padding | 3.4 / 2 / 1.1vh | 37 / 22 / 12px | 24 / 14 / 8px |
| Room tile, height / "Room" / code / host | 16 / 2.2 / 6 / 2.4vh | 173 / 24 / 65 / 26px | 115 / 16 / 43 / 17px |
| QR / tile padding / tile radius | 30 / 2.6 / 2.4vh | 324 / 28 / 26px | 216 / 19 / 17px |
| QR tile to the words | 2.5vw | 48px | 32px |
| "Scan to join, or open" / address line | 3 / 3.4vh | 32 / 37px | 22 / 24px |
| Room code | 10vh | 108px | 72px |
| Rules line, on two lines | 2.4vh | 26px | 17px |
| Option lines, text / mark | 2.7 / 3vh | 29 / 32px | 19 / 22px |
| Pill, width / height / text | 30.2vw / 6vh / 2.9vh | 580 / 65 / 31px | 387 / 43 / 21px |
| Pill gaps, across / down | 1.1vw / 1vh | 21 / 11px | 14 / 7px |
| Vote line, height / first part / rest | 5 / 4 / 3vh | 54 / 43 / 32px | 36 / 29 / 22px |
| Board height | 65.5vh | 707px | 472px |
| Deck line, number or level / words | 4 / 2.7vh | 43 / 29px | 29 / 19px |
| Deck marker, width / height (40×30 viewBox) | 4.4 / 3.3vh | 48 / 36px | 32 / 24px |
| Band, height / side padding / radius / edge | 16 / 3 / 2.4 / 0.25vh | 173 / 32 / 26 / 2.7px | 115 / 22 / 17 / 1.8px |
| Band headline: Claiming, Correct, Forfeited, text / line | 5 / 5.8vh | 54 / 63px | 36 / 42px |
| "Game over" | 2.8vh | 30px | 20px |
| Headline, short / long | 10 / 6.4vh | 108 / 69px | 72 / 46px |
| Podium column, width / between | 17 / 1.2vw | 326 / 23px | 218 / 15px |
| ★ / first name / other names / points | 5 / 3.8 / 3.2 / 2.6vh | 54 / 41 / 35 / 28px | 36 / 27 / 23 / 19px |
| Bars, first / second / third | 32 / 21 / 14vh | 346 / 227 / 151px | 230 / 151 / 101px |

Spare px in the worst case of each state:

| Column | 1920×1080 | 1920×980 | 1536×780 | 1280×720 |
|---|---|---|---|---|
| Waiting, left, height | 52 | 47 | 37 | 35 |
| Waiting, rail, height | 219 | 199 | 158 | 146 |
| Playing, 18 cards, left, height | 0 | 0 | 0 | 0 |
| Playing, 18 cards, board, width | 124 | 222 | 182 | 83 |
| Playing and ended, rail, height | 21 | 19 | 15 | 14 |
| Ended, left, height | 77 | 70 | 55 | 51 |

The TV link has no look yet. Start from the big screen's: sans, 600, underlined, the link role's dark color, no fill, no border, no icon or arrow, in `vh`. Settle its size, its box and its hover, and return it as a component.

## Boundaries

- Change no existing board: this brief names none to redraw. The six boards are new, self-contained and placed in a row of their own under the canvas's last row, with a title for ticket 271
- For a built screen, the redrawn board is the truth: the new boards win over the older ones for the link and for whatever you moved to make room for it, and for nothing else
- For every other part of these screens the code is the truth. All of them are built, and some changed after their boards were drawn: the hero's text sizes with option lines (build 258), the TV cards' corner radii (build 262), the TV start page (build 268, not drawn here). This brief's sizes come from the design system and the code, so where an older board differs from the brief, follow the brief
- The two links' words are fixed: **Back to the main screen** and **Back to the start page**. Add no other words to the screens
- Tokens only: no new color unless no existing one meets the ratio, and then named under New tokens with its ratios
- Nothing new in what the screens do: no confirm, no icon, no menu, no "game still running" note, no second link, nothing on the player screen
- No em dash and no Oxford comma in any words shown on a screen

## The return format

At the end of the work, give the return in exactly this form:

```
Design return for tickets 271.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Write `None` under a heading with nothing in it. Begin the return with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

## How every reply ends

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
```
