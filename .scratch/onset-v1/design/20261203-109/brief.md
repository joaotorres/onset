Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v12, 2026-12-03.

# Design brief: ticket 109

## Context

Onset is a real-time multiplayer web version of the card game Set. Each player plays on their own player screen, a phone or a computer, and an optional big screen (a TV or laptop) shows the room to the whole table. Every page comes in two themes, Dark and Light, picked per browser in the settings menu, and the cards come in two palettes, Classic (red, green, purple) and Color-blind (blue, orange, magenta, with a color mark), picked per browser too. A light screen changes colors only: every element, size and position is the dark screen's (Shared: Rules added in v6).

Glossary terms these screens show:

- **Hide scores**: "A game option, chosen with the game's mode when a room is created, that keeps every points number off every screen until the game ends. Players still see each other and their colors, scoreboards run in join order meanwhile, and the final standings are the reveal."
- **Player screen** and **Big screen**: "One player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote." and "An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player."
- **Lockout**: "The time after a wrong or timed-out claim during which that player cannot claim again: 3 seconds for a player who lost a point by it, 15 for one at 0, who had none to lose."
- **Bot**: "A player Onset plays itself, added (and removed) by the host while the room is waiting, at Easy, Medium or Hard. It only claims Sets, after a delay its level sets, and never votes."

Ticket 109 adds one game option, **Hide scores**. The host ticks a checkbox on the landing when creating the room, and from then on no points number shows on any screen until the game ends. Players still see who is in the room, in what color, who is claiming and who is locked out. Only the points are hidden, so each hidden number needs a placeholder in the same slot, and the screens need to tell the players why the numbers are missing. When the game ends, the real scores appear all at once, in the final standings, as in every room today.

A second, separate option, **Deck levels** (ticket 110), arrives in the next design round on the same landing form, the same two waiting screens and the same deck lines. Do not draw it, and do not change any "N cards left in the deck" line. But leave room for it: after the Hide scores checkbox on the landing, a second checkbox of the same form will follow right under it; and in each waiting hero or Waiting screen a second line of the same kind as the Hide scores line will follow. Each of these two slots must be able to take a second row without breaking the fit or the no-scroll rules.

## What to design

Eight boards, no more. Each is self-contained (imports no themed component, as the "11 · Bots", "12 · Bots" and "13 · Claiming" boards are, so no existing board changes) and is added in a new row under a new title note, "14 · Hide scores (ticket 109)", below the "13 · Claiming" row (that row's `claim-colors-sheet` is 5344px tall and ends at y 53058; put the title note at x 0, y 53538, in the same `title1` kind, and the boards at y 53818, 80px apart left to right, as the other rows are laid out). Read each starting board first and start from it, then draw the changes. Starting boards are the closest built look; where one and the design system differ, the design system wins (Changed since the boards, below).

The new thing on every board is the same few parts, so draw them once, well, and reuse them:

1. **The checkbox** on the landing: "Hide scores until the end", unchecked by default, plain on and off, in the Start a game form under the Standard and First to 5 toggle. A 44px touch row on a phone. Checked, unchecked and keyboard-focus looks. Light and dark.
2. **The placeholder** for a hidden points number, in the same slot and size as the number, so rows and panels never shift when the game ends. SPEC leaves its form to you. It must read as "hidden", not as zero, an error or a loading state; it is one mark that reads the same at every place's size (the big screen's rail score, the player screen's chip, row and header score); and it holds its contrast on every fill a score sits on (a plain row, the player's own row, the solid yellow claiming row, a locked row), in both themes. Read aloud it says "Score hidden" (the accessible name is not drawn, but write it in the return).
3. **The "Scores hidden" note** on each scoreboard while the game runs: short, quiet, never competing with the names, and it must not move SET!, the pill slot or the board.
4. **The line "Scores are hidden until the game ends"** on the big screen's waiting hero and on the player screen's Waiting screen.
5. **No "+1" or "−1"** while the game runs: the big screen's Correct panel and the player screen's found-set banner lose their "+1" (so their layout needs a decision: what takes the space the "+1" had); the Wrong and Time's up panels, and the player's locked-out panel, simply read as they do for a player with nothing to lose, which is built and drawn already (no board for them).

The boards, each with the screen's widths from the design system's screen anatomy, themes alternating so both show every change:

1. `hide-landing-d-dark`: Landing, desktop, 1280×860, dark, the page board with the byline footer. Start from `LandingTh` (theme Dark). The checkbox unchecked under the toggle, above Start a game. Beside the frame (a callout outside the 1280×860 frame, as `bot-big-one-light` does) the checkbox's three looks in both themes: unchecked, checked, keyboard focus.
2. `hide-landing-p-light`: Landing, phone, 375×727, light, the page board with the byline footer. Start from `l-landing-p`. The checkbox checked, in the phone's order (the join form first, then the toggle, the checkbox and Start a game).
3. `hide-big-waiting-light`: Big screen, waiting, 1280×800, light. Start from `bot-big-long800-light` (8 players with long names and 3 bots, the hero as built after ticket 72; it wins over `bot-big-waiting8-light` where they differ). The hero carries "Scores are hidden until the game ends" within the Fit rules below (the hardest window, with 8 players), and the rail's Players scoreboard shows every player with the placeholder and the "Scores hidden" note, in join order.
4. `hide-big-correct-dark`: Big screen, playing, 1920×1080, dark, Classic cards. Start from `l-big-correct` (light) with the dark values of Shared: Themes (v6). The Correct panel with no "+1", the rail in join order with the placeholder on every row, the "Scores hidden" note, one player's row Locked, 12 cards, 5 players. A callout beside the frame, outside the 1920×1080 frame: the placeholder at each place's size (the big screen rail's, the player screen's chip, row and header, below) on each row fill (plain, the player's own, solid yellow claiming, locked), in both themes, with the contrast ratios.
5. `hide-waiting-p8-dark`: Player screen, Waiting, portrait 375×667, dark. Start from `bot-waiting-p8-dark` (the host's own screen, 8 players with 3 bots, add-bot control disabled, remove controls: the tightest Waiting screen there is). The header's score is the placeholder and the screen says "Scores are hidden until the game ends"; the screen keeps its no-scroll rule at 8 players.
6. `hide-play-p8-light`: Player screen, play, portrait 375×667, light, idle, 8 players, 18 cards. Start from `PlayPortraitTh`. The scoreboard chips (4 per row, at most 2 rows) in join order with the placeholder and the "Scores hidden" note, one chip the player's own, one with the Locked tag.
7. `hide-play-l-dark-found`: Player screen, play, landscape 667×375, dark, with the found-set banner showing. Start from `play-l-found`. The banner with no "+1" ("Alex found a Set"), the scores column's rows with the placeholder and the note. The portrait banner covers the scoreboard (and so its note) for its 3 seconds and is the same banner narrower: derived, not drawn.
8. `hide-play-c-light`: Player screen, play, computer 1024×640, light, idle, 8 players, 18 cards. Start from `PlayComputerTh`. The scoreboard rows stacked above the status panel, SET! and the pill, with the placeholder, the note, one own row and one Locked row.

Not drawn, derived from these: landscape and computer Waiting, the portrait found-set banner, the locked-out and Wrong panels, the big screen's Wrong and Time's up panels, the game over screens (they show the real scores: unchanged), the big screen's ended state (unchanged) and every theme and card-palette combination not named. In the return, say under Open questions whether the Waiting line fits the landscape and computer Waiting screens (arithmetic on `bot-waiting-l7-dark` and `bot-waiting-c7-light`, 7 players, host) and whether the rail's note fits the big screen at 1280×800 and 1280×720 with 8 players (`bot-big-waiting8-light`'s 52px rows, ticket 71's rows), without scroll and without running under the settings button.

## Spec facts, per screen

Quoted from SPEC.md, each with its heading.

### Hide scores (the whole section, `## Hide scores`)

> A game option, chosen when the room is created, that keeps every points number off every screen until the game ends. Players still see who is in the room and in what color, who is claiming and who is locked out; only the points are hidden.
>
> - **The choice**: the landing's checkbox (§8, Landing), beside the Standard and First to 5 toggle, which is the room's other game option. It is stored on the room as `Game#hide_scores` (§4), fixed for its life: nothing changes it afterwards, and it is not in the settings menu, which holds the choices about how Onset looks on a browser. It is independent of the mode: a First to 5 room hides scores too, and still ends when a player reaches `QUICK_WIN_SCORE`. Play again keeps it. A room made before the option has it off.
> - **When points show**: `Game#scores_visible?` (§4): the option is off, or the room has `ended`. While the room is waiting or playing in a Hide scores room, no points number shows; the broadcast that ends the room shows them all at once, in the final standings as in every room: the big screen's podium and rail and the player screen's header, winner line and standings (§8).
> - **What hides**: every points number. The big screen's scoreboard scores, the player screen's scoreboard scores and its header's score on Waiting, the "+1" of the found-set banner and of the big screen's Correct panel, and the "−1" of the big screen's Wrong or Time's up panel and of the player's locked-out panel, which then read "Wrong!" or "Time's up!" alone, as for a player with nothing to lose (§8). A "+1" or "−1" would let the room count the scores back.
> - **What stays**: every player listed with their dot and color, the claiming row's yellow, the **Locked** tag, "Alex found a Set", "Alex is calling SET!", "N cards left in the deck" (or the deck level in a Deck levels room, Deck levels), the ready marks. The lockout's length stays 3 or 15 seconds by the same rule (§2 Round flow), so a watcher can tell a player had a point to lose from how long their Locked tag lasts: accepted, since the lockout is a rule of the game, not a score, and the rule stays the same in every room.
> - **The placeholder**: each hidden number is replaced by a placeholder mark in the same slot and size, so rows and panels do not shift when the room ends. Its form comes from the design pass. Read aloud it says "Score hidden".
> - **The order**: scoreboards run in join order while scores are hidden, since score order would show who leads (§8 Big screen, Scoreboard; §8 Player screen, Scoreboard), and in score order once the room has ended, as in every room.
> - **Never in the page**: the server renders no points number, no score-based order and no `Claim#penalized` sign into a screen while they are hidden, not hidden by CSS and not in an attribute, an accessible name or a hidden element, so viewing the source or a screen reader shows nothing the screen does not. Every view that shows points asks `scores_visible?`. The versions (§7) are unchanged, since a `data-version` is a timestamp and a score changes the same rows as before.
> - **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "Scores are hidden until the game ends", and each scoreboard (the big screen's rail, the player screen's scoreboard) carries a short "Scores hidden" note while the game runs, so a placeholder never looks broken. Where they sit and how they fit comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.
> - **Telemetry**: no event of its own. `hide_scores` rides the room events that carry `mode` (§17, Custom events).

(The "Deck levels" mentions are ticket 110's, drawn next round. The scoreboard's "Scores hidden" note is shown "while the game runs": the screen is a waiting room or in play. Once the room ends, the standings show the real numbers and no note.)

### Landing (`## 8. Landing (`/`)`)

> One page for phones and desktops, split at `lg:` (1024px and up): the actions card is 448px wide, and the brand column needs that much room for the wordmark and the fanned cards. Below `lg:` the phone layout stacks, tablets included. [...] Actions on the right:
>
> - A two-option toggle, **Standard** (selected by default) and **First to 5**, above one **Start a game** button with the sub-line "Play from this screen, then invite the others". Both sit in one form, with no JS: the toggle submits `mode` (`quick` for First to 5). Start a game creates the room in that mode, gives this browser the `host_game` cookie and opens the creator's join page (Join page below). Every room is the same: nothing about a big screen is stored on it.
> - **Hide scores until the end**: one checkbox under the toggle, unchecked by default, inside the same form (no JS): it submits `hide_scores` (`1` when checked). A room created with it hides every points number until the game ends (Hide scores). It works with both modes. A plain checkbox rather than a second toggle, since it is an on and off the words already explain; its look comes from the design pass.
> - **Have a room code?** field plus **Join**. `GET /join?code=` upcases the code and redirects to the room's join page, or back to the landing with "Room not found" under the field, which comes back empty with a red border.
>
> On phones the join form comes first, since joining is what phones come here for.

Also in force: the design system's Landing screen: "Desktop: brand on the left [...] actions on the right in a 448px `gray-900` card with a `gray-800` border: the mode toggle, Start a game (`blue-600`, 60px, display type), its sub-line in `gray-400`, a divider, then "Have a room code?", the code field and a `gray-800` Join button" and "Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom". The page board with the byline footer must keep fitting: "It fits inside the first screen: the page is a viewport-tall column in which `main` grows and the footer comes last, so when the content fits the screen the footer sits at the bottom edge and the page does not scroll, and when the content is taller the footer follows it. The footer never overlaps content." (SPEC §8 Byline footer, Where.) The checkbox, and the second one that follows it next round, must not push the page past 727px on the phone board or 860px on the desktop board.

### Big screen (`## 8. Big screen (`/games/:code`)`)

> Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide. Two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload. The join hero holds the only QR on the screen: once play starts, late joining is blocked, so nothing needs one.
>
> - **Scoreboard**: rows sorted by score, dot, name, big score. In a Hide scores room the rows run in join order and each score is the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag. With 8 players every row shows in full and the rail ends above the settings button (Settings menu below), waiting, playing and ended alike, on laptops down to 1280×720 and 1366×768 as at 1280×800 and 1920×1080: on a screen under 1000px tall the rows and the rail's spacing shrink, the rows as the design system's 1280×800 board draws them, and under 800px tall they shrink again (shorter rows, smaller names and scores, a tighter room tile), the code choosing the sizes. History: until ticket 67 the rail kept its 1080 sizes at every height, so at 1280×800 its last rows ran under the settings button and, in play and once ended, the eighth player's row was cut off the screen; until ticket 71 the 1280×800 sizes held under 800px tall, so at 1366×768 and 1280×720 the last rows still ran under the button or off the screen.
> - **Waiting**: a join hero with a 288px QR (smaller on shorter windows: Fit, below) and, under it, a **Join from this computer →** link that opens the join page in a new tab, for someone playing on the same computer as the big screen. A browser holds one player (one `player_token` cookie), so a second player on that computer needs a private window or another browser. Beside the QR, "Scan to join, or open HOST and enter" and the room code at up to 10rem, shrinking with the viewport so it never runs past the play area into the rail. In a Hide scores room the hero also says "Scores are hidden until the game ends" (Hide scores), where the design pass puts it within the Fit rules below. In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels), placed the same way. The hero's text wraps or shrinks the same way. Player pills with a ✓ once ready, bots included with their bot mark (AI opponent). `#start_button`: **Start game** with "n of m ready" beside it, or disabled with "Need at least 2 players", or with "Need a person to play" when every player is a bot. The **add-bot control** (AI opponent) sits in the waiting state, and each bot's pill carries a **remove control** (AI opponent, Removing a bot), both shown on every big screen and accepted from the host only, as Start game is.
> - **Playing**: "N cards left in the deck" top right; in a Deck levels room the deck level instead, "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker beside the words, in the same place and with no number (Deck levels). The card grid (§10). Cards dealt by the last replace get a green outline that fades over 3s. While a claim runs, the cards its player has picked wear a ring in that player's color (§11, Everyone else sees the picks, live).
> - **Announcement band**: always 9rem tall so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen." Otherwise one tinted panel:
>   - Correct (green): the three cards, "Alex found a Set", "+1". Fades after 3s.
>   - Wrong / Time's up (red): the cards for a wrong claim, the reason with the lockout's real length, 3 or 15 seconds (§2 Round flow), and "−1" when a point was lost (`Claim#penalized`).
>   - In a Hide scores room the Correct and Wrong panels carry no "+1" or "−1" while the game runs (Hide scores); every other word stays.
> - **Ended**: "Game over", then "Alex wins" or "It's a tie". Podium in 2-1-3 order; bars carry the real rank, so a tie reads #1 #1, and only a sole winner gets the ★. **Play again**, which restarts the room at once whatever the player screens have voted.
> - **Fit**: with up to 8 players, their names up to the 20 characters a name may have (§4), the play area keeps everything inside its own box, under the top padding and above the announcement band, waiting and ended alike, on every window from 1280×720 up (1280×720, 1366×768, 1280×800, 1440×900 and 1280×1024 among them, as at 1920×1080), at every height between those too. On a shorter window the join hero (the QR on its tile, the **Join from this computer →** link, the hero text and the room code), the player pills and `#start_button`, and once ended "Game over", the headline, the podium and **Play again**, shrink with the window's height, the code choosing the sizes; at 1280×800 the hero takes the design system's 1280×800 board sizes where they fit (an 80px room code, 24px and 20px hero text, 24px pills with 16px dots for rooms of up to 6, an 80px Start game). The QR is never under 160px, so a phone still scans it, and the link stays on one line under its tile, no wider than it, whatever the device's sans font: the link's font size is at most its tile's width divided by 13.8, room for a font 15% wider than macOS's (the link measures about 12 times its font size there, 12.7 times in Linux's fallback sans), so the fit goes by the tile's width and never by measuring the text, as the pills' rule below does. Long names do not push the hero under that floor: 8 pills of 20-character names wrap to four rows at 1280px wide, so the pills take the long-name layout the design system draws (Screens > Big screen, Waiting pills). Each pill's width is capped, at half the row under 1080px tall and a third of it from 1080px, so 8 pills take at most four rows, three from 1080px. With 7 or 8 players the pills step down by the window's height whatever the names' length: under 820px tall every pill takes the small size (20px text, 14px dots), and from 820px to 1009px the 44px pill with 24px text. The rule goes by the number of players and the window's height, which the page knows without measuring any text, so 8 short names at 1280×800 get 20px pills too. Rooms of up to 6 keep the built pills, under the cap. Where the hero's height steps would leave the pills too little room between the named windows, the code moves the hero's and the pills' steps, keeping the sizes this bullet and the design system name at the named windows. Each pill shows its whole name where that layout fits it; a name that still does not fit truncates with an ellipsis, as the rail's rows do, while the dot, the ✓, the bot mark and the remove control always show in full. The fit comes first: on a window 1080px tall or more but narrower than about 1770px, a third of the row truncates a bot's name too. The winner's name is never cut: a long one wraps the headline to a second line, and the play area still fits. At 1920×1080 every size is as built for names of up to 10 characters. History: until ticket 72 the play area kept its 1080 sizes at every height, so with 8 players the waiting hero's top ran off the window at 1280×800 and shorter, as did the ended screen's "Game over" under about 950px tall; until ticket 73 the fit held for names of up to 10 characters only and at the named windows only, so 8 long names pushed the waiting hero off the window at 1280×800 and shorter, and every pill kept the 24px size at 1280×800; until ticket 103 the link's sizes were set by how wide it measured in macOS's font, so with a wider sans (Linux, Windows) it ran past its 288px tile at 1280×1024.

### Player screen (`## 8. Player screen (`/games/:code/controller`)`)

> Full height, no page scroll. A strip of the player's color across the top, "Room CODE" footer. The player screen stands alone (§1): in every playing state it shows the board, the scoreboard and the deck line (the count, or the level in a Deck levels room), so a room needs no big screen. Waiting and game over keep a header with dot, name and score, since their bodies already list every player. In a Hide scores room the header's score is the placeholder on Waiting (Hide scores). Three layouts, chosen by the viewport alone, whatever the input:
>
> - **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.
> - **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.
> - **Computer** (1024px wide and up, Tailwind `lg:`): a board-sized card grid on the left and a side column with the scoreboard stacked above the state's panel, SET! and its pill, so the board keeps the width.
>
> Shared by all three during play:
>
> - **Scoreboard**: every player in score order, ties in join order, each a dot, the name (truncated) and the score. In a Hide scores room the order is join order and each score the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's entry turns solid yellow and a locked-out player's is greyed with a red **Locked** tag, as on the big screen. The player's own entry has a surface tint, as in the game over standings. Portrait fits 8 players in at most two rows.
> - **Deck**: "N cards left in the deck" under the board, centred on it; in a Deck levels room "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker, in the same place and every layout, with no number (Deck levels). In the computer layout the "Room CODE" footer sits directly under that line, centred on the board as well, so the two lines share one centre and nothing sits under the side column. Portrait and landscape keep the footer centred on the screen, and so do waiting and game over in every layout, since they show no board.
> - **Board**: cards dealt by the last replace get the green outline that fades over 3s (§10 `animate-arrive`), in every state that shows the board. [...]
> - With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit.
>
> SET! sits in the same fixed slot across idle, locked out, someone else claiming and the No Set countdown, so the thumb never has to move. [...]
>
> 1. **Waiting**: "You're in", a two-column roster with "you" and ✓ marks, then **I'm ready** (the ready vote, §5 `POST /games/:code/ready`). Once voted: "Ready ✓ · waiting for n more", n counting people only, since a bot is always ready. In a Hide scores room the screen also says "Scores are hidden until the game ends" (Hide scores). In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels). Alone in the room, a player cannot vote: "Waiting for more players to join…" takes the place of I'm ready, so the voted line never reads "waiting for 0 more". A bot in the room counts as a player here, so a person with a bot can vote and play (AI opponent). Bots sit in the roster with their bot mark and ✓.
>
>    On the host's own player screen (the player who joined from the host browser, §4 `host_player_id`) the waiting screen also carries the **add-bot control** (AI opponent), and each bot in the roster a **remove control** (AI opponent, Removing a bot). Other player screens show the bots, not the controls.
>
>    Every player's waiting screen also carries the **invite**, so anyone in the room can bring in the next player; it goes once play starts, since late joining stays blocked, remote players included: [the room code with "or open HOST and enter the code"; Copy link or Share link; Show QR; "Show on a big screen →"]
>
>    With 8 players and the invite, and on the host's screen the add-bot control and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640. The exact layout comes from the design pass.
> 6. **Locked out** (after a wrong claim or a timeout): the panel tints red and shakes once. "Wrong! −1" or "Time's up! −1" when the claim cost a point (`Claim#penalized`, §4), else "Wrong!" or "Time's up!" alone, as the big screen shows "−1" only then; in a Hide scores room never "−1" while the game runs (Hide scores). [...]
> 7. **Found-set banner**: when anyone finds a Set, a banner across the top shows the cards, "Alex found a Set" and "+1", then fades. It ignores taps. In a Hide scores room it carries no "+1" (Hide scores).
> 8. **Game over**: [...] (shows the real scores; unchanged.)

### The data (`### Game`, §4 Data Model)

> `hide_scores` | boolean | default `false`, not null; the room's Hide scores option, chosen when it is created and fixed for its life (Hide scores). Play again keeps it, as it keeps `mode`

> `scores_visible?` (`hide_scores` is false or the status is `ended`: the one test every view that shows points uses, Hide scores)

### Colors and contrast (`## Shared: 10. Cards and visual system`, Visual system)

> - **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike (the "Room CODE" footer, the big screen's empty band text, "No one yet" and a locked player's entry on its scoreboard, the "/N" of a No Set vote count, the join page's hint under the colors, the tray slot numbers), and the placeholders in form fields, as the white-on-color rules in the meaning table below are. The labels of disabled controls are exempt, as WCAG makes them, and keep the disabled looks `docs/design-system.md` gives
> - **A form field's border at rest** at least 3:1 against the field's fill and against the surface around it, because a field sits on a surface close to its fill and its border is all that shows it. Today the room code field on the landing and the name field on the join page

> | yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
> | red | wrong claim, timeout, lockout |
> | green | ready, correct, start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

> Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars, the ring on a card another player has picked while their claim runs (§11) and the call's announcement, the big screen's Claiming panel and the other players' status panel and SET! ring (§8).

The checkbox is a control: hold its box edge to 3:1 against the surface it sits on and its label to the 4.5:1 text rule, in both themes. The placeholder is a mark that stands in for text; hold it to the 4.5:1 text bar if it is a glyph, and to 3:1 only if it is clearly a graphic, and say which in the return.

## Design rules, quoted verbatim from docs/design-system.md v12

### Shared: Tokens (excerpt)

> | Token | Value | Use |
> |---|---|---|
> | `--font-display` | Bricolage Grotesque, ui-sans-serif, system-ui, sans-serif | Display text only |
> | `--animate-shake` | `shake 0.4s ease-in-out 1`, ±8px | Locked-out player screen panel |
> | `--animate-arrive` | `arrive 3s ease-out forwards`, green-400 outline to transparent from 50% | Cards dealt by the last replace |
> | `.found-set-flash` | `found-set-fade-out 3s`, opaque until 50% | Correct-claim panels and the found-set banner |
> | `muted` (v7, dark only) | `#7C8390`, on the gray hue a third of the way from `gray-500` to `gray-400`, outside the Tailwind palette | Dark muted text and dark form placeholders (Shared: Themes (v6), Text). Light muted stays `gray-500` |

> Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

> Byline logo colours (v3, `--wm-*`): light on `:root` green `#009C3B`, blue `#002776`, red `#C60B1E`, gold `#E08A00`; dark on `.byline-footer` in the dark theme: green `#22C35E`, blue `#5B8CFF`, red `#FF4F5E`, gold `#FFD21F`; under the light theme (`@variant light`) `.byline-footer` takes the light values again (SPEC §8 Byline footer, Logo colours).

> v2 adds no tokens: every new color is from the Tailwind default palette. v7 adds `muted`, the one color outside it. v8 adds none: the bot mark and the add-bot control use existing roles (secondary text, raised bordered, the disabled gray button, the focus outline, the band name colors). v10 adds none: the remove control uses secondary and primary text, the raised borderless surface and the focus outline. v12 adds the caller shades above, computed from the player's hex, and no palette value.

### Shared: Themes (v6) (excerpt)

> Two themes, Dark and Light, each color one CSS value per theme keyed on `<html>`, on the same markup. Dark is every value this file gave before v6, but for the three dark rows v7 raises to contrast (ticket 46): muted text, placeholders and the field border at rest. Ratios are WCAG contrast on the value's own ground: the light page (`gray-50` `#F9FAFB`) unless stated; dark ratios, where given, on `gray-950` `#030712` unless stated. Every value is from the Tailwind default palette but dark `muted` `#7C8390` (Shared: Tokens). The light theme sheet on the canvas (`LightSheet`) shows each pair; the dark contrast sheet (`DarkSheet`) shows the v7 dark values on each ground they sit on, beside light.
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
> | Field border with an error | `red-500` | `red-600` | 4.62:1 |
> | Input fill | `gray-950` (desktop), `gray-900` (phone) | white | ground |
> | Empty tray slot border (dashed) | `gray-700` | `gray-400` | decorative |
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
>
> Meaning colors as tinted panels. Light: the 50 tint, a 600 border or ring, text in 700 or 800. [...]
>
> | Panel | Dark | Light |
> |---|---|---|
> | Found-set banner | `green-950`, `green-500`, +1 `green-400` | `green-50`, `green-600`, +1 `green-700` |
> | Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |
> | Locked out | `red-950`, `red-600`, `red-200` text | `red-50`, `red-600`, `red-700` text |
> | Band, Correct | `green-500` 10%, `green-500` ring, `green-400` | `green-50`, `green-600` ring, `green-700` |
> | Band, Wrong / Time's up | `red-500` 10%, `red-500` ring, `red-400` | `red-50`, `red-600` ring, `red-700` |
> | Big screen Locked pill | `red-500` 15%, `red-400` | `red-100`, `red-700` |
>
> Meaning colors as text
>
> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Green (✓, all the same, Right: +1) | `green-400` | `green-700` | 4.80:1 |
> | Red (field errors, ✗, Wrong) | `red-400` (`red-300` label, `red-200` value in the Not a Set row) | `red-700` (label), `red-800` (value) | 6.19:1, 7.60:1 on `red-50` |
> | Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |
> | Locked label under SET! | `red-300` on `gray-800` | `red-700` on `gray-200` | 5.22:1 |
> | Podium ★ | `yellow-400` | `yellow-700` | 4.70:1 |
>
> Disabled, rings, outlines and the rest
>
> | Role | Dark | Light |
> |---|---|---|
> | Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
> | Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
> | Segmented control, unselected text | `gray-400` | `gray-600` |
> | Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |
> | Card wrapper edge | none | `0 0 0 1px #D1D5DB, 0 1px 3px rgba(3, 7, 18, 0.12)` |
> | Shadows | cards `rgba(0, 0, 0, 0.55)`; banner and menu `rgba(0, 0, 0, 0.6)` | cards `rgba(3, 7, 18, 0.16)`; banner 0.12; menu 0.18 |
> | `theme-color` | `#030712` | `#F9FAFB` |

### Shared: Rules added in v2, v6, v7, v9, v10 and v12 (excerpts)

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
> - Stays as built: disabled controls keep `gray-800` with `gray-500` text, and every `gray-700` border that is not a form field stays `gray-700` (the mode toggle's track, the Join, Copy link and Show QR buttons, the settings menu, the QR sheet, the empty tray slot's dashed border)

(v7)

> - A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground. Muted on a plain entry, as the big screen's locked row; secondary on the player's own entry, since muted never sits on `gray-800` (dark) or `gray-100` (light). Only the player's dot keeps the 45% fade
> - Built boards still draw the locked entry at 45% opacity; this file wins

(v9)

> - On a pill or a roster row the name is the only part that gives: it truncates with an ellipsis (`min-width: 0`, one line) while the dot, the bot mark, the ✓ and the remove control are `flex: none` and always show in full

(v10, first bullet)

> - What stays yellow: the scoreboard rows and chips of the claiming player on both screens (solid `yellow-400`, `gray-950` text, the bot mark `gray-950` on it) and the claimer's own "Your SET!" bar and its ring. So the one sign of whose entry is claiming stays the same everywhere, and yellow now means a claim in progress on those two only

(v12)

### Components (excerpt)

> - `games/_scoreboard`: big screen score rows, sorted by score
> - `games/_announcement`: the 9rem announcement band and its tinted panels. [...] Refused (v4): the No Set panel's tint [...] (Claiming and Refused are not drawn here)
> - `players/controller/_header`: header with dot, name and score, on Waiting and Game over
> - `players/controller/_board_strip`: the play card grid with the deck line, sized by the card size rule in portrait and landscape
> - `players/controller/_scoreboard` (v2): the play scoreboard, every player in score order. Portrait: chips, 4 per row, at most 2 rows, the Locked tag a red badge on the chip's top-right corner. Landscape and computer: one row per player, the Locked tag inline before the score. Own entry `gray-800` with a `gray-500` border; claiming entry solid `yellow-400` with `gray-950` text; locked entry (v9): the dot at 45% opacity, the name and score at full opacity in muted text on a plain entry (dark `muted` on `gray-900`, 4.65:1; light `gray-500` on white, 4.84:1) and in secondary text on the player's own entry (dark `gray-400` on `gray-800`, 5.77:1; light `gray-600` on `gray-100`, 6.88:1), in the chips and both row layouts; the red Locked tag unchanged. Never the whole entry faded (Shared: Rules added in v9)
> - `players/controller/_status_panel` (v2): one fixed slot above SET!, portrait 64px tall, landscape 144×104, computer 248×76. Variants: [...] idle: empty, the slot keeps its size
> - `players/controller/_found_banner` (v2): `green-950` panel with a `green-500` border, the 3 cards small, the caller's dot, "Alex found a Set" and "+1" in `green-400`. Absolutely positioned over the top of the board area, over the scoreboard in portrait. `pointer-events: none`, `.found-set-flash`
> - `players/controller/_roster` (v2): the Waiting roster, two columns, each a dot, the name, "you" for the player and a `green-400` ✓ once ready. v8: a bot's row carries the bot mark after the name, and its ✓ from the start. v10: on the host's own screen a bot's row ends with the remove control after the ✓ (Components > Remove control); the name truncates further, no row height changes
> - Landing mode toggle (v2): two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-700`, selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`
> - Settings button (v6): [...] Pages (landing, join page, How to play) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon. Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height

### Screens (excerpt)

> - Landing, Desktop: brand on the left (wordmark 136px, tagline 24px `gray-300`, three fanned cards with the caption in `gray-400`), actions on the right in a 448px `gray-900` card with a `gray-800` border: the mode toggle, Start a game (`blue-600`, 60px, display type), its sub-line in `gray-400`, a divider, then "Have a room code?", the code field and a `gray-800` Join button
> - Landing, Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom
> - Settings button placement: Landing: top-right, phone 20px from the top and 16px from the right, desktop 28px and 32px. Player screen, portrait: in the "Room CODE" footer, 8px from the right edge, in every state. Player screen, landscape: play, on the room line at the foot of the scores column (that line becomes a 28px row); Waiting, on the Room line under the invite. Player screen, computer: play, at the right end of the Room footer under the deck line, on the board column's right edge; Waiting and Game over: 40px from the right of the 32px footer. Big screen: 56×56, bottom-right, 40px in from both edges, under the rail
> - Big screen: "Drawn in light for every state (`l-big-*`, `BigScreenTh`), and in dark for waiting and ended (`d-big-waiting4`, `d-big-waiting1`, `d-big-ended`)"; "The room tile, the player pills and the QR tile get the light inset edge; band panels follow the light tinted panel rows; the podium ★ is `yellow-700` in light"
> - Big screen, the waiting rail: "the add-bot tile heads the rail, the Players scoreboard under it"; "`bot-big-waiting8-light` draws the 1280×800 waiting state smaller than 1920: room code 80px, hero text 24px and 20px, pills 24px with 16px dots, Start game 80px tall, rail rows 52px (padding 8px 16px, 36px scores, 6px gaps) so 8 rows fit under the add-bot tile and clear the settings button. The code is the truth for how the built hero and rail shrink; the rail's clearance at 1280: SPEC §8 Big screen, Scoreboard (triage 67). v10: the board draws the hero from before ticket 72 (288px QR, 24px link, 24px pills for 8 players); the built hero and the long-name pills are `bot-big-long800-light` and `bot-big-long720-dark`, which win where they differ. The rail is the same on both"
> - Big screen, Waiting pills, the long-name layout (v10, ticket 73): "pills stay content-sized and wrap, as built [...] The small pill: 34px tall, 20px semibold text on a 28px line, padding 3px 16px, radius 12, 10px between its parts, dot 14px, bot mark 18px, ✓ 18px, remove control 28×28, 6px between pills across and down (4 rows are 154px)". The window table in the design system: 1280×800 has a 552px play area and 192px of room for pills after "240 + 20 + 20 + 80" for the hero, gaps and Start game; the pill block is 154px (4 rows). The new hero line has to find its room in that arithmetic, and you decide how: a shorter hero text step, a smaller room code step or a one-line note under the QR; say which and what it costs in the return.
> - Player screen, Waiting: "Header, then "You're in", the roster, the invite and I'm ready (`green-700`). Once voted: "Ready ✓ · waiting for n more" as outlined `green-700` text on a 12% `green-700` tint, `green-300` text"; "Host's screen (v8): the add-bot control's row right under the roster, before the invite in portrait, in the roster column in landscape and inside the roster panel on computer; no page scroll with 8 players in portrait and 7 in landscape and computer"
> - Player screen, during play: "Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill. Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column. Computer: the board on the left; a 248px side column with the scoreboard stacked above the status panel, SET! and its pill. Deck: "N cards left in the deck" with the board"; "Found-set banner: in portrait it covers the scoreboard for its 3s; the board under it shows the replaced cards with the arrive outline"

### Changed since the boards

The boards predate these changelog entries after the starting boards were drawn. The starting boards do not show them yet: apply them to any board this brief touches.

> - v12, 2026-12-02: ticket 104, the pick ring: a two-part ring (the theme's page color, then the caller's `ring` shade) as two `box-shadow` spreads on the wrapper of each card another player has picked, 3px gap and 6px ring on the big screen, 2 and 3px on the computer, 1 and 2px on the phones, with how it sits with the light card edge, the arrival outline and the blue selected ring, which never shares a screen with it (Components > Pick ring, Shared: Tokens, Pick ring gap, Shared: Rules added in v12); five claiming boards and the colors sheet.
> - v12, 2026-12-02: ticket 105, the call's announcement in the caller's color: three shades computed from `Player#color` per theme with `color-mix` (`tint`, `ring`, `strong`), checked on the 8 presets, replacing the yellow of the big screen's Claiming band, the other players' status panel and the SET! ring; scoreboard rows and the claimer's "Your SET!" bar stay yellow (Shared: Tokens, Caller shades, Shared: Themes (v6), Shared: Rules added in v12, Components > games/_announcement, players/controller/_status_panel, players/controller/_button_ring, Bot mark); the SPEC §10 quote's yellow row and player colors line corrected to SPEC; on `claim-colors-sheet` and the five claiming boards.
> - v11, 2026-12-02: ticket 113, the records corrected to SPEC, nothing new designed: the Open questions note on the Locked out boards gives the lockout as 3 s when the claim cost a point and 15 s otherwise (ticket 106), and says all the Locked out boards, dark and light, are redrawn in the next brief that touches lockout.
> - v11, 2026-12-02: ticket 111, the records corrected to the build, nothing new designed: the locked-out `_status_panel` variant reads "Wrong! −1" or "Time's up! −1" with the "−1" only when a point was lost (Components > players/controller/_status_panel).
> - v11, 2026-12-02: ticket 108, parts removed, nothing added: the game ends as the deck empties, so the Deck is empty pills (the big screen's row in the meaning fills, the player screen's deck line), the End game vote in `players/controller/_secondary_action` and the orange meaning row with `orange-700` in the meaning fills are gone (Shared: Rules, Components, Screens > Player screen).

In practice for these boards: a starting board that draws a "Deck is empty" pill or an End game control draws something the game no longer has; leave it out of the new board. A starting board's claiming band, status panel and SET! ring drawn in yellow, and any board with no pick rings, is older than v12; none of the eight boards shows a claim running, so this changes nothing unless a starting board has one, in which case draw the idle state. The Open questions say: "The v12 claiming boards disagree with the older ones on purpose, and win" and "The older player boards also show "Ada" as the viewer and locked entries at 45% opacity, which tickets 76 and 91 changed. The next brief that touches a claiming board redraws them." (Locked entries: muted text, never opacity, v9.)

## Boundaries

- Change no existing board. The eight boards are new, in a new row under a new title note, "14 · Hide scores (ticket 109)". Add them, and the note, to `project/canvas.json`; read the file again right before publishing it, and publish it only because boards and a note are added.
- The built screens are the code's: where this brief or a starting board and the built screen differ in a part ticket 109 does not touch, the built screen wins. Tickets that changed the screens since their boards were drawn, in parts this brief does not touch: 67, 71, 72, 73 (the big screen's rail and hero fit), 76 and 91 (the locked entry), 104 and 105 (the claiming band, panel and pick rings), 106 (the lockout's length), 107 (the big screen's card grid), 108 (the deck ends the game). The boards for the screens 109 touches (landing, the big screen's waiting and playing states, the player screen's Waiting and play) are not redrawn: each new board is a new state of the screen beside them.
- The claim boards (`claim-*`) are `exploring` in the handoff doc and stay as they are.
- Draw no deck level, no second checkbox and no change to "N cards left in the deck" (ticket 110, next round). Draw no settings menu change: Hide scores is not a setting.
- Draw no new meaning color, token or palette value if the existing ones will do. If the placeholder or the note needs a new token, say so under New tokens.
- Draw no behaviour the spec does not state. A decision a user would notice working differently (a different order, a number that shows somewhere SPEC hides it, a word the spec does not give) goes under Decisions the spec does not cover and Open questions, never into a board silently.

## The return

When the boards are drawn, finish with the return, in this exact format. Write `None` under a heading with nothing in it. Begin it with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

```
Design return for tickets 109.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Say, in the return: the placeholder's form and where each size is used (with its contrast ratio on each row fill, both themes), its accessible name ("Score hidden"); the checkbox's sizes and looks; the note's wording (the spec gives "Scores hidden"), size, color and place on each screen; the waiting line's place and what it cost the hero's fit at 1280×800; what takes the space the "+1" had on the Correct panel and the found-set banner; the answers to the two fit questions under Not drawn.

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
