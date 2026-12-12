Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md version 22, 2026-12-12.

# Design brief: tickets 212, 213, 216, 217, 218

## Context

Onset is real-time multiplayer Set: each player plays on their own **player screen** (a phone or a computer), and a shared **big screen** is optional. Before a game starts, every player sits on the player screen's **Waiting** state: "You're in", the roster of who is in the **room**, the invite that brings in the next player, and I'm ready (the **ready vote**). On the **host**'s own player screen (the player who joined from the browser that created the room) the Waiting screen also carries the **add-bot control**, and each **bot** in the roster carries a **level control** (the level meter) and a **remove control**.

Glossary terms these screens show:

- **Player screen**: One player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote.
- **Room**: One game, identified by its six-character room code, from waiting through play to the end.
- **Host**: The browser that created a room, marked by its `host_game` cookie. Not a player: it gets the big screen's Start game and Play again and adds bots, changes their level and removes them, and every host action checks the cookie. The player who joins from that browser is recorded only so their player screen shows the add-bot control, the level controls and the remove controls; it grants them nothing else.
- **Bot**: A player Onset plays itself, added (and removed) by the host while the room is waiting, at Easy, Medium or Hard, its level changeable until play starts. One can also come with the room, chosen on the landing. It only claims Sets, after a delay its level sets, and never votes.
- **Add-bot control**: The host's three buttons, Easy, Medium and Hard, each adding one bot at that level to a waiting room, on the big screen and on the host's own player screen. Disabled, with "Room full", once every color is taken.
- **Level control**: The host's button on each bot showing its level (the word on the big screen, the level meter's one, two or three filled bars on the host's player screen roster), each tap moving it to the next (Easy, Medium, Hard, then Easy again) in a waiting room, the bot keeping its color and taking a name of its new level, on its pill on the big screen and on its row in the host's own player screen's roster. Never on a person, and gone once play starts.
- **Remove control**: The host's button on each bot, removing that bot from a waiting room in one tap with no confirmation, on its pill on the big screen and on its row in the host's own player screen's roster. Never on a person, and gone once play starts.
- **Bot mark**: The small bot glyph after a bot's name wherever a player's name shows. A screen reader reads it as "bot", so a bot reads apart from a person who named themselves "Easy bot".
- **Ready vote**: The vote each person casts to start a room (I'm ready), or to play again once it has ended (Play again). A bot casts none: it counts as voted to start from the moment it joins, so the room starts once every person has voted, and Play again waits on the active players only, which a bot never is.
- **Hide scores**: A game option, chosen with the game's mode when a room is created, that keeps every points number off every screen until the game ends. Players still see each other and their colors, scoreboards run in join order meanwhile, and the final standings are the reveal.
- **Deck levels**: A game option, chosen with the game's mode when a room is created, that shows how far the game is through the deck as beginning, middle or end instead of the number of cards left. It is separate from Hide scores and from the mode, so any mix is allowed.

## What to design

One screen, the **player screen's Waiting state**, for five tickets:

- **212**: the roster lists one player per row, one under another, in every layout, each row numbered in join order (1 to n, bots included). Where 8 rows do not fit beside the rest of the screen, the roster scrolls inside itself, never the page.
- **213**: in the computer layout, on a window tall enough, the invite shows the join QR on screen with no tap, and no Show QR button. You name the window height from which it shows; below it (1024×640 included) the computer layout keeps Show QR.
- **216**: in a Hide scores room the Waiting header has no score slot (dot and name alone), in every layout. The "Scores are hidden until the game ends" line under "You're in" keeps its eye-off mark: that is the one sign on the screen. Rooms without Hide scores keep the header's 0.
- **217**: a bot's row in the roster has no ✓ (a bot is always ready, so its ✓ never changed); a person's row keeps the ✓ once they have voted. On the host's roster, the level meter must read as a control (a button that changes the bot's level), and must not be mistaken for the deck level marker (the three-step stair the Deck levels option shows), which it looks like today.
- **218**: the add-bot control's three buttons (+ Easy, + Medium, + Hard) look too big for what they do: at a wide window each takes a third of the panel and is as tall as a primary control. Make them smaller, sized to a secondary action, never under the 24×24 target minimum.

Widths from the design system's screen anatomy: portrait 375×667, landscape 667×375, computer 1024×640, and one taller computer window for 213 (draw it at 1280×800 unless you name a different threshold that needs another size).

Six boards at most. Draw these five:

1. **Portrait 375×667, dark, host, Hide scores room, 8 players with 3 bots, not yet voted (I'm ready), add-bot control disabled with "Room full".** Shows 212 (numbered rows, the roster scrolling inside itself if 8 rows do not fit), 216 (header with no score slot), 217 (bot rows without ✓, a person's row with ✓, the level meter as a control) and 218 (the smaller add-bot buttons, disabled).
2. **Landscape 667×375, light, host, Hide scores and Deck levels room (both waiting lines), 7 players with 2 bots, voted ("Ready ✓ · waiting for n more"), add-bot control enabled.** Shows 212, 216, 217, 218 in the landscape columns, with one level meter focused.
3. **Computer 1024×640, dark, host, Hide scores room, 8 players with 3 bots, I'm ready, add-bot control enabled (7 players) or disabled (8): draw it with 8, disabled.** Keeps Show QR (213: the window is below the height). One level meter hovered, one focused.
4. **Computer, the taller window (1280×800 or the height you name), light, host, a room with no option, 8 players with 3 bots, I'm ready.** Shows 213: the QR on its white tile above the invite's room code, at least 160px, with no Show QR button. The header shows the score 0 (no Hide scores). Say in Decisions the exact height from which the QR shows and its size there.
5. **Portrait 375×667, light, not the host, a room with no option, 4 players with 1 bot, the viewer voted.** Shows the roster as other players see it: numbered rows, the bot with its mark and no ✓ and no controls, no add-bot row, the header with its 0.

States the boards cover: default (I'm ready), voted, host with the control enabled and disabled ("Room full"), host and non-host, Hide scores, Deck levels, no option. The Waiting screen has no loading or empty state of its own: alone in the room is the "Waiting for more players to join…" state, unchanged by these tickets (no board). The QR sheet (portrait, landscape, short computer) is unchanged (no board). No Favicon board: the design system has no `## Favicon` section saying it is not designed yet.

## Spec facts

### Player screen, Waiting (SPEC § 8. Player screen)

Under "## 8. Player screen (`/games/:code/controller`)":

> Full height, no page scroll. A strip of the player's color across the top, and under it the top row (below). The player screen stands alone (§1): in every playing state it shows the board, the scoreboard and the deck line (the count, or the level in a Deck levels room), so a room needs no big screen. Waiting and game over keep a header with dot, name and score, since their bodies already list every player. In a Hide scores room the header on Waiting has no score slot, dot and name alone, in every layout: the Waiting screen's "Scores are hidden until the game ends" line, with the hidden-score mark beside it, is the one sign there (Hide scores). History: until ticket 216 the header's score on Waiting was the placeholder, so the mark showed twice on one screen, once at the header's right end and once beside that line. Three layouts, chosen by the viewport alone, whatever the input:
>
> - **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.
> - **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.
> - **Computer** (1024px wide and up, Tailwind `lg:`): a board-sized card grid on the left and a side column with the scoreboard stacked above the state's panel, SET! and its pill, so the board keeps the width.

(The "Top row" paragraph that follows, moving "Room CODE" and the settings button to the top of the screen, is ticket 214, held for the next round: see Boundaries.)

> 1. **Waiting**: "You're in", the roster with "you" and ✓ marks, then **I'm ready** (the ready vote, §5 `POST /games/:code/ready`). Once voted: "Ready ✓ · waiting for n more", n counting people only, since a bot is always ready. In a Hide scores room the screen also says "Scores are hidden until the game ends" (Hide scores). In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels). Alone in the room, a player cannot vote: "Waiting for more players to join…" takes the place of I'm ready, so the voted line never reads "waiting for 0 more". A bot in the room counts as a player here, so a person with a bot can vote and play (AI opponent). Bots sit in the roster with their bot mark and no ✓: a bot is always ready (AI opponent, Ready at once), so its ✓ would never change, while a person's ✓ shows who the room still waits for.
>
> The **roster** lists one player per row, one under another, in every layout, so the count is plain at a glance. Each row starts with its number, then the dot, the name, "you" on the player's own row, the bot mark on a bot and, on a person's row, the ✓ once ready (and on the host's screen a bot's level and remove controls). A bot's row has no ✓ (above). The rows run in join order, bots included, numbered 1 to n down the list: a player leaving or a bot removed renumbers the rest, so the last number is always the number of players in the room. Where the window has no room for every row beside the rest of the waiting screen, the roster scrolls inside itself, never the page, as the game over standings do; the rows scroll, while "You're in", the add-bot control, the invite and I'm ready stay on screen. History: until ticket 212 the roster had two columns and no numbers, so on a wide window two players shared one line; until ticket 217 a bot's row carried a ✓ too, which never changed.
>
> On the host's own player screen (the player who joined from the host browser, §4 `host_player_id`) the waiting screen also carries the **add-bot control** (AI opponent), and each bot in the roster a **level control** (AI opponent, Changing a bot's level) and a **remove control** (AI opponent, Removing a bot). Other player screens show the bots, not the controls.
>
> Every player's waiting screen also carries the **invite**, so anyone in the room can bring in the next player; it goes once play starts, since late joining stays blocked, remote players included:
> - The room code in large type, with "or open HOST and enter the code" (`join_host`), as on the big screen.
> - **Copy link**: copies the join page URL (`/games/:code/players/join`, the URL the big screen QR encodes) and reads "Copied ✓" for 2s. Where the browser has the Web Share API and a touch screen (`pointer: coarse`), it reads **Share link** and opens the native share sheet with that URL and "Room CODE" instead. A cancelled share changes nothing; a failed copy reads "Couldn't copy" for 2s, the code and host staying on screen to share by hand.
> - **The QR on screen**: in the computer layout (1024px wide and up), on a window tall enough for it, the invite shows the join URL's QR on its white tile (§10, QR codes) above the room code, with no tap, so a phone beside the computer scans it straight away. Its size comes from the design pass, never under 160px, the floor the big screen keeps so a phone still scans it. The height from which it shows is one the design pass names, chosen by the window's size alone, as the layouts are, never by measuring the page: below it the computer layout keeps Show QR, as the 1024×640 window does, where the waiting screen has no room for a QR. Where the QR is on screen there is no Show QR button and no sheet: the QR already shows, and it sends no event, since nothing is tapped. History: until ticket 213 the QR showed only behind Show QR in every layout, so the computer layout's invite panel stood mostly empty.
> - **Show QR**: in portrait, in landscape and in the computer layout below the height above, opens a sheet over the player screen with the join URL's QR on a white tile, as large as fits up to 18rem, the room code under it and **Done** to close it. The QR stays behind this tap there so the waiting screen fits without it: a phone, which is what scans, rarely needs its own QR on screen. Any room update (someone joins or votes) re-renders `#controller_status` and closes the sheet; one tap reopens it.
> - **Show on a big screen →**: a text link that opens the room's big screen `/games/:code` in a new tab, as **Join from this computer →** does, so the player screen stays open.
>
> With 8 players and the invite, and on the host's screen the add-bot control, the level controls and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640, the roster scrolling inside itself where its 8 rows do not fit (the roster, above). The on-screen QR (above) never adds a page scroll or makes the roster scroll where it would not without it: a window with no room for it keeps Show QR. The exact layout, at which windows the roster scrolls and from which height the QR shows, come from the design pass.

Under "## Shared: 10. Cards and visual system":

> QR codes: dark modules on a white tile. Inverted codes fail on some phone cameras.

Under "## Shared: 17. Telemetry" (the event Show QR sends; the on-screen QR sends none):

> | `invite_shared` | `method`: `web_share` (the share sheet completed), `copy` (the link was copied) or `qr` (Show QR opened) | The waiting invite (`invite` controller, §8 Player screen) |

### The add-bot control, the level control and the remove control (SPEC, AI opponent)

Under "### Adding a bot":

> - **Levels**: **Easy**, **Medium** and **Hard**, one button each in the **add-bot control**. One tap adds one bot at that level, so three bots take three taps, or three presses of Enter, since the focused button keeps the focus through the redraw (§7, Hooks: Keyboard focus survives a redraw); there is no level picker to open or close, and the control does not change while the add is on its way: the broadcast shows the bot (§7). A room may hold several bots, of any levels, up to its eight colors. With every color taken the three buttons are disabled, as Join is on a full room, with the reason "Room full" beside them
> - **Accessible names**: the control is a group named "Add a bot", its buttons "Add Easy bot", "Add Medium bot" and "Add Hard bot", the visible level word inside each name. Disabled, the buttons point to the "Room full" reason with `aria-describedby`
> - **Name and color**: "Easy bot", "Medium bot", "Hard bot"; a second bot at the same level is "Easy bot 2", and so on, so names stay unique (§4). A new bot takes the lowest free name of its level, matched case-insensitively as §4 matches names, so after a removal (Removing a bot) "Easy bot" is used again before "Easy bot 3", and a name a person already took ("easy bot") is skipped. The first free color in preset order, as the join page selects one
> - **Ready at once**: a bot counts as voted in the ready vote from the moment it joins, so its ✓ shows at once on the big screen's pills; the player screen's roster gives a bot no ✓, since it never changes (§8 Player screen, Waiting). A room starts with at least 2 players, bots included, and at least one person: the ready vote starts it when every person has voted, and the big screen's Start game is disabled while every player is a bot, since nobody could call No Set or vote to play again
> - **Shown everywhere a player is**: the waiting roster and pills, both scoreboards, the standings, the podium and the announcements ("Easy bot is calling SET!", "Easy bot found a Set", "Easy bot wins"), with a bot mark beside the name. The mark is not decoration: it reads "bot" to a screen reader (`role="img"`, `aria-label="bot"`), so "Easy bot, bot" is heard in every list, pill, row and announcement, and a person who named themselves "Easy bot" still reads apart from a bot. The control's look, where it sits on each screen and the bot mark come from the design pass

Under "### Changing a bot's level":

> - **The control**: one button showing the bot's level, Easy, Medium or Hard: as the word on the big screen's pill, and as the **level meter** on the host's player screen roster, three rising bars with one, two or three filled for Easy, Medium and Hard, so a bot's name keeps room beside it on a phone (ticket 199). The meter is the same width at every level and hidden from assistive tech, which reads the accessible name below; the bot's name still carries the level word. One tap moves it to the next, Easy to Medium to Hard and back to Easy, so there is no level picker to open or close, as the add-bot control has none. The tap sends the level it moves to, never "the next one", so a second tap from a page the broadcast has not yet redrawn sends the same level and changes nothing. The control does not change while the request is on its way: the broadcast shows the new level (§7). Its look comes from the design pass
> - **Accessible name**: "Change Easy bot to Medium", the bot's name and the level a tap gives, so it follows the bot's name and level as they change

Under "### Removing a bot":

> - **Who and where**: the host, as for adding one (`host_game` cookie), with the remove control on each bot: its pill on the big screen's waiting state and its row in the waiting roster of the host's own player screen (§8). `DELETE /games/:code/bots/:id` (§5) checks the cookie, as Start game does. Its accessible name is "Remove Easy bot", the bot's name after "Remove"; its look comes from the design pass
> - **What follows**: the bot leaves every roster, pill and count on every screen at once, by broadcast (§7), its color goes back to the free ones and its name can be taken again (Adding a bot). It leaves the ready vote with it: "n of m ready" and the player count drop, and a room left with one person reads "Need at least 2 players" on the big screen and "Waiting for more players to join…" on the player screen again. A removal never starts the game: a room in which every person had voted would already be playing. With a color free again, a disabled add-bot control comes back at once, and the join page, which does not update live (§8), offers that color on its next load

### Hide scores (SPEC, Hide scores)

> - **What hides**: every points number. The big screen's scoreboard scores, the player screen's scoreboard scores and its header's score on Waiting (which goes, slot and all, rather than taking a placeholder: §8, Player screen), the "+1" of the player screen's Set found panel (§8, Player screen, state 7) and of the big screen's Correct panel, and the "−1" of the big screen's Wrong or Time's up panel and of the player's locked-out panel, which then read "Wrong!" or "Time's up!" alone, as for a player with nothing to lose (§8). A "+1" or "−1" would let the room count the scores back.
> - **The placeholder**: each hidden number is replaced by a placeholder mark in the same slot and size, so rows and panels do not shift when the room ends. Its form comes from the design pass. Read aloud it says "Score hidden". The one exception is the player screen's header on Waiting, whose score slot goes instead (§8, Player screen), since the Waiting line beside "You're in" already carries the mark and every score there is 0 in any room; nothing shifts for it, since Waiting never turns straight into game over (Play again goes straight into play). Every placeholder during play stays.
> - **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "Scores are hidden until the game ends", and each scoreboard (the big screen's rail, waiting and playing, and the player screen's play scoreboard, which the Waiting screen has none of) carries a short "Scores hidden" note while the room is waiting or playing, so a placeholder never looks broken. Where they sit and how they fit comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.

### Deck levels (SPEC, Deck levels)

> - **What it says**: "Deck: beginning", "Deck: middle" or "Deck: end", with a three-step marker beside the words, one, two or three steps lit for the level. The words carry the meaning, so they read at 2 m and to a screen reader; the marker is the glance, and a screen reader skips it. The marker's form, the steps' colors and the line's size come from the design pass.
> - **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "The deck shows as beginning, middle or end" (§8). Once play starts nothing extra is said: the deck line itself is the explanation. Where the line sits and how it fits comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.

## Design rules (docs/design-system.md version 22, quoted)

### Tokens and themes

From "## Shared: Themes (v6)", Surfaces and borders:

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
| Own scoreboard entry | `gray-800`, border `gray-500` | `gray-100`, border `gray-500` | |
| Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |

Text:

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |

Meaning colors, the rows these screens use:

| Panel | Dark | Light |
|---|---|---|
| Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Green (✓, all the same, Right: +1) | `green-400` | `green-700` | 4.80:1 |
| Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |

| Role | Dark | Light |
|---|---|---|
| Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Overlay behind the QR sheet | `gray-950` at 85% | `gray-950` at 45%; the sheet white with a `gray-300` top border |
| QR tile | white, dark modules | the same, plus the 1px `gray-200` inset edge |

Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

> v2 adds no tokens: every new color is from the Tailwind default palette. v7 adds `muted`, the one color outside it. [...] v21 adds none: the level meter's filled bars take body text (`gray-300` dark, `gray-700` light) and primary text on hover, its empty bars `gray-600` (dark) and `gray-400` (light), its box the level control's border, fill and focus outline.

### Shared rules

From "## Shared: Rules added in v2":

> - White text on green uses `green-700` (`#15803D`); `green-600` is about 3.3:1. I'm ready and Play again on the player screen
> - Copy link feedback stays neutral gray: green and red are reserved by the meaning table

From "## Shared: Rules added in v6":

> - Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
> - A panel with no border (big screen room tile and player pills, How to play panels, the QR tile) gets a 1px `gray-200` inset edge in light, as a `box-shadow`, so nothing resizes. Panels that already have a border keep it, recoloured
> - Light muted text (`gray-500`) sits only on the page or on white in light, never on `gray-100`. Dark muted: Shared: Rules added in v7
> - The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the "Room CODE" footer row

From "## Shared: Rules added in v7":

> - Dark muted text and dark placeholders are `muted` `#7C8390`, never `gray-500`. Dark muted sits only on `gray-950`, `gray-900` (the placeholders in their fields) or the No Set band, never on `gray-800` (3.85:1)
> - The player screen settings button icon follows muted in both themes (dark `#7C8390`, 5.28:1; its bar is 3:1 as a graphic), so the "Room CODE" footer row stays one shade

From "## Shared: Rules added in v8":

> - A bot shows the bot mark (Components > Bot mark) right after its name everywhere a player's name shows: big screen pills, rail scoreboard rows, the announcement band, the ended headline and the podium; player screen roster, play scoreboard chips and rows, the status panel (the Set found panel since v19, which replaces the found-set banner), the winner line and the standings. It comes after "you" where both show, and before the ✓, the Locked tag and the score, so it never moves those
> - The mark takes secondary text (`gray-400` dark, `gray-600` light); on a claim-filled entry (`yellow-400`) the entry's `gray-950` text; in a band the band's name color
> - The add-bot control (Components > Add-bot control) sits on the big screen's waiting rail and under the host's own waiting roster, nowhere else. It exists only while waiting, so it never moves SET!, the pill slot or the board

From "## Shared: Rules added in v10":

> - The remove control (Components > Remove control) sits on a bot's big screen pill and on a bot's row in the host's own waiting roster, last after the ✓, nowhere else, never on a person. It exists only while waiting, so it never moves SET!, the pill slot or the board. It is never red or green, in any state: red means wrong or locked, green means ready
> - On a pill or a roster row the name is the only part that gives: it truncates with an ellipsis (`min-width: 0`, one line) while the dot, the bot mark, the ✓ and the remove control are `flex: none` and always show in full. v20: the level control joins them, between the ✓ and the remove control (Shared: Rules added in v20); v21: on the host's roster it is the level meter (Shared: Rules added in v21)
> - The remove control's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), so a tap on a phone leaves no stuck hover look

From "## Shared: Rules added in v13":

> - Every points number is replaced by the hidden-score mark (Components > Hidden score), in the same slot and the number's size, so no row, chip, header or panel changes height or position when the room ends: the big screen's rail rows (waiting and playing), the player screen's chips and rows, and the Waiting header. The name, which truncates, absorbs the few pixels of width a one-digit score had
> - The waiting line "Scores are hidden until the game ends" (Components > Hide scores line) sits in the big screen's hero text column and under "You're in" on the player screen's Waiting, so the header, the invite and the "I'm ready" slot stay fixed
> - The mark's accessible name is the fixed string "Score hidden" on every use, never the number it hides (SPEC, Hide scores, Never in the page)

(Ticket 216 changes the first of these on the Waiting header only: there the score slot goes, rather than taking the mark. Record the change under New or changed rules.)

From "## Shared: Rules added in v14":

> - Waiting lines: with both options on, "Scores are hidden until the game ends" comes first and "The deck shows as beginning, middle or end" under it, the order of the landing's checkboxes. With one option on, its line alone, as v13 draws Hide scores. Both lines share the size, weight and color of the screen's option lines (Shared: Rules added in v13)
> - Player screen Waiting, portrait, two lines: a two-line subtitle under "You're in", 4px under the title, 2px between the lines; the body gap steps from 14px to 12px, so the body is 549px of 553px (4px spare). With one line the gap stays 14px
> - Not drawn, derived (arithmetic in Screens): the Waiting screens in landscape and computer keep both lines inside their no-scroll rules; the big screen's 1280×720 hero takes two option lines with 4px spare; at 1920×1080 the hero keeps its height

From "## Shared: Rules added in v20":

> - The level control (Components > Level control) sits on every bot's big screen pill and on every bot's row in the host's own waiting roster, after the ✓ and before the remove control, never on a person. A bot's pill or row reads dot, name, bot mark, ✓, level control, remove control. It exists only while waiting, as the remove control, so it never moves SET!, the pill slot or the board
> - The level control is `flex: none` with the dot, the bot mark, the ✓ and the remove control: the name is still the only part that gives (Shared: Rules added in v10). It is never red or green, in any state: the level is a setting, not a result
> - The level control's hover look applies only where the device hovers (`@media (hover: hover)`), the v10 rule; its focus look is on every screen

(Ticket 217 takes the ✓ off a bot's roster row on the player screen: a bot's row there reads number, dot, name, bot mark, then on the host's screen the level meter and the remove control. The big screen's pills keep the bot's ✓.)

From "## Shared: Rules added in v21":

> - On the host's roster, portrait, landscape and computer, the level control shows the level as the level meter (Components > Level control, Roster variant), a square holding three rising bars, one, two or three filled for Easy, Medium and Hard, in place of the word. The big screen pill keeps the word. The bot's name still carries the level word ("Easy bot"), so the meter is the level's second showing there, as the word was in v20; the button's accessible name and `id` are SPEC's, unchanged
> - The meter is the same width at every level, so a bot's name has the same room beside Easy, Medium and Hard
> - The host's roster rows: the gap between a row's parts goes from 6px to 4px in portrait and landscape and from 10px to 8px on computer, on every row, a person's included. Row heights and the gaps between rows are unchanged
> - The remove control's left margin on the host's roster is -4px in every layout (portrait was -6px, landscape -5px; computer was already -4px), as the `name-wait-*` boards draw it (Components > Remove control)
> - The landscape level control grows from 22px to 24px tall, a 24×24 square, the WCAG 2.2 AA 2.5.8 minimum; it still fits the 26px row
> - What the name gets: about 65px in portrait (was about 40px, 28px beside Medium), about 63px in landscape, about 80px on computer (was 40px to 55px). "Easy bot" and "Hard bot" show whole; "Medium bot 2" truncates to "Medium…". No Waiting screen grows: the spare stays 4px in portrait with Deck levels, 5px in landscape and 2px on computer (Screens > Player screen, Waiting)
> - The empty bars sit under 3:1 against the page on purpose (Components > Level control, Roster variant): the filled bars carry the level at 9.9:1 or more, filled and empty differ by 4:1 or more, and the accessible name and the bot's name both give the level in words
> - Boards `name-wait-p8-dark`, `name-wait-l7-light`, `name-wait-c7-dark`, self-contained, imported by none. They win over `lvl-wait-p8-dark`, `lvl-wait-l7-light` and the `lvl-wait-l7-light` computer callout for a bot's row on the host's roster, and over the `bot-remove-*` boards for the remove control's margins

### Components

> ### players/controller/_header
> - `players/controller/_header`: header with dot, name and score, on Waiting and Game over. v13: on Waiting in a Hide scores room the score is the hidden-score mark, 24px in portrait (22px in landscape, 28px on computer, following the number); the dot and name do not change. Game over shows the real score

> ### players/controller/_roster
> - `players/controller/_roster` (v2): the Waiting roster, two columns, each a dot, the name, "you" for the player and a `green-400` ✓ once ready. v8: a bot's row carries the bot mark after the name, and its ✓ from the start. v10: on the host's own screen a bot's row ends with the remove control after the ✓ (Components > Remove control); the name truncates further, no row height changes. v20: on the host's own screen a bot's row carries the level control between the ✓ and the remove control (Components > Level control), and the gap between a row's parts is 6px on every row in portrait and landscape (was 8px and 7px); the name truncates hard there (Open questions). v21: there the level control is the level meter, and the gap is 4px in portrait and landscape and 8px on computer (was 10px), so the name has about 65px, 63px and 80px (Shared: Rules added in v21)
> ### players/controller/_invite
> - `players/controller/_invite` (v2): the room code in display type, "or open onset.joaotorr.es and enter the code" (`join_host`), the link button (Copy link, Copied ✓, Couldn't copy, Share link), a Show QR button and the "Show on a big screen →" text link
> ### players/controller/_qr_sheet
> - `players/controller/_qr_sheet` (v2): overlay `gray-950` at 85%. Portrait: a bottom sheet. Landscape: a centered card, QR on the left, code and Done on the right. Computer: a centered 352px modal. QR on a white tile, 288px in portrait and computer, 300px in landscape, the code under it, Done in `blue-600`

> ### Settings button
>   - Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height

> ### Bot mark
>   - Player screen waiting roster: 14px portrait, 13px landscape, 16px computer

> ### Add-bot control
> - Add-bot control (v8): a group of three equal buttons, one per level, Easy, Medium and Hard, each a 2.5-stroke "+" glyph then the level, in the Raised, bordered style of Copy link and Show QR (dark `gray-800`, `gray-700` border, `gray-50` text; light `gray-100`, `gray-300` border, `gray-900` text, 16.12:1). No picker and no open state. What a tap does, its accessible names and its disabled reason's words: SPEC, AI opponent
>   - Big screen: a panel tile at the top of the rail while waiting, in the room tile's place (the room tile is hidden while waiting); gone once play starts. Panel, radius 24, padding 20, the light inset edge. "ADD A BOT" label 18px uppercase, 0.1em tracking, secondary text, as "ROOM" and "PLAYERS". Then the three buttons, 56px tall, radius 14, gap 10, 22px semibold, 18px "+". Tile 136px tall, 16px shorter than the room tile, so the rail is no taller while waiting than in play
>   - Player screen, host only, while waiting: one row right under the roster, before the invite. The label "Add a bot" in a fixed column on the left, then the three buttons. Portrait: 44px tall, label column 72px, 14px semibold label, 15px buttons, 14px "+", radius 12, gap 8. Landscape: 40px tall, label column 64px, 13px label, 14px buttons, 13px "+", in the roster column. Computer: 48px tall, label column 88px, 16px label and buttons, 16px "+", inside the roster panel
>   - Focus: the 2px `blue-500` outline at 2px offset on the focused button (boards `bot-big-botsonly-dark`, `bot-waiting-p-alone-light`)
>   - Pressed or pending: none. The action answers 204 and the broadcast adds the bot; the control does not change
>   - Disabled, every color taken: all three take the disabled gray button (`gray-800` + `gray-500` dark, `gray-200` + `gray-600` light, 6.10:1; labels exempt), the border set to the fill so nothing resizes, `disabled` and `aria-describedby` on the reason. The reason sits at the right of the big screen tile's label row (18px, secondary) and under "Add a bot" in the player screen's label column (12px, secondary) (boards `bot-big-waiting8-light`, `bot-waiting-p8-dark`)
>   - No size moves between states

(Ticket 218 changes the player screen's sizes only; the big screen tile is not in this brief.)

> ### Remove control
>   - Box and hit area: a square, transparent at rest, that is both the hit area and what hover and focus draw on, `flex: none`, every size at least 24×24 CSS px (WCAG 2.2 AA, 2.5.8). The negative vertical margins keep a pill at its height; the negative right margin lets the box overhang the pill's padding or the row's right end by its own inner padding, so the glyph sits where the text edge would (on a roster row it ends where a person's ✓ ends):
>
>   | Place | Box and hit area | Glyph | Radius | Margin |
>   |---|---|---|---|---|
>   | Host's player screen, portrait (28px rows) | 28×28 | 14px | 8 | `0 -7px 0 -4px` (v21, was `0 -7px 0 -6px`) |
>   | Host's player screen, landscape (26px rows) | 26×26 | 13px | 8 | `0 -6px 0 -4px` (v21, was `0 -6px 0 -5px`) |
>   | Host's player screen, computer (36px rows) | 32×32 | 16px | 8 | `0 -8px 0 -4px` |
>
>   - Resting: no fill, the glyph in secondary text. Dark `gray-400` `#9CA3AF`: 6.99:1 on `gray-900` (big screen pill, computer roster panel), 7.93:1 on `gray-950` (portrait and landscape roster). Light `gray-600` `#4B5563`: 7.56:1 on white (big screen pill, computer roster panel), 7.23:1 on `gray-50` (portrait and landscape roster)
>   - Hover (the big screen and the computer player screen only, none on phones): the box fills with Raised, borderless and the glyph goes to primary text. Dark `gray-800` `#1F2937` fill, glyph white on the big screen (14.68:1), `gray-50` on the player screen (14.05:1). Light `gray-200` `#E5E7EB` fill, glyph `gray-900` `#111827` (14.33:1)
>   - Keyboard focus: the 2px `blue-500` outline at 2px offset on the box, glyph as resting. The ring is 3.68:1 on white, 3.52:1 on `gray-50`, 4.83:1 on `gray-900`, 5.48:1 on `gray-950`. On the small pill (34px tall) and on the roster rows the ring passes the pill's or row's edge by 1 to 4px into the gap between rows; nothing moves

(Its "Place: last in the pill or row, after the ✓" now reads, on a bot's roster row, last after the level meter: the bot's row has no ✓.)

> ### Level control
>   - Roster variant, the level meter (v21, ticket 199): on the host's player screen roster, in every layout, the button holds a meter in place of the word (Shared: Rules added in v21). Its accessible name and `id` are the word control's (SPEC); the meter is `aria-hidden="true"`
>     - Box: a square, the word control's 1px strong border and no fill at rest, `flex: none`, the meter centred in it
>     - Meter: inline SVG, 24 viewBox, three bars 4.5 wide with `rx` 1, their bottoms at y 21, at x 3, 9.75 and 16.5, 7, 12 and 17 tall, so they rise left to right. One filled for Easy, two for Medium, three for Hard, counted from the left; the rest empty
>     - Colors: filled bars in body text, dark `gray-300` `#D1D5DB` (13.7:1 on `gray-950`, 12.0:1 on the `gray-900` computer panel), light `gray-700` `#374151` (9.9:1 on `gray-50`, 10.3:1 on white). Empty bars dark `gray-600` `#4B5563` (5.1:1 against a filled bar; 2.7:1 on `gray-950`, 2.4:1 on `gray-900`), light `gray-400` `#9CA3AF` (4.1:1 against a filled bar; 2.4:1 on `gray-50`, 2.5:1 on white). Filled and empty differ by lightness, never by hue, as the deck level marker's steps
>     - Hover (hover devices only, so the computer): the box fills with the raised borderless fill (dark `gray-800`, light `gray-200`) and the filled bars go to primary text (dark `gray-50` 14.05:1, light `gray-900` 14.33:1); the border and the empty bars unchanged
>     - Keyboard focus: the 2px `blue-500` outline at 2px offset, the meter as at rest
>     - Pressed, pending, disabled, error: none, as the word control
>
>     | Place | Box | Meter | Radius |
>     |---|---|---|---|
>     | Host's player screen, portrait (16px names, 28px rows) | 24×24 | 16px | 6 |
>     | Host's player screen, landscape (15px names, 26px rows) | 24×24 (the word control was 22px tall) | 16px | 6 |
>     | Host's player screen, computer (18px names, 36px rows) | 32×32 | 20px | 8 |

> ### Deck level marker
> - Deck level marker (v14, ticket 110): three bars side by side, ascending, so it reads as a stair and a level; one, two or three lit for beginning, middle, end. A lit step is solid, filled with primary text; an unlit step is hollow, an edge in `gray-500` and no fill. Lit and unlit differ by fill and by lightness, never by hue, and the words repeat the level. No new token

> ### Deck waiting line
>   - Player screen Waiting, portrait: 13px on an 18px line, weight 500, body text (dark `gray-300` 13.66:1, light `gray-700` 9.86:1), a 14px mark (bars 4px, 2px apart, 6, 10 and 14px tall). A subtitle under "You're in" like the Hide scores line, 2px under it when both are on. Landscape 12px on 16px and computer 16px on 22px, derived

> ### Hidden score
>   | Waiting header, portrait | 24px | the 24px score (landscape 22px, computer 28px) |

(That row goes with ticket 216: the Waiting header has no score slot in a Hide scores room.)

> ### Hide scores line
>   - Player screen Waiting, portrait: 13px on an 18px line, weight 500, body text (`gray-300` dark, `gray-700` light), a 14px mark, 4px under "You're in" as a subtitle of the title, not a flex child of its own, so the header, the invite and the "I'm ready" slot stay fixed. Landscape and computer: the same subtitle at 12px on 16px and 16px on 22px (derived; fit in Screens > Player screen, Waiting)

### Screens

From "### Settings button placement (tickets 40, 41)":

> - Player screen, portrait: in the "Room CODE" footer, 8px from the right edge, in every state; the menu opens 8px from the right and 46px from the bottom
> - Player screen, landscape: play, on the Room line at the foot of the scores column (that line becomes a 28px row); Waiting, on the Room line under the invite; Game over, on the Room line under Play again and the Back to the main screen link (v15)
> - Player screen, computer: play, at the right end of the Room footer under the deck line, on the board column's right edge; the menu opens with its right edge there, 46px from the bottom. Waiting and Game over: 40px from the right of the 32px footer; the menu opens 40px from the right and 48px from the bottom

From "### Player screen, Waiting (tickets 10, 47, 48)":

> - Header, then "You're in", the roster, the invite and I'm ready (`green-700`). Once voted: "Ready ✓ · waiting for n more" as outlined `green-700` text on a 12% `green-700` tint, `green-300` text
> - Landscape and computer put the roster and the invite side by side
> - Host's screen (v8): the add-bot control's row right under the roster, before the invite in portrait, in the roster column in landscape and inside the roster panel on computer; no page scroll with 8 players in portrait and 7 in landscape and computer (the two-column roster is 4 rows at 7 as at 8). Boards `bot-waiting-p-alone-light`, `bot-waiting-p8-dark`, `bot-waiting-l7-dark`, `bot-waiting-c7-light`. Other players' screens: the roster as those boards draw it, bots with their mark and ✓, and no add-bot row (the roster runs straight into the invite)
> - Host alone (v8): `bot-waiting-p-alone-light` draws "Waiting for more players to join…" as plain secondary text centred in the 56px I'm ready slot; the built `waiting-p-1` look wins where it differs. v10: it also stands as the host-alone state after a removal leaves one person, with the add-bot control enabled and no remove control, since no bot is left
> - Hide scores (v13, ticket 109): the header's score is the hidden-score mark and "Scores are hidden until the game ends" is a subtitle under "You're in" (Components > Hidden score, Hide scores line). Board `hide-waiting-p8-dark` (375×667, dark, host, 8 players with 3 bots, voted, add-bot control disabled, remove controls): no page scroll. Landscape and computer, derived from `bot-waiting-l7-dark` and `bot-waiting-c7-light` (7 players, host): landscape's left column has 345px (375 − 6 − 24); the header 32, "You're in" 24, the roster 116, the add-bot row 40, I'm ready 50 and four 10px gaps make 302, so 43px are free and the 12px/16px subtitle, 4px under the title, costs 20px: 23px left, one line (about 252px of the column's 327px). Computer: the roster panel's inner height is 416px; "You're in" 36, the roster 168, the add-bot row 48, I'm ready 56 and three 18px gaps make 362, so 54px are free and a 16px/22px subtitle, 6px under the title, costs 28px: 26px left, 322px wide in a 454px panel. Neither Waiting screen scrolls
> - Player screen Waiting, Deck levels (v14, ticket 110): the second line, "The deck shows as beginning, middle or end" (Components > Deck waiting line), under the Hide scores line when both options are on. Board `deck-waiting-p8-light` (375×667, light, host, 8 players with 3 bots, voted, add-bot control disabled, remove controls as v13, both options on): two lines under "You're in", 4px under the title and 2px apart, the body gap 12px for a body of 549px of 553px, no page scroll. Derived, not drawn: landscape (from `bot-waiting-l7-dark`) has 43px free in the 345px column, the first line costs 20px (4 + 16) and the second 18px (2 + 16), so 5px spare (3px with a 4px gap between the lines), each line one line of about 275px of 327px; computer (from `bot-waiting-c7-light`) has 54px free in the 416px panel, the first line costs 28px (6 + 22) and the second 24px (2 + 22), so 2px spare, one line each of about 358px of 454px, the thinnest margin of any screen: a build must add no pixel to that column. A third line on any Waiting screen would not fit
> - A bot's name room on the host's roster (v21, ticket 199; Shared: Rules added in v21): a bot's row reads dot, name, bot mark, ✓, level meter, remove control; the gap between a row's parts is 4px in portrait and landscape and 8px on computer, on every row. The name has about 65px in the 164px portrait column, about 63px in landscape's 157px column and about 80px in computer's 216px column, the same beside every level: "Easy bot" and "Hard bot" show whole, "Medium bot 2" reads "Medium…". No row height changes, no Waiting screen grows (4px, 5px and 2px spare as v14) and none scrolls. Boards `name-wait-p8-dark` (375×667 in a 1031px board, dark, host, 8 players with 3 bots; a callout draws the bot rows at rest and focused for each level in both themes), `name-wait-l7-light` (667×375, light, host, 7 players with 2 bots), `name-wait-c7-dark` (1024×640 in a 1428px board, dark, host, 7 players with 2 bots, one meter hovered and one focused; a callout draws the light row at rest, hovered and focused). Other players' screens are unchanged: no controls, their gaps as built
> - The link button's feedback states (Copied ✓, Couldn't copy) stay neutral gray
> - The QR sheet is `_qr_sheet`; the "Room CODE" footer stays

No changelog entry is newer than the boards: the canvas was handed off at version 22, the version this brief is written against.

## Boundaries

- Start from the newest Waiting boards, `name-wait-p8-dark`, `name-wait-l7-light` and `name-wait-c7-dark` (ticket 199): they match the build. Add the five new boards beside them; change no existing board.
- Keep the "Room CODE" footer and the settings button where the built boards have them. Ticket 214 (held for the next round) moves them to a top row on every player screen; ticket 215 (held too) moves the big screen's settings button. Draw neither here.
- The big screen is not in this brief: its pills keep the bot's ✓ and its add-bot tile keeps its sizes.
- Other players' roster rows keep their built part gaps; the code is the truth for every part of the Waiting screen this brief does not name.
- Every fit rule above holds: no page scroll at 375×667, 667×375 and 1024×640 with 8 players and the host's controls; the on-screen QR never adds a page scroll nor makes the roster scroll where it would not without it.

## The return

At the end of the work, write the return in exactly this format, `None` under any heading with nothing in it, beginning with the `Design return` line (no command such as `/request` or `/design-entry` before it, since a pasted command does not run):

```
Design return for tickets 212, 213, 216, 217, 218.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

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
