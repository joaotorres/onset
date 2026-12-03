Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v13, 2026-12-03.

# Design brief: ticket 110

## Context

Onset is a real-time multiplayer web version of the card game Set. Each player plays on their own player screen, a phone or a computer, and an optional big screen (a TV or laptop) shows the room to the whole table. Every page comes in two themes, Dark and Light, picked per browser in the settings menu, and the cards come in two palettes, Classic (red, green, purple) and Color-blind (blue, orange, magenta, with a color mark), picked per browser too. A light screen changes colors only: every element, size and position is the dark screen's (Shared: Rules added in v6).

Glossary terms these screens show:

- **Deck levels**: "A game option, chosen with the game's mode when a room is created, that shows how far the game is through the deck as beginning, middle or end instead of the number of cards left. It is separate from Hide scores and from the mode, so any mix is allowed."
- **Hide scores**: "A game option, chosen with the game's mode when a room is created, that keeps every points number off every screen until the game ends. Players still see each other and their colors, scoreboards run in join order meanwhile, and the final standings are the reveal."
- **Player screen** and **Big screen**: "One player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote." and "An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player."
- **Room**: "One game, identified by its six-character room code, from waiting through play to the end."
- **Host**: "The browser that created a room, marked by its `host_game` cookie. Not a player: it gets the big screen's Start game and Play again and adds and removes bots, and every host action checks the cookie. The player who joins from that browser is recorded only so their player screen shows the add-bot control; it grants them nothing else."

Ticket 110 adds a second game option, **Deck levels**. The host ticks a second checkbox on the landing, right under Hide scores, when creating the room. From then on no screen shows how many cards are left in the deck. Where "N cards left in the deck" shows today, on the big screen's top right while playing and on the player screen's Deck line under the board in every layout, the screen shows one of three levels instead, "Deck: beginning", "Deck: middle" or "Deck: end", with a three-step marker beside the words, one, two or three steps lit. The words carry the meaning and read at 2 m; the marker is the glance. The waiting screens (the big screen's hero, the player screen's Waiting) say, in one line, that the deck shows as beginning, middle or end.

Deck levels is independent of the mode and of Hide scores, so any mix is allowed: a room can have either option, both or neither. Ticket 109 (Hide scores, design system v13) is drawn already; its boards leave room for this ticket's second checkbox and second waiting line, and this brief draws into that room. 109 is not built yet (its boards are the design, not the code).

## What to design

Eight boards. A ticket alone over six boards still goes in one round, and this brief holds 110 alone. Each board is self-contained (imports no themed component, as the "11 · Bots" to "14 · Hide scores" boards are), so no existing board changes. They are added in a new row under a new title note, "15 · Deck levels (ticket 110)", below the "14 · Hide scores" row (that row's tallest board, `hide-big-correct-dark`, is 1080px tall at y 53818 and ends at y 54898; put the title note at x 0, y 55378, in the same `title1` kind, and the boards at y 55658, 80px apart left to right starting at x 0, a board with a callout as wide as the callout makes it, as `hide-big-correct-dark` (3020px) and `hide-landing-d-dark` (2200px) are). Read each starting board first and start from it, then draw the changes. Starting boards are the closest built look; where one and the design system differ, the design system wins (Changed since the boards, below).

The new parts, drawn once and reused:

1. **The checkbox** on the landing, the second of the form: same 44px row, 24px box and looks as the Hide scores checkbox (Components > Hide scores checkbox), directly under it, unchecked by default. SPEC leaves its label to you: write one that reads as the pair of "Hide scores until the end" (the spec's own phrase for the option is "Show the deck as levels"; use it or a better one, say which in the return). It must not push the landing past 727px on the phone board or 860px on the desktop board.
2. **The deck level line**, "Deck: beginning", "Deck: middle", "Deck: end", with **the three-step marker** beside the words. SPEC leaves the marker's form, the steps' colors and the line's size to you. Rules: the marker is decorative, `aria-hidden`, skipped by a screen reader; the words alone say the level, so the marker may never be the only sign; it shows no number; the lit and unlit steps must be told apart without color alone (a graphic: 3:1 for the lit steps against their surface, and say what the unlit steps measure); it holds in both themes; it replaces "N cards left in the deck" in the same place and the same slot, in every layout, so no board, SET!, pill slot or footer moves; it is one design at the big screen's size and at the player screen's three sizes. No transition between levels is specified: draw none, and say under Open questions if you think one is needed.
3. **The waiting line**, "The deck shows as beginning, middle or end", on the big screen's hero and the player screen's Waiting, set beside the Hide scores line of v13 (Components > Hide scores line) when both options are on. SPEC gives the words; you give the place, size, weight and whether a mark goes beside it (the Hide scores line has an eye-off mark; a small marker of this option, or none, is yours to decide). Say which of the two lines comes first.

The boards, each at its screen's widths from the design system's screen anatomy, themes alternating so both show every change. A board's option state is given: draw exactly it.

1. `deck-landing-d-light`: Landing, desktop, 1280×860, light, the page board with the byline footer. Start from `hide-landing-d-dark` (the v13 board, dark) drawn in the light values of Shared: Themes (v6), or from `LandingTh`; the v13 checkbox and form order win over either. Both checkboxes in the form, between the toggle and Start a game: Hide scores unchecked, Deck levels checked. Standard selected.
2. `deck-landing-p-dark`: Landing, phone, 375×727, dark, the page board with the byline footer. Start from `hide-landing-p-light` drawn in the dark values. Phone order: the join form, the divider, the toggle, both checkboxes, Start a game. Both checkboxes checked. The hardest fit: the 109 return found the phone's content 660px of 667px with a second 44px row directly under the first, and 686px (19px over) with "Room not found" showing. Draw the default state (no error) at 727px with the footer at the foot, and answer the "Room not found" state in the return under Open questions, with the arithmetic and what you would let drop (SPEC §8 Byline footer, Where: when the content is taller than the screen the footer follows it and the page grows).
3. `deck-big-play-dark`: Big screen, playing, 1920×1080, dark, Classic cards. Deck levels on, Hide scores off: the rail shows real scores in score order. Idle (no claim running, the band says "Spot a Set? Hit SET! on your screen.", no pick rings, no panel), 12 cards, 5 players, one row Locked. Start from `claim-big-dark` with its claim removed (the v12 board; the older `l-big-*` boards draw the yellow band). The deck line at the top right shows level "middle". Beside the frame (a callout outside the 1920×1080 frame, as `hide-big-correct-dark` does): the line at all three levels, "beginning", "middle", "end", at the big screen's size, in both themes, with the contrast ratios of the words and of the lit and unlit steps.
4. `deck-big-waiting-light`: Big screen, waiting, 1280×800, light, 8 players with long names and 3 bots. Both options on, so the hero carries two option lines: "Scores are hidden until the game ends" and "The deck shows as beginning, middle or end". Start from `hide-big-waiting-light` (v13; it wins over `bot-big-long800-light` where they differ) and add the second line. This is the hardest hero (the design system's 1280×800 arithmetic: a 552px play area, a 514px hero with one option line, 38px for the 154px pill block). The rail's Players scoreboard keeps v13's hidden-score marks and "Scores hidden" note. A room with only Deck levels has one option line, the same as the Hide scores board draws: derived, not drawn.
5. `deck-waiting-p8-light`: Player screen, Waiting, portrait, 375×667, light. The host's own screen, 8 players with 3 bots, voted, add-bot control disabled, remove controls, both options on, so two lines under "You're in". Start from `hide-waiting-p8-dark` in the light values. No page scroll with 8 players. The 109 return worked out that a second line makes the body 557px of 553px and the body gap steps from 14px to 12px (549px, 4px to spare): draw it so, or say what you do instead.
6. `deck-play-p8-dark`: Player screen, play, portrait, 375×667, dark, idle, 8 players, 18 cards, Deck levels on, Hide scores off: the scoreboard chips show real scores in score order (ties in join order). Start from `PlayPortraitTh` in the dark values, with the changes of Changed since the boards below (a locked chip in muted text, the viewer "Ada" with the own chip, Classic cards, one Locked chip). The deck line under the board shows level "beginning". Beside the frame (a callout): the player screen's deck line at all three levels in each of the three layouts' sizes (portrait, landscape, computer), in both themes, with ratios.
7. `deck-play-l-light`: Player screen, play, landscape, 667×375, light, idle, 8 players, 18 cards, both options on: hidden-score marks and the "Scores hidden" note in the scores column, and the deck line at level "end". Start from `hide-play-l-dark-found` with the found-set banner removed (idle) in the light values. The Hide scores note sits "directly under the 8 rows in the scores column, before the deck line (30px spare in that column)" (v13): the level line must fit with it, and nothing, SET!, the pill slot or the board, moves.
8. `deck-play-c-dark`: Player screen, play, computer, 1024×640, dark, idle, 8 players, 18 cards, both options on, level "middle". Start from `hide-play-c-light` in the dark values. The deck line sits under the board, centred on it, with the "Room CODE" footer directly under it, centred the same way: the two lines share one centre. The scoreboard panel's note sits on its top border (v13).

Not drawn, derived from these: the Waiting screens in landscape and computer (say in the return whether the second line fits, arithmetic on `bot-waiting-l7-dark` and `bot-waiting-c7-light`, 7 players, host: the design system's Open questions give 3px and 2px to spare with two lines), the big screen at 1280×720 (say whether two option lines fit the hero there, arithmetic on `bot-big-long720-dark`), the big screen's hero at 1920×1080 (where the lines keep their 24px sizes: say whether two lines fit), rooms with only one option on a Waiting screen (one line, as 109 draws), the portrait play board at 3 players and 12 cards, the Color-blind cards and every theme and palette combination not named. The game over screens and the big screen's ended state show no deck line: unchanged.

## Spec facts, per screen

Quoted from SPEC.md, each with its heading.

### Deck levels (the whole section, `## Deck levels`)

> A game option, chosen when the room is created, that shows how far the game is through the deck as one of three levels, beginning, middle or end, instead of the number of cards left, so players know roughly where the game stands, as with a real deck on the table, and never the count.
>
> - **The choice**: the landing's second checkbox (§8, Landing), beside the Standard and First to 5 toggle and Hide scores. It is stored on the room as `Game#deck_levels` (§4), fixed for its life: nothing changes it afterwards, and it is not in the settings menu. It is independent of the mode and of Hide scores, any mix allowed. Play again keeps it. A room made before the option has it off.
> - **The levels**: from `deck.size`, the cards left in the deck. The deck holds 69 cards after the first deal of 12 (§2 The deck, Round flow), so the levels are equal thirds of those 69: **beginning** at 47 to 69 cards left (`Game::DECK_BEGINNING_MIN`, 47), **middle** at 24 to 46 (`Game::DECK_MIDDLE_MIN`, 24) and **end** at 0 to 23. `Game#deck_level` (§4) returns the level and is the one place the cut-offs live. The end level covers the last stretch before the game ends (§2 Round flow, Game end), and in First to 5 a room that ends on points simply ends at whatever level it has reached.
> - **What it says**: "Deck: beginning", "Deck: middle" or "Deck: end", with a three-step marker beside the words, one, two or three steps lit for the level. The words carry the meaning, so they read at 2 m and to a screen reader; the marker is the glance, and a screen reader skips it. The marker's form, the steps' colors and the line's size come from the design pass.
> - **Where it replaces the count**: both lines that show "N cards left in the deck" today, the big screen's top-right line while playing (§8 Big screen, Playing) and the player screen's Deck line under the board in every layout (§8 Player screen, Deck), in the same place and the same slot, so nothing shifts. While the option is on, no screen shows the number of cards left, in any layout.
> - **When the level changes**: with the broadcast that deals the cards that cross a cut-off, as the count changes with any deal. The waiting and game over screens show no deck line, as before.
> - **Never in the page**: the server renders no number of cards left while the option is on, not hidden by CSS and not in an attribute, an accessible name or a hidden element, so viewing the source or a screen reader shows nothing the screen does not. Every view that shows the count asks `Game#deck_count_visible?` (§4). The versions (§7) are unchanged.
> - **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "The deck shows as beginning, middle or end" (§8). Once play starts nothing extra is said: the deck line itself is the explanation. Where the line sits and how it fits comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.
> - **Telemetry**: no event of its own. `deck_levels` rides the room events that carry `mode`, as `hide_scores` does (§17, Custom events).

(Draw no behaviour beyond this. The marker has no accessible name: nothing of it may carry a number, in a title, a label or a hidden element.)

### Landing (`## 8. Landing (`/`)`)

> One page for phones and desktops, split at `lg:` (1024px and up): the actions card is 448px wide, and the brand column needs that much room for the wordmark and the fanned cards. Below `lg:` the phone layout stacks, tablets included. [...] Actions on the right:
>
> - A two-option toggle, **Standard** (selected by default) and **First to 5**, above one **Start a game** button with the sub-line "Play from this screen, then invite the others". Both sit in one form, with no JS: the toggle submits `mode` (`quick` for First to 5). [...]
> - **Hide scores until the end**: one checkbox under the toggle, unchecked by default, inside the same form (no JS): it submits `hide_scores` (`1` when checked). A room created with it hides every points number until the game ends (Hide scores). It works with both modes. A plain checkbox rather than a second toggle, since it is an on and off the words already explain; its look comes from the design pass.
> - **Show the deck as levels**: a second checkbox right under Hide scores, unchecked by default, in the same form (no JS): it submits `deck_levels` (`1` when checked). A room created with it shows the deck as beginning, middle or end where it showed the number of cards left (Deck levels). It works with both modes and with Hide scores, each of the three options on its own. A plain checkbox, as Hide scores is; its label and look come from the design pass.
> - **Have a room code?** field plus **Join**. `GET /join?code=` upcases the code and redirects to the room's join page, or back to the landing with "Room not found" under the field, which comes back empty with a red border.
>
> On phones the join form comes first, since joining is what phones come here for.

Also in force, the byline footer: "It fits inside the first screen: the page is a viewport-tall column in which `main` grows and the footer comes last, so when the content fits the screen the footer sits at the bottom edge and the page does not scroll, and when the content is taller the footer follows it. The footer never overlaps content." (SPEC §8 Byline footer, Where.)

### Big screen (`## 8. Big screen (`/games/:code`)`)

> Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide. Two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload. The join hero holds the only QR on the screen: once play starts, late joining is blocked, so nothing needs one.

> - **Waiting**: a join hero with a 288px QR (smaller on shorter windows: Fit, below) and, under it, a **Join from this computer →** link that opens the join page in a new tab, for someone playing on the same computer as the big screen. A browser holds one player (one `player_token` cookie), so a second player on that computer needs a private window or another browser. Beside the QR, "Scan to join, or open HOST and enter" and the room code at up to 10rem, shrinking with the viewport so it never runs past the play area into the rail. In a Hide scores room the hero also says "Scores are hidden until the game ends" (Hide scores), where the design pass puts it within the Fit rules below. In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels), placed the same way. The hero's text wraps or shrinks the same way. Player pills with a ✓ once ready, bots included with their bot mark (AI opponent). `#start_button`: **Start game** with "n of m ready" beside it, or disabled with "Need at least 2 players", or with "Need a person to play" when every player is a bot. The **add-bot control** (AI opponent) sits in the waiting state, and each bot's pill carries a **remove control** (AI opponent, Removing a bot), both shown on every big screen and accepted from the host only, as Start game is.
> - **Playing**: "N cards left in the deck" top right; in a Deck levels room the deck level instead, "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker beside the words, in the same place and with no number (Deck levels). The card grid (§10). Cards dealt by the last replace get a green outline that fades over 3s. While a claim runs, the cards its player has picked wear a ring in that player's color (§11, Everyone else sees the picks, live).
> - **Announcement band**: always 9rem tall so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen." Otherwise one tinted panel: [...]
> - **Scoreboard**: rows sorted by score, dot, name, big score. In a Hide scores room the rows run in join order and each score is the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag. With 8 players every row shows in full and the rail ends above the settings button (Settings menu below), waiting, playing and ended alike, on laptops down to 1280×720 and 1366×768 as at 1280×800 and 1920×1080: [...]
> - **Fit**: with up to 8 players, their names up to the 20 characters a name may have (§4), the play area keeps everything inside its own box, under the top padding and above the announcement band, waiting and ended alike, on every window from 1280×720 up (1280×720, 1366×768, 1280×800, 1440×900 and 1280×1024 among them, as at 1920×1080), at every height between those too. On a shorter window the join hero (the QR on its tile, the **Join from this computer →** link, the hero text and the room code), the player pills and `#start_button`, and once ended "Game over", the headline, the podium and **Play again**, shrink with the window's height, the code choosing the sizes; at 1280×800 the hero takes the design system's 1280×800 board sizes where they fit (an 80px room code, 24px and 20px hero text, 24px pills with 16px dots for rooms of up to 6, an 80px Start game). The QR is never under 160px, so a phone still scans it, and the link stays on one line under its tile, no wider than it, whatever the device's sans font: the link's font size is at most its tile's width divided by 13.8, room for a font 15% wider than macOS's (the link measures about 12 times its font size there, 12.7 times in Linux's fallback sans), so the fit goes by the tile's width and never by measuring the text, as the pills' rule below does. Long names do not push the hero under that floor: 8 pills of 20-character names wrap to four rows at 1280px wide, so the pills take the long-name layout the design system draws (Screens > Big screen, Waiting pills). Each pill's width is capped, at half the row under 1080px tall and a third of it from 1080px, so 8 pills take at most four rows, three from 1080px. With 7 or 8 players the pills step down by the window's height whatever the names' length: under 820px tall every pill takes the small size (20px text, 14px dots), and from 820px to 1009px the 44px pill with 24px text. The rule goes by the number of players and the window's height, which the page knows without measuring any text, so 8 short names at 1280×800 get 20px pills too. Rooms of up to 6 players keep the built pills, under the cap. Where the hero's height steps would leave the pills too little room between the named windows, the code moves the hero's and the pills' steps, keeping the sizes this bullet and the design system name at the named windows. Each pill shows its whole name where that layout fits it; a name that still does not fit truncates with an ellipsis, as the rail's rows do, while the dot, the ✓, the bot mark and the remove control always show in full. The fit comes first: on a window 1080px tall or more but narrower than about 1770px, a third of the row truncates a bot's name too. The winner's name is never cut: a long one wraps the headline to a second line, and the play area still fits. At 1920×1080 every size is as built for names of up to 10 characters. [History omitted.]

### Player screen (`## 8. Player screen (`/games/:code/controller`)`)

> Full height, no page scroll. A strip of the player's color across the top, "Room CODE" footer. The player screen stands alone (§1): in every playing state it shows the board, the scoreboard and the deck line (the count, or the level in a Deck levels room), so a room needs no big screen. Waiting and game over keep a header with dot, name and score, since their bodies already list every player. In a Hide scores room the header's score is the placeholder on Waiting (Hide scores). Three layouts, chosen by the viewport alone, whatever the input:
>
> - **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.
> - **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.
> - **Computer** (1024px wide and up, Tailwind `lg:`): a board-sized card grid on the left and a side column with the scoreboard stacked above the state's panel, SET! and its pill, so the board keeps the width.

> - **Deck**: "N cards left in the deck" under the board, centred on it; in a Deck levels room "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker, in the same place and every layout, with no number (Deck levels). In the computer layout the "Room CODE" footer sits directly under that line, centred on the board as well, so the two lines share one centre and nothing sits under the side column. Portrait and landscape keep the footer centred on the screen, and so do waiting and game over in every layout, since they show no board.
> - With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit.

> 1. **Waiting**: "You're in", a two-column roster with "you" and ✓ marks, then **I'm ready** (the ready vote, §5 `POST /games/:code/ready`). Once voted: "Ready ✓ · waiting for n more", n counting people only, since a bot is always ready. In a Hide scores room the screen also says "Scores are hidden until the game ends" (Hide scores). In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels). Alone in the room, a player cannot vote: "Waiting for more players to join…" takes the place of I'm ready, so the voted line never reads "waiting for 0 more". A bot in the room counts as a player here, so a person with a bot can vote and play (AI opponent). Bots sit in the roster with their bot mark and ✓.
>
>    On the host's own player screen (the player who joined from the host browser, §4 `host_player_id`) the waiting screen also carries the **add-bot control** (AI opponent), and each bot in the roster a **remove control** (AI opponent, Removing a bot). Other player screens show the bots, not the controls.
>
>    Every player's waiting screen also carries the **invite**, so anyone in the room can bring in the next player; it goes once play starts, since late joining stays blocked, remote players included.
>
>    With 8 players and the invite, and on the host's screen the add-bot control and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640. The exact layout comes from the design pass.

### Hide scores, the parts this ticket meets (`## Hide scores`)

> - **What stays**: every player listed with their dot and color, the claiming row's yellow, the **Locked** tag, "Alex found a Set", "Alex is calling SET!", "N cards left in the deck" (or the deck level in a Deck levels room, Deck levels), the ready marks. [...]
> - **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "Scores are hidden until the game ends", and each scoreboard (the big screen's rail, the player screen's scoreboard) carries a short "Scores hidden" note while the game runs, so a placeholder never looks broken. Where they sit and how they fit comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.

### The data (`### Game`, §4 Data Model) and `POST /games` (§5 Routes)

> `deck_levels` | boolean | default `false`, not null; the room's Deck levels option, chosen when it is created and fixed for its life, independent of `mode` and `hide_scores` (Deck levels). Play again keeps it

> `deck_level` (`beginning`, `middle` or `end` from `deck.size`, by `Game::DECK_MIDDLE_MIN` and `Game::DECK_BEGINNING_MIN`, Deck levels), `deck_count_visible?` (`deck_levels` is false: the one test every view that shows the number of cards left uses).

> `POST /games`: Create room (`mode=quick` for first to 5, `hide_scores=1` for Hide scores: any other value or none is off, Hide scores; `deck_levels=1` for Deck levels, the same: any other value or none is off, Deck levels), [...]

### Game end (`### Round flow`, `## Shared: 2. Game Rules`)

> 6. **Game end**: the game ends **once the deck is empty**, in the same update that deals its last cards [...] In quick mode the game ends when a player reaches 5 points (`Game::QUICK_WIN_SCORE`).

So no playing screen ever shows an empty deck: the end level never reads as 0 cards left, and no "deck empty" state is drawn.

### Colors and contrast (`## Shared: 10. Cards and visual system`, Visual system)

> - **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike (the "Room CODE" footer, the big screen's empty band text, "No one yet" and a locked player's entry on its scoreboard, the "/N" of a No Set vote count, the join page's hint under the colors, the tray slot numbers), and the placeholders in form fields, as the white-on-color rules in the meaning table below are. The labels of disabled controls are exempt, as WCAG makes them, and keep the disabled looks `docs/design-system.md` gives
> - **A form field's border at rest** at least 3:1 against the field's fill and against the surround, because a field sits on a surface close to its fill and its border is all that shows it. Today the room code field on the landing and the name field on the join page

> | Color | Meaning |
> |---|---|
> | blue-600 | SET! and primary actions |
> | violet-600 | quick game |
> | yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen). [...] |
> | purple | No Set. It used to be red; red now only means wrong or locked |
> | red | wrong claim, timeout, lockout |
> | green | ready, correct, start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

The checkbox is a control: hold its box edge to 3:1 against the surface it sits on and its label to the 4.5:1 text rule, in both themes, as v13 does. The deck line's words are text: 4.5:1. The marker's steps are a graphic: 3:1 for the lit steps. A step lit must read as lit without relying on hue (a level is told by how many steps are lit, and the words repeat it).

## Design rules, quoted verbatim from docs/design-system.md v13

### Shared: Tokens (excerpt)

> | Token | Value | Use |
> |---|---|---|
> | `--font-display` | Bricolage Grotesque, ui-sans-serif, system-ui, sans-serif | Display text only |
> | `muted` (v7, dark only) | `#7C8390`, on the gray hue a third of the way from `gray-500` to `gray-400`, outside the Tailwind palette | Dark muted text and dark form placeholders (Shared: Themes (v6), Text). Light muted stays `gray-500` |

> Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

> v2 adds no tokens: every new color is from the Tailwind default palette. v7 adds `muted`, the one color outside it. [...] v13 adds none: the hidden-score mark and the "Scores hidden" note take the text color of the row or screen they sit on, the checkbox the field border at rest, `blue-600` and the focus outline.

### Shared: Themes (v6)

> Two themes, Dark and Light, each color one CSS value per theme keyed on `<html>`, on the same markup. Dark is every value this file gave before v6, but for the three dark rows v7 raises to contrast (ticket 46): muted text, placeholders and the field border at rest. Ratios are WCAG contrast on the value's own ground: the light page (`gray-50` `#F9FAFB`) unless stated; dark ratios, where given, on `gray-950` `#030712` unless stated. Every value is from the Tailwind default palette but dark `muted` `#7C8390` (Shared: Tokens).
>
> Surfaces and borders
>
> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
> | Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
> | Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
> | Own scoreboard entry | `gray-800`, border `gray-500` | `gray-100`, border `gray-500` | |
> | Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
> | Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
> | Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |
> | Field border at rest (the landing's room code field, the join page's name field) | `gray-500` (v7, was `gray-700`): 3.67:1 against `gray-900`, 4.16:1 against `gray-950`, so 3:1 against fill and surround on the landing phone, the landing desktop actions card and the join page; `gray-600` is 2.34:1 on `gray-900` | `gray-500` | 4.84:1 on white, 4.63:1 on `gray-50` |
> | Input fill | `gray-950` (desktop), `gray-900` (phone) | white | ground |
>
> Text
>
> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
> | Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
> | Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
> | Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
> | Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |
> | Placeholder (v7: room code and name fields) | `muted` `#7C8390`: 4.65:1 on the `gray-900` fill, 5.28:1 on the `gray-950` desktop fill | `gray-500` | 4.84:1 on white |
>
> Dark text ladder on `gray-950` (v7): primary 19.27:1, values 16.25:1, body 13.66:1, secondary 7.93:1 (6.99:1 on `gray-900`), muted 5.28:1. Muted stays a step apart from secondary rather than merging into `gray-400`, so the footer, the empty band, "No one yet" and a locked player's row stay quieter than labels and the deck line, and dark keeps the five steps light has.
>
> Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

> Disabled, rings, outlines and the rest (rows used here)
>
> | Role | Dark | Light |
> |---|---|---|
> | Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
> | Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
> | Segmented control, unselected text | `gray-400` | `gray-600` |
> | Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |

The deck line is "Secondary (`gray-400`: labels, deck line, "you", byline)" by that table: its words take secondary text unless you find a reason in a board, and say so.

### Shared: Rules (excerpts)

> - Player screen card size, in every layout: `cw = floor(min((boardW - (cols - 1) * gap) / cols, ((boardH - 2 * gap) / 3) * 5 / 7))`, `cols = cards / 3`, gap 5px on phones and 12px on computer. At 8 players and 18 cards: portrait 54×76, landscape 55×77, computer 106×148. Portrait at 3 players and 12 cards: 71×99. Landscape shrinks the cards to fit the width, with no sideways scroll; at 12 cards they fill the height
> - SET! slot 128×128 in every layout, the button 104px (108px on computer). Ring states put a 128px ring around a 100px disabled `gray-800` button
> - Portrait keeps the status slot at 64px in every state, so the board never resizes on a state change

(v2)

> - Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
> - A panel with no border (big screen room tile and player pills, How to play panels, the QR tile) gets a 1px `gray-200` inset edge in light, as a `box-shadow`, so nothing resizes. Panels that already have a border keep it, recoloured
> - Light muted text (`gray-500`) sits only on the page or on white in light, never on `gray-100`. Dark muted: Shared: Rules added in v7
> - The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the "Room CODE" footer row
> - Page boards carry the byline footer under a viewport-tall `main`: landing and join page at 375×727 (667 + 60) and 1280×860 (800 + 60)

(v6)

> - Dark muted text and dark placeholders are `muted` `#7C8390`, never `gray-500`. Dark muted sits only on `gray-950`, `gray-900` (the placeholders in their fields) or the No Set band, never on `gray-800` (3.85:1)
> - The two form fields' border at rest is `gray-500` in both themes. Their error border is unchanged (`red-500` dark, `red-600` light)

(v7)

> - A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground. Muted on a plain entry, as the big screen's locked row; secondary on the player's own entry, since muted never sits on `gray-800` (dark) or `gray-100` (light). Only the player's dot keeps the 45% fade

(v9)

> - On a pill or a roster row the name is the only part that gives: it truncates with an ellipsis (`min-width: 0`, one line) while the dot, the bot mark, the ✓ and the remove control are `flex: none` and always show in full

(v10, first bullet of the second rule)

> - What stays yellow: the scoreboard rows and chips of the claiming player on both screens (solid `yellow-400`, `gray-950` text, the bot mark `gray-950` on it) and the claimer's own "Your SET!" bar and its ring. So the one sign of whose entry is claiming stays the same everywhere, and yellow now means a claim in progress on those two only

(v12)

### Shared: Rules added in v13 (in full)

> Hide scores (ticket 109; SPEC, Hide scores). Everything below applies in a Hide scores room while the game is waiting or playing; once the room has ended every screen is as in any room.
>
> - Every points number is replaced by the hidden-score mark (Components > Hidden score), in the same slot and the number's size, so no row, chip, header or panel changes height or position when the room ends: the big screen's rail rows (waiting and playing), the player screen's chips and rows, and the Waiting header. The name, which truncates, absorbs the few pixels of width a one-digit score had
> - The mark takes the text color of the row or screen it sits on and is held to the 4.5:1 text bar on every fill, though it is a graphic (it stands in for text). The rows keep every fill they have: the player's own entry's surface tint, the claiming row's solid `yellow-400` with `gray-950` text, a locked entry's muted text (secondary on the own entry) with the dot at 45% and the red Locked tag unchanged
> - Scoreboards run in join order. Nothing else about a row changes: dot, name, bot mark, Locked tag and the claiming yellow stay where Shared: Rules added in v8, v9 and v12 put them
> - The "Scores hidden" note (Components > Scores hidden note) takes no height on any screen: on the heading line (big screen), in the board's free band above the cards (portrait), under the rows (landscape), on the scoreboard panel's top border (computer). Never a new row inside a scoreboard, so it never moves SET!, the pill slot or the board
> - The waiting line "Scores are hidden until the game ends" (Components > Hide scores line) sits in the big screen's hero text column and under "You're in" on the player screen's Waiting, so the header, the invite and the "I'm ready" slot stay fixed
> - The Correct panel and the found-set banner lose their "+1" and nothing replaces it: box, cards, dot and text keep their size and place, the text left-aligned, as the Wrong panel already leaves the "−1"'s space for a player with nothing to lose. So the Correct, Wrong and Time's up panels and the locked-out panel agree. The portrait found-set banner covers the scoreboard, and so its note, for its 3 seconds as before
> - The big screen's waiting hero at 1280×800 and shorter windows, in a room with an option line (Hide scores today): the hero's text lines after the code (the rules line and each option line) take 16px on a 22px line, in place of 20px on 28px for the rules line alone. The hero's height, the room code (80px), the QR (176px), the pills (24px text for rooms of up to 6, 20px for 7 or 8) and Start game (80px) do not change. At 1920×1080 the lines keep their 24px sizes (not drawn). A room without an option line keeps the built hero
> - The Landing's checkbox sits between the mode toggle and Start a game in the one form, in the same order on the phone (the join form, the divider, the toggle, the checkbox, Start a game); room for a second checkbox of the same row under it (ticket 110) is kept (Screens > Landing)
> - The mark's accessible name is the fixed string "Score hidden" on every use, never the number it hides (SPEC, Hide scores, Never in the page)

### Components (excerpts)

> - `games/_scoreboard`: big screen score rows, sorted by score. v13: in a Hide scores room (while waiting or playing) the rows run in join order, each score is the hidden-score mark (40px at 1920, 30px at 1280, in place of the 48px and 36px scores) and the "Players" heading line carries the "Scores hidden" note (Components > Hidden score, Scores hidden note; Shared: Rules added in v13)
> - `players/controller/_board_strip`: the play card grid with the deck line, sized by the card size rule in portrait and landscape
> - `players/controller/_scoreboard` (v2): the play scoreboard, every player in score order (v13: in join order in a Hide scores room, each score the hidden-score mark, 16px in the portrait chips and the landscape rows, 18px in the computer rows, in the entry's text color on every fill below; the "Scores hidden" note: Components > Scores hidden note). Portrait: chips, 4 per row, at most 2 rows, the Locked tag a red badge on the chip's top-right corner. Landscape and computer: one row per player, the Locked tag inline before the score. Own entry `gray-800` with a `gray-500` border; claiming entry solid `yellow-400` with `gray-950` text; locked entry (v9): the dot at 45% opacity, the name and score at full opacity in muted text on a plain entry (dark `muted` on `gray-900`, 4.65:1; light `gray-500` on white, 4.84:1) and in secondary text on the player's own entry (dark `gray-400` on `gray-800`, 5.77:1; light `gray-600` on `gray-100`, 6.88:1), in the chips and both row layouts; the red Locked tag unchanged. Never the whole entry faded (Shared: Rules added in v9)
> - `players/controller/_roster` (v2): the Waiting roster, two columns, each a dot, the name, "you" for the player and a `green-400` ✓ once ready. v8: a bot's row carries the bot mark after the name, and its ✓ from the start. v10: on the host's own screen a bot's row ends with the remove control after the ✓ (Components > Remove control); the name truncates further, no row height changes
> - `players/controller/_invite` (v2): the room code in display type, "or open onset.joaotorr.es and enter the code" (`join_host`), the link button (Copy link, Copied ✓, Couldn't copy, Share link), a Show QR button and the "Show on a big screen →" text link
> - Settings button (v6): [...] Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height

> - Landing mode toggle (v2): two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-700`, selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`

> - Hide scores checkbox (v13, ticket 109): "Hide scores until the end", a native checkbox in the Start a game form between the mode toggle and Start a game, unchecked by default, submitting `hide_scores` (SPEC §8 Landing). A 44px row, the whole row the target; 24px box, radius 6, 2px edge; 12px from the box to the 16px label (weight 500, primary text: 16.98:1 dark, 17.74:1 light); 4px inset on both sides, so the box lines up under the toggle's rounded edge. 14px gaps around it on desktop, 10px on the phone, as the form's. Looks, in both themes:
>   - Unchecked: edge `gray-500` on the input fill (dark `gray-950`, light white). Dark 3.67:1 on the `gray-900` card and 4.16:1 on its own fill (on the phone page: 4.16:1 on `gray-950`, 3.67:1 on its `gray-900` fill); light 4.84:1 on white and on the card (4.63:1 on the `gray-50` phone page). The field border at rest of Shared: Rules added in v7
>   - Checked: `blue-600` fill and edge with a white check (16px, 3.5px stroke): the edge 3.43:1 on the dark card (3.90:1 on the dark phone page), 5.17:1 on white (4.95:1 on the light phone page); the white check on the fill 5.17:1. `blue-600`, the one accent of the form; First to 5 keeps `violet-600` for the mode only
>   - Keyboard focus: the focus outline, 2px `blue-500` at 2px offset, around the box (4.83:1 on `gray-900`, 5.48:1 on `gray-950`, 3.68:1 on white, 3.52:1 on `gray-50`); checked takes the same ring
>   - Room for a second row of the same kind under it (ticket 110) is kept: Screens > Landing. Boards `hide-landing-d-dark` (the three looks in both themes in a callout beside the frame) and `hide-landing-p-light`

> - Hide scores line (v13, ticket 109): "Scores are hidden until the game ends" with the same eye-off mark beside it (SPEC §8 Big screen, Waiting; Player screen, Waiting)
>   - Big screen waiting hero: 16px on a 22px line, semibold, primary text, an 18px mark, the last line of the text column beside the QR, under the rules line. At 1280×800 the text column is 220px against the QR column's 240px, so one line costs no height: the hero keeps its 514px of the 552px play area, 38px for the pills. The cost is the rules line stepping from 20px to 16px in a room with an option line (Shared: Rules added in v13). Room code and QR do not change
>   - Player screen Waiting, portrait: 13px on an 18px line, weight 500, body text (`gray-300` dark, `gray-700` light), a 14px mark, 4px under "You're in" as a subtitle of the title, not a flex child of its own, so the header, the invite and the "I'm ready" slot stay fixed. Landscape and computer: the same subtitle at 12px on 16px and 16px on 22px (derived; fit in Screens > Player screen, Waiting)
>   - Boards `hide-big-waiting-light`, `hide-waiting-p8-dark`

> - Scores hidden note (v13, ticket 109): the same eye-off mark (12 to 18px) and the words "Scores hidden" (SPEC's wording), sentence case, secondary text (dark `gray-400`: 7.93:1 on `gray-950`, 6.99:1 on `gray-900`; light `gray-600`: 7.23:1 on `gray-50`, 7.56:1 on white). The mark beside the words is the placeholder's legend: it is the symbol on the rows, so a placeholder never looks broken. It takes no height anywhere, so it never moves SET!, the pill slot or the board:
>   - Big screen rail: on the "Players" heading's own 28px line, right-aligned over the score column, 18px at 1920 and 16px at 1280; at 1280×800 "PLAYERS" (about 100px) and the 16px note (about 130px) share 384px
>   - Player screen portrait: 11px on a 14px line, centred, out of flow, 4px below the top of the board's box. With 8 players and 18 cards the 54×76 cards sit 23.5px below the scoreboard, so the note fits above them and no card moves. With fewer players or cards it goes below the scoreboard's last chip row, out of flow, whatever the number of rows (derived, no board)
>   - Landscape: 11px, directly under the 8 rows in the scores column, before the deck line (30px spare in that column)
>   - Computer: 12px on a 20px line, straddling the scoreboard panel's top border from 14px in, like a fieldset legend, its background the page above the border and the panel below it; the panel keeps its size, so the status panel, SET! and the pill do not move
>   - Not on the Waiting screens: the player screen's Waiting has no scoreboard and carries the waiting line (Components > Hide scores line). The big screen's waiting rail has a scoreboard and carries the note (`hide-big-waiting-light`)

> - Hidden score (v13, ticket 109): the placeholder for a points number in a Hide scores room [...] The eye-off mark, an eye with a slash, inline stroke SVG from the same 24px set as the bot mark and the settings gear, 24 viewBox, stroke 2.5, round caps and joins, `stroke="currentColor"`, one mark at every size. [...] Accessible name, not drawn: "Score hidden" (`role="img"`) [...]

> - Bot mark (v8): the Lucide-style "bot" glyph [...] inline stroke SVG, 24 viewBox, stroke 2 (2.4 at 11px), round caps and joins, `stroke="currentColor"`. [...] (the marks' stroke set, for the marker's family)

### Screens (excerpts)

> - Landing, Desktop: brand on the left (wordmark 136px, tagline 24px `gray-300`, three fanned cards with the caption in `gray-400`), actions on the right in a 448px `gray-900` card with a `gray-800` border: the mode toggle, Start a game (`blue-600`, 60px, display type), its sub-line in `gray-400`, a divider, then "Have a room code?", the code field and a `gray-800` Join button
> - Landing, Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom
> - Landing, Room not found: "Room not found" in `red-400` under the code field, the field empty with a `red-500` border
> - Landing, Hide scores checkbox (v13, ticket 109): between the mode toggle and Start a game on both layouts (Components > Hide scores checkbox); phone order: the join form, the divider, the toggle, the checkbox, Start a game. Boards `hide-landing-d-dark` (1280×860, dark, unchecked, with a callout beside the frame of its three looks in both themes) and `hide-landing-p-light` (375×727, light, checked); both keep the byline footer and fit without scroll. Ticket 110's second checkbox, a 44px row directly under the first (not drawn): the phone's content is 660px of its 667px, 7px to spare; with "Room not found" showing it is 686px, 19px over (Open questions); the desktop card grows 102px with both rows, far inside 800px
> - Big screen, Waiting pills, the long-name layout (v10, ticket 73): the small pill is 34px tall, 20px semibold text on a 28px line, 4 rows are 154px; what each window takes with 7 or 8 players:
>
>   | Window | Play area | Hero, gaps, Start game | Room for pills | Pills | Pill block |
>   |---|---|---|---|---|---|
>   | 1280×720 | 472px | 224 + 8 + 8 + 64 | 168px | small, cap half | 154px (4 rows) |
>   | 1366×768 | 520px | 240 + 20 + 20 + 80 | 160px | small, cap half | 154px |
>   | 1280×800 | 552px | 240 + 20 + 20 + 80 | 192px | small, cap half | 154px |
>   | 1440×900 | 652px | 300 + 24 + 24 + 80 | 224px | 24px text, 44px tall, 12px gaps, cap half | 212px |
>   | 1280×1024 | 776px | 336 + 32 + 32 + 80 | 296px | as built (24px text, 56px tall, 16px gaps), cap half | 272px |
>   | 1920×1080 | 832px | 384 + 48 + 48 + 96 | 256px | as built (30px text, 68px tall, 16px gaps), cap a third | 236px (3 rows) |
>
> - Big screen, Hide scores (v13): `hide-big-waiting-light` (1280×800, light, waiting, 8 players with long names and 3 bots, add-bot control disabled, from `bot-big-long800-light`): the hero carries "Scores are hidden until the game ends" and the rail's Players scoreboard runs in join order [...]; and `hide-big-correct-dark` (1920×1080, dark, Classic cards, 12 cards, 5 players, the Correct panel without "+1", one row Locked) [...]. Self-contained boards, imported by none
> - Big screen, Fit, 8 players, Hide scores (v13): the hero's text lines after the code take 16px on a 22px line in a room with an option line, the hero keeping its 514px of the 552px play area at 1280×800, so the pills' 154px block has 38px to spare. The rail's note adds no height [...]
> - Big screen, Claiming (v12): `claim-big-dark` (1920×1080, dark, Classic cards: a purple caller, 12 cards, 5 players, 2 picks ringed, countdown at 11). Self-contained
> - Player screen, Waiting, Hide scores (v13, ticket 109): the header's score is the hidden-score mark and "Scores are hidden until the game ends" is a subtitle under "You're in" (Components > Hidden score, Hide scores line). Board `hide-waiting-p8-dark` (375×667, dark, host, 8 players with 3 bots, voted, add-bot control disabled, remove controls): no page scroll. Landscape and computer, derived from `bot-waiting-l7-dark` and `bot-waiting-c7-light` (7 players, host): landscape's left column has 345px (375 − 6 − 24); the header 32, "You're in" 24, the roster 116, the add-bot row 40, I'm ready 50 and four 10px gaps make 302, so 43px are free and the 12px/16px subtitle, 4px under the title, costs 20px: 23px left, one line (about 252px of the column's 327px). Computer: the roster panel's inner height is 416px; "You're in" 36, the roster 168, the add-bot row 48, I'm ready 56 and three 18px gaps make 362, so 54px are free and a 16px/22px subtitle, 6px under the title, costs 28px: 26px left, 322px wide in a 454px panel. Neither Waiting screen scrolls
> - Player screen, during play: "Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill. Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column. Computer: the board on the left; a 248px side column with the scoreboard stacked above the status panel, SET! and its pill. Deck: "N cards left in the deck" with the board"
> - Player screen, Hide scores (v13, ticket 109): boards `hide-play-p8-light` (375×667, light, idle, 8 players, 18 cards, one own chip, one with the Locked tag), `hide-play-l-dark-found` (667×375, dark, the found-set banner "Alex found a Set" without "+1", the scores column with the note under the rows, one own row, one Locked row) and `hide-play-c-light` (1024×640, light, idle, 8 players, 18 cards, one own row, one Locked row, the note on the panel's top border). Each layout keeps its no-scroll rule with 8 players and 18 cards

### Open questions of the design system that name this ticket

> - Headroom for ticket 110's second lines (not drawn, arithmetic on the 109 boards): landing phone, a second 44px checkbox row directly under the first leaves 7px of 667px, and with "Room not found" showing the content is 19px over, so the fanned cards and caption at the foot would have to drop in that state and the page grow 19px with the footer after it; landing desktop, the card grows 102px with both rows. Big screen hero at 1280×800, two option lines at 16px on 22px with 8px between them make the text column 250px (272px if the rules line wraps), the hero 524px (546px) of 552px: 28px (6px) to spare. Player Waiting portrait, host with 8 players: one line leaves 16px; a second makes the body 557px of 553px, so the body gap steps from 14px to 12px (549px, 4px to spare). Landscape: 3px to spare with two lines. Computer: 2px to spare with two lines. A third line on any Waiting screen would not fit. For ticket 110's brief

Read this arithmetic as the 109 designer's, not as truth: your boards are the check. Where a board shows it does not hold, say so and what you would change.

### Changed since the boards

The design system and the handed-off version are both v13: no changelog entry follows the handoff. The starting boards differ in age, though:

- The `hide-*` boards (v13) show every v13 entry. They are the starting boards for boards 1, 2, 4, 5, 7 and 8.
- `claim-big-dark` (v12) shows the v12 entries: the pick ring and the caller's color. Its claim is removed for board 3, leaving the idle state.
- `PlayPortraitTh` (v6) is older. This changelog entry changed what it draws, and it does not show it yet; apply it to board 6:

> - v9, 2026-11-24: ticket 76, a small visual fix, not from a design pass: a locked entry on the player screen's play scoreboard keeps its name and score at full opacity in muted text, secondary on the player's own entry, so both read at 4.5:1 or more in both themes; only the dot stays faded (Components > players/controller/_scoreboard, Shared: Rules added in v9).

Two more entries change what an older board draws, and board 6 follows them too:

> - v11, 2026-12-02: ticket 108, parts removed, nothing added: the game ends as the deck empties, so the Deck is empty pills (the big screen's row in the meaning fills, the player screen's deck line), the End game vote in `players/controller/_secondary_action` and the orange meaning row with `orange-700` in the meaning fills are gone (Shared: Rules, Components, Screens > Player screen).
> - v11, 2026-12-02: ticket 111, the records corrected to the build, nothing new designed: the locked-out `_status_panel` variant reads "Wrong! −1" or "Time's up! −1" with the "−1" only when a point was lost (Components > players/controller/_status_panel).

(In practice: a starting board that draws a "Deck is empty" pill or an End game control draws something the game no longer has; leave it out. No board draws a claim running, so the v12 claiming entries change nothing here.)

The 109 return says: "The older boards still draw locked entries at 45% opacity, the older code field border and, on the older player boards, the viewer "Ada" with the Color-blind cards; the next brief that touches them redraws them." The boards of this brief are new, so draw them right: Classic cards, locked entries in muted text with the dot at 45%, the code field's `gray-500` border.

## Boundaries

- Change no existing board. The eight boards are new, in a new row under a new title note, "15 · Deck levels (ticket 110)". Add them, and the note, to `project/canvas.json`; read the file again right before publishing it, and publish it only because boards and a note are added.
- The built screens are the code's. Where this brief or a starting board and the built screen differ in a part ticket 110 does not touch, the built screen wins. Tickets that changed the screens since their boards were drawn, in parts this brief does not touch: 67, 71, 72, 73 (the big screen's rail and hero fit), 76 and 91 (the locked entry), 104 and 105 (the claiming band, panel and pick rings), 106 (the lockout's length), 107 (the big screen's card grid), 108 (the deck ends the game). Ticket 109 (Hide scores) is not built yet: its boards are its design, and this brief builds on them. The boards for the screens 110 touches (the landing, the big screen's waiting and playing states, the player screen's Waiting and play) are not redrawn: each new board is a new state of the screen beside them.
- The handoff doc marks the `hide-*`, `claim-*` and `bot-*` boards `exploring`. They stay as they are; read them, change nothing on them.
- Draw no number of cards left anywhere in a Deck levels room, on any board of this brief, not in a callout either, and no "N cards left in the deck" line on a board of a room with the option on. A number of cards left appears only in the return's arithmetic about the cut-offs, never on a screen.
- Draw no behaviour the spec does not state. A decision a user would notice working differently (a fourth level, a count shown after all, a level that shows in the waiting room, a transition when the level changes, a different order of the two waiting lines for a reason of meaning) goes under Decisions the spec does not cover and Open questions, never into a board silently.
- Draw no settings menu change: Deck levels is not a setting. Draw no change to Hide scores, the mark, the note or the Correct panel: ticket 109's boards own them, this brief only places the deck line and the second lines beside them.
- Draw no new meaning color or palette value if the existing ones will do. If the marker needs a new token, say so under New tokens.

## The return

When the boards are drawn, finish with the return, in this exact format. Write `None` under a heading with nothing in it. Begin it with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

```
Design return for tickets 110.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Say, in the return: the marker's form, its three states, its size and the colors of the lit and unlit steps at each place, with the contrast ratios of the words and of the steps, in both themes; the deck line's size, weight and color at the big screen and at each player layout, and what the line measures against "N cards left in the deck" in the same slot (the widest level, "Deck: beginning", must fit where the count did, in every layout, at 1280px wide on the big screen); the checkbox's label and why; where the second landing row sits and what it did to each landing board's height; the waiting line's wording place and size on the big screen's hero and on the player screen's Waiting, which line comes first, and what two lines cost the hero's fit at 1280×800 and the Waiting screen's no-scroll rule; the answers to the questions under Not drawn (the landing phone with "Room not found", the landscape and computer Waiting, the big screen's hero at 1280×720 and at 1920×1080, and whether the two option lines wrap at any of these); and how the landscape scores column and the computer's centred line, "Room CODE" footer and note fit with both options on.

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
