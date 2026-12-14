Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v26, 2026-12-14.

# Design brief: Forfeit (ticket 241)

## Context

Onset is a live multiplayer game of Set. Everyone in the room plays on their own **player screen** (a phone in portrait or landscape, or a computer), where they call **SET!** and pick three cards; an optional **big screen** (a TV or laptop) shows the board, an announcement band and a rail with the room tile and the **Players** scoreboard. Two themes, Dark and Light, on the same markup.

This round adds **Forfeit**: a person stops playing a game before it ends. Glossary: "**Forfeit**: A person stopping play before the game ends: they can no longer claim or vote in that game, their score is frozen and still ranked, and the others play on. The game ends at once when a forfeit leaves fewer than two players, or no person, in play. It lasts one game." Other terms on these screens: **Locked** (a player locked out after a wrong claim or a time's up), **No Set** (a call that the board holds no Set, which the others agree to), **Hide scores** (a room option that hides every points number until the game ends).

Users: every person in a room, on their own player screen, during play; and the room watching the big screen.

## What to design

Four new things, all for ticket 241:

1. **The Forfeit control** on the player screen during play, in every playing state and every layout: its place and look
2. **The confirm step** it opens: "Forfeit this game?", the line under it, **Forfeit** and **Keep playing**: its form in each layout
3. **The Forfeited state** on the forfeiter's own screen, in place of SET! and the pill slot
4. **The Forfeited tag** on the forfeiter's scoreboard entry on every other screen: the player screen's play scoreboard (portrait chips, landscape and computer rows), the game over standings, and the big screen's rail rows (wide layout and small windows), during play and once ended

Six boards, Classic cards throughout (the Color-blind palette is being redrawn on `cb-*` boards marked `exploring`; leave them alone). Each board is one screen in one state at one width; callouts beside a frame carry the extra states and the other theme.

| # | Board | Width | Theme | State | Callout beside the frame |
|---|---|---|---|---|---|
| 1 | `forfeit-p8-dark` | 375×667 portrait | dark | play, idle, 8 players, 18 cards: the Forfeit control at rest; another player's chip with the Forfeited tag; one other chip Locked | the control at rest, pressed and focused in both themes; where it sits during Claiming (mine), when the tray and Submit replace SET! and its pill |
| 2 | `forfeit-p8-confirm-light` | 375×667 portrait | light | play, someone else claiming (the game carries on under the confirm), the confirm open | the Hide scores wording; the Forfeit button pressed and pending; Keep playing pressed; the confirm in dark |
| 3 | `forfeit-p8-out-dark` | 375×667 portrait | dark | the forfeiter's own screen, Forfeited state, while another player claims (the status slot shows their panel), the own chip with the Forfeited tag | the Hide scores variant ("Your score stays" with no number); the Forfeited state beside a No Set panel and a Set found panel in the slot; the game over standings at 32px rows with a Forfeited row, own and not own, both themes |
| 4 | `forfeit-l-light` | 667×375 landscape | light | the forfeiter's own screen, Forfeited state, during a No Set countdown (the No Set panel in the status slot, no pill) | the Forfeit control at rest in this layout and the confirm in this layout; a scores column row with the Forfeited tag, own and not own; the game over standings at 34px rows with a Forfeited row; dark |
| 5 | `forfeit-c-dark` | 1024×640 computer | dark | play, idle, the confirm open over the side column or the screen | the control at rest; the Forfeited state in the 248px side column; a row with the Forfeited tag, own and not own; the game over standings at 44px rows with a Forfeited row; light |
| 6 | `forfeit-big-light` | 1280×720 big screen | light | playing, idle with the empty band text, 8 players: one rail row Forfeited, one Locked | the Forfeited row at the 1920×1080 rail size; at the small-window sizes (portrait P1 and landscape L1 rows); in the ended rail; dark |

No Favicon board: the design system has no `## Favicon` section.

### States to cover, per thing

- **Forfeit control**: at rest, pressed, keyboard focus; disabled does not occur (it shows only while the player may forfeit). In every playing state: idle, No Set blocked after a refusal, Claiming (mine) with the tray and Submit, someone else claiming, the No Set countdown (with and without the refusal pair), Locked out, Set found. Board 1 draws idle; the callout shows where it sits when Claiming (mine) replaces SET! and its pill; for the other states it stays where idle puts it, and a callout line says so
- **Confirm**: open; the Forfeit button pressed and pending (its request out over 100 ms); Keep playing pressed; the Hide scores wording. No error state: a failed request gives the Forfeit button back at rest, the confirm still open (spec facts below). It closes on Keep playing, on the room update that redraws `#controller_status`, and on success
- **Forfeited state**: with an empty status slot (idle), with someone else claiming, with a No Set call, with a Set found; Hide scores variant; the own scoreboard entry with the Forfeited tag. No loading, empty or error state of its own
- **Forfeited tag**: on a plain entry and on the player's own entry, in each scoreboard form (portrait chip, landscape row, computer row, game over standings at three sizes, big screen rail at 1920, 1280×720 and small windows), both themes. Never on the podium

## Spec facts, per screen

All quoted from `SPEC.md`.

### The Forfeit control (player screen, during play)

Under `## Forfeit`:

> **The control**: a **Forfeit** control on the player screen during play, in every playing state and every layout, quieter than SET! and No Set. Its place and look come from the design pass, within the player screen's no-page-scroll rules; it never moves SET!, the pill slot or the board. The big screen has none: it holds no player.

> **Who**: a person in play, while the room is `playing`. Not a bot, which never forfeits; not during waiting or game over, which have nothing to forfeit. Any person, the host's player included: the host's controls belong to the browser's `host_game` cookie, which a forfeit leaves alone.

Under `## 8. Player screen (/games/:code/controller)`:

> **Forfeit**: during play every person's player screen carries a **Forfeit** control, with a confirm step, and after forfeiting the screen shows the **Forfeited** state in place of SET! and the pill slot (Forfeit).

> SET! sits in the same fixed slot across idle, locked out, someone else claiming and the No Set countdown, so the thumb never has to move. The pill slot under it holds the state's secondary action: **No Set** or **I agree, no Set**, with **There's a Set** (the refusal) beside it while the player may refuse.

> With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit.

> **Top row**: in every state and every layout, "Room CODE" and the settings button (Settings menu) sit at the top of the screen, under the color strip, the settings button at the top right as on every other page. [...] during play in portrait they make a row of their own above the scoreboard, and in the computer layout a row across the top of the screen; in landscape they sit at the top of the right-hand column, so the board and the action column keep their height. The row never takes more height than the footer had, so the no-page-scroll windows below still hold with 8 players and 18 cards.

The three layouts, same section:

> - **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.
> - **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.
> - **Computer** (1024px wide and up, Tailwind `lg:`): a board-sized card grid on the left and a side column with the scoreboard stacked above the state's panel, SET! and its pill, so the board keeps the width.

Claiming (mine), state 3: "Portrait puts the bar in the status slot above a tray of three slots, which fill as cards are tapped, in place of SET!; landscape and computer show the bar as one block in place of the panel and SET!." The control must be there too ("in every playing state").

Tapping the control opens the confirm and sends nothing, so it takes the pressed look only. Under `## Shared: 8. Views & UX`, Tap feedback:

> **Not pending**: [...] Copy link, Show QR, the QR sheet's Done, the settings button and the menu's close button show their result at once and send no form, so they have no pending look, the pressed look alone.

### The confirm step

Under `## Forfeit`:

> **The confirm**: a tap opens a confirm step on the player screen, "Forfeit this game?" with "You stop playing. Your score stays at P." (in a Hide scores room "You stop playing. Your score stays as it is.", Hide scores, Never in the page), a **Forfeit** button that sends `POST /games/:code/forfeit` (§5) and a **Keep playing** button that closes it. Opening and closing it sends nothing; the game carries on under it, as under the settings menu, and a room update that redraws `#controller_status` closes it, as it closes the QR sheet. Its form comes from the design pass. A confirm because one tap stops the player for the rest of the game, and in a two-player room ends it for both.

Under `## 5` (URL surface table):

> `POST /games/:code/forfeit`: The player stops playing this game, their score frozen, and the room ends at once when fewer than two players, or no person, are left in play (Forfeit). Ignored, still `204`, unless the room is playing and the player is in play: a second tap, a stale page or a tap during waiting or game over changes nothing

Rate limit, `## 5`: "**Forfeit** (`POST /forfeit`, Forfeit): 30 a minute, a count of its own. A player forfeits once a game, so only a script nears it". Errors, `## 5`: "`404`: [...] SET!, a pick, Submit, No Set and Forfeit from a browser that is no player of the room".

What the Forfeit button shows while its request is out and when it fails, under `## Shared: 8. Views & UX`, Tap feedback:

> **Pending**: while the request a tap sent is out. Every form submit and every game-screen action has it [...] It shows on the tapped control once its request has been out 100 ms, so an answer within 100 ms shows nothing, and it ends when the request answers: the `204` of a game-screen action, its broadcast normally landing with it, so an ignored action leaves nothing stuck [...] A redraw that replaces the control ends it too, the new control at rest. A request that fails (no connection, `403`, `404`, `422`, `429`) gives the control back at rest, the screen otherwise as it was (§5, Rate limits).

> **Nothing shows its result early.** What a tap changes [...] still waits for the server: the broadcast for a game-screen action [...]

So the success path is: Forfeit tapped, pending after 100 ms, the broadcast redraws `#controller_status`, which closes the confirm and shows the Forfeited state.

The QR sheet it is likened to, under `## 8. Player screen`, state 1: "**Show QR**: [...] opens a sheet over the player screen with the join URL's QR on a white tile [...] the room code under it and **Done** to close it. [...] Any room update (someone joins or votes) re-renders `#controller_status` and closes the sheet; one tap reopens it."

Telemetry, `## Forfeit`: "`game_forfeited` on the confirm's Forfeit tap, from the forfeiter's screen" (no visual).

### The Forfeited state (the forfeiter's own screen)

Under `## Forfeit`:

> **The forfeiter's screen**: stays in the room and keeps updating: the board (read-only), the scoreboard and the deck line, as for everyone. In place of SET! and the pill slot it shows the **Forfeited** state, "You forfeited" with "Your score stays at P" (no number in a Hide scores room), and no action but the settings button. The status slot keeps showing the room's panels (someone claiming, a No Set call, a found Set) without their actions. A screen reader hears "You forfeited" through the screen's live region (§8 Views & UX, Announcements). Its look comes from the design pass.

> **After it**: the forfeiter is out of play for the rest of the game. They cannot call SET!, tap a card to call it, call No Set, agree or refuse; the No Set count ("n/m agreed") and its resolution count only active players in play (§2 Round flow). Their score is frozen and stays in the standings, ranked by score as every player's: a forfeiter who leads may still win. Their lockout, if any, simply runs out.

> **What it does**: [...] Holding the running claim, the claim drops unjudged: no point lost, no lockout, the picks leave the board and it unfreezes (§6 Key invariants). Every other running thing runs on: another player's claim, a found Set's showing (the forfeiter's own point included) and a No Set call [...]

> **When it ends the game**: when the forfeit leaves fewer than two players in play, or no person in play (a room of bots alone is nobody's game), the room ends in the same update [...] Game over is as every game over: the podium, the winner line, Play again, and the stats rows of its logged-in players [...]

> **Play again**: a forfeit lasts one game. On game over the forfeiter votes Play again as any active player, and `restart!` clears every player's `forfeited_at`, so the next game starts with everyone in play.

The status slot's panels this state sits beside (`## 8. Player screen`): state 4 "caller's dot and name, "is calling SET!", a ring around the disabled SET! with the seconds inside" (for a forfeiter there is no SET!, so no SET! ring: the panel has no ring of its own, design system `_status_panel`); state 5 "a purple status panel (ring, "No Set called by Alex", n/m agreed in every layout)"; state 7 "The status slot shows a green panel, "Alex found a Set" and "+1" [...] in a Hide scores room no "+1"".

### The Forfeited tag (every other screen, and the forfeiter's own entry)

Under `## Forfeit`:

> **Everyone else's screens**: the forfeiter's scoreboard row, on the big screen and every player screen, keeps its place by score, greyed with a **Forfeited** tag in place of any Locked tag, during play and in the game over standings and the big screen's rail; the podium carries no tag. Nothing else announces it: no band panel and no sentence.

Under `## 8. Player screen`, Shared by all three during play:

> **Scoreboard**: every player in score order, ties in join order, each a dot, the name (truncated) and the score. In a Hide scores room the order is join order and each score the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's entry turns solid yellow and a locked-out player's is greyed with a red **Locked** tag, as on the big screen, and a forfeited player's greyed with the **Forfeited** tag (Forfeit). The player's own entry has a surface tint, as in the game over standings. Portrait fits 8 players in at most two rows.

Under `## 8. Player screen`, state 8 Game over:

> The standings list every player in the room, as many as "of N players" counts, one compact row each: rank, dot, name and score. [...] No ★, Locked tag or ready marks in the rows: the winner line carries the ★. A player who forfeited keeps the **Forfeited** tag on their row, ranked by their frozen score (Forfeit). Names truncate with an ellipsis. The player's own row is highlighted with a surface tint [...] and says "you" after the name, as the waiting roster does. [...] With 8 players, one per preset color, the screen keeps no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer. On a shorter screen the list scrolls inside itself, never the page.

Under `## 8. Big screen (/games/:code)`:

> **Scoreboard**: rows sorted by score, dot, name, big score. [...] The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag. A player who has forfeited keeps their row, ranked by their frozen score, greyed with a **Forfeited** tag in place of any Locked tag (Forfeit). With 8 players every row shows in full and nothing in the rail runs under the settings button at the top right (above), waiting, playing and ended alike, on laptops down to 1280×720 and 1366×768 as at 1280×800 and 1920×1080 [...]

> **Small windows**: [...] no page scroll [...] nothing overlaps; [...] a name that does not fit truncates with an ellipsis, as the rail's rows do [...]

A forfeiter's row can also be the claiming row only before the forfeit: a forfeit drops their own claim. Their row is never yellow after it.

## Design rules, quoted verbatim from docs/design-system.md

### Tokens (Shared: Themes (v6))

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
| Own scoreboard entry | `gray-800`, border `gray-500` | `gray-100`, border `gray-500` | |
| Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Muted ("Room CODE" in the player screen's top row, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |

> Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

| Panel | Dark | Light |
|---|---|---|
| Locked out | `red-950`, `red-600`, `red-200` text | `red-50`, `red-600`, `red-700` text |
| Big screen Locked pill | `red-500` 15%, `red-400` | `red-100`, `red-700` |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Locked label under SET! | `red-300` on `gray-800` | `red-700` on `gray-200` | 5.22:1 |

| Role | Dark | Light |
|---|---|---|
| Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Overlay behind the QR sheet | `gray-950` at 85% | `gray-950` at 45%; the sheet white with a `gray-300` top border |

### Usage rules

Shared: Rules added in v2:

> - SET! slot 128×128 in every layout, the button 104px (108px on computer). Ring states put a 128px ring around a 100px disabled `gray-800` button
> - Portrait keeps the status slot at 64px in every state, so the board never resizes on a state change

Shared: Rules added in v6:

> - Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
> - A panel with no border (big screen room tile and player pills, How to play panels, the QR tile) gets a 1px `gray-200` inset edge in light, as a `box-shadow`, so nothing resizes. Panels that already have a border keep it, recoloured
> - Light muted text (`gray-500`) sits only on the page or on white in light, never on `gray-100`. Dark muted: Shared: Rules added in v7
> - The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the top row with "Room CODE" (v24; was the "Room CODE" footer row); on the big screen at the top right in every layout (v25; was the bottom right, under the rail)

Shared: Rules added in v9:

> - A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground. Muted on a plain entry, as the big screen's locked row; secondary on the player's own entry, since muted never sits on `gray-800` (dark) or `gray-100` (light). Only the player's dot keeps the 45% fade

Shared: Rules added in v19:

> - The words carry the call: the band, the status slot and the Locked tag say whether it is a call, a find or a miss, so color is never the only sign. Yellow, green and red also differ in lightness (dark 13.2, 8.8 and 5.4:1 on the page)

Shared: Rules added in v24:

> - Portrait, during play: a 28px row under the color strip, above the scoreboard, holding only "Room CODE" and the settings button at its right end, 8px from the right edge. 6 + 28 + 84 (scoreboard) + 285 (board) + 24 (deck line) + 64 (status slot) + 176 (SET! and its pill) = 667 at 375×667 with 8 players and 18 cards, the footer's 28px paying for the row
> - Landscape: the row sits at the top of the right-hand column, so the board and the action column keep their height. Waiting: a 32px row at the top of the invite column, 10px above the invite, the button pulled 8px into the column's padding (32 + 10 + 303 = 345 of 345). Play: a 28px row at the top of the scores column, 8px above the rows (327 of 353, 26px spare), the deck line at the column's foot. Game over: a 32px row at the top of the standings column, 6px above the list (338 of 345, 7px spare); the left column's Room line goes
> - Computer, Waiting and Game over: at the right end of the 64px header (padding 0 32px 0 40px), "Room CODE" then the button, the header score after the name as in portrait; the body gains the footer's 32px. Computer, play: a 32px row across the top of the screen (padding 0 16px 0 24px), "Room CODE" and the button at its right end, `main`'s top padding from 24px to 12px. The row spans the screen, not the side column alone: over the side column only it would leave 546px for the column's 562px; spanning, the side column has 566px for 562px and the board 530px for the 468px it needs. The deck line stays under the board with nothing under it
> - The settings button: 40×28 with a 16px icon in portrait and landscape in every state; 40×32 with an 18px icon on computer in every state (play was 40×28). Radius 8, no border, icon in muted text; open, the raised fill with the icon in primary text (Components > Settings button)
> - The menu opens below the button, 8px under it, right-aligned to it, over the screen with no overlay: top 42px during play and 56px on Waiting and Game over in portrait (during play it runs 42px to 332px, so it no longer covers SET!, at 503px to 607px; Open questions), 50px and 56px in landscape (ending by 346px), 46px and 62px on computer

Shared: Rules added in v25:

> - Wide, playing and ended: the room tile sits beside the button, narrowed from 416px to 344px (416 − 56 − 16), the rail's height unchanged. At 1280×720 the tile's host line in light runs at 18px and truncates with an ellipsis at 344px
> - The pressed look (ticket 219): while a finger or the pointer is down on an enabled control, its fill steps one past hover, or past rest where hover has no fill (Components > Pressed look). Nothing moves or changes size: `active:scale-95` goes wherever it is used, the pressed fill in its place. A disabled control takes neither look. Plain text links keep their hover and focus looks only
> - The pending look (ticket 219): once the tapped control's request has been out 100 ms, the pressed fill holds, the label and icon go `color: transparent` and the spinner shows in their place, so the box keeps its size and the control its accessible name (Components > Pending look). The keyboard focus outline stays drawn with it. When it starts and ends is SPEC's (Tap feedback): the request's answer, the next page or the page back with its error, a redraw replacing the control, a failure giving it back at rest. Nothing shows a result early
> - Pressed only, no pending look: Submit (its own Submitted look and freeze stand), a card during your own claim, Copy link, Show QR, the QR sheet's Done (it closes the sheet with no request), and every choice: the landing's mode toggle and A bot choice, the settings menu's segments, the checkboxes, the settings button, the menu's close button, the join page's and the name and colors page's swatches. The settings button pressed takes its own open fill: the bordered button (pages and the big screen) dark `gray-800`, light `gray-100`; the player screen's borderless one dark `gray-800`, light `gray-200` (ticket 220, Components > Pressed look)

### Components

> - `players/controller/_scoreboard` (v2): the play scoreboard, every player in score order (v13: in join order in a Hide scores room, each score the hidden-score mark, 16px in the portrait chips and the landscape rows, 18px in the computer rows, in the entry's text color on every fill below; the "Scores hidden" note: Components > Scores hidden note). Portrait: chips, 4 per row, at most 2 rows, the Locked tag a red badge on the chip's top-right corner. Landscape and computer: one row per player, the Locked tag inline before the score. Own entry `gray-800` with a `gray-500` border; claiming entry solid `yellow-400` with `gray-950` text; locked entry (v9): the dot at 45% opacity, the name and score at full opacity in muted text on a plain entry (dark `muted` on `gray-900`, 4.65:1; light `gray-500` on white, 4.84:1) and in secondary text on the player's own entry (dark `gray-400` on `gray-800`, 5.77:1; light `gray-600` on `gray-100`, 6.88:1), in the chips and both row layouts; the red Locked tag unchanged. Never the whole entry faded (Shared: Rules added in v9)

> - `players/controller/_status_panel` (v2): one fixed slot above SET!, portrait 64px tall, landscape 144×104, computer 248×76. Variants:
>   - someone else claiming (v12): the caller's `tint` over the panel surface with a 2px `ring` border, the dot in the player's color, the name bold in `strong`, "is calling SET!" in `gray-300` dark and `gray-700` light; no ring of its own (Shared: Rules added in v12)
>   - No Set: `purple-950` with a `purple-500` border, ring, "No Set called by Alex", "n/m agreed"
>   - idle: empty, the slot keeps its size. Also empty while another player's wrong claim or time's up shows (v19): their picks' red border and their Locked row carry it
>   - Set found (v19): Components > Set found panel

> - `players/controller/_secondary_action`: the pill under SET!: No Set, or during a No Set countdown I agree, no Set (filled purple) or the waiting text (outlined purple). v4 variants:
>   - refusal pair, while the player may refuse: two equal pills side by side, There's a Set on the left (outlined, 2px `purple-400` border, no fill, white bold text), I agree, no Set on the right (filled `purple-700`, white text). The pair fills its column: portrait the status slot's width (351px at 375, 8px gap, 16px labels), landscape the 9rem column (two 69×44 pills, 6px gap, 13px labels on two lines), computer 248×46 (two 120px pills, 8px gap, 15px labels). SET! does not move. Once this board's refusal is used, the lone I agree, no Set sits as before (220×44 in portrait, centered)

> - `players/controller/_qr_sheet` (v2): overlay `gray-950` at 85%. Portrait: a bottom sheet. Landscape: a centered card, QR on the left, code and Done on the right. Computer: a centered 352px modal. QR on a white tile, 288px in portrait and computer, 300px in landscape, the code under it, Done in `blue-600`. v23: not on a computer window 720px tall and up, where the QR is on screen (`_invite`)

> - `players/controller/_standings` (v2): game over rows, each rank, dot, truncated name, "you" for the player, score. Own row `gray-800` with a `gray-600` border, other rows transparent. Rows 32px portrait, 34px landscape, 44px computer (computer list in a `gray-900` panel)

> - `games/_scoreboard`: big screen score rows, sorted by score. v13: in a Hide scores room (while waiting or playing) the rows run in join order, each score is the hidden-score mark (40px at 1920, 30px at 1280, in place of the 48px and 36px scores) and the "Players" heading line carries the "Scores hidden" note (Components > Hidden score, Scores hidden note; Shared: Rules added in v13)

> - Scoreboard, portrait: "PLAYERS" 11px, 0.1em, secondary on a 20px line, the "Scores hidden" note (12px, 14px mark) at its right in a Hide scores room; rows radius 8, padding 0 8, 6px gap, dot 10, name 14px on 18px semibold (16px at 36px rows), bot mark 14, the Locked tag 10px uppercase in the theme's Locked colors, the score 18px display bold (22px at 36px rows), the hidden-score mark 16. Claiming row solid `yellow-400` with `gray-950` text; a locked row in muted text with the dot at 45%. L1: "PLAYERS" 10px, the note 11px with a 12px mark; name 13px on 16px, score 16px display, hidden mark 14, dot 10

Pressed look:

> - Meaning fills, both themes: `blue-600` to `blue-700` (SET!, Submit, Join, Start a game, the form pages' primary button, the checked checkbox), `green-700` to `green-800` (I'm ready, Start game, Play again), `purple-700` to `purple-800` (No Set, I agree, no Set), `violet-600` to `violet-700` (First to 5), `red-600` to `red-700` (Delete account, one step past its `red-600` rest; ticket 220)
> - Gray buttons (Copy link, Show QR, the add-bot buttons, the level control's roster variant, Join with a room code): dark `gray-800` rest, `gray-700` hover, `gray-600` pressed, the border `gray-700` to `gray-500`; light `gray-100` rest, `gray-200` hover, `gray-300` pressed, the border `gray-300` to `gray-400`
> - No fill at rest, hover only changes the text (the settings button, the menu's close button, an unselected segment, an unchecked checkbox's box): the hover ladder's fill, dark `gray-800`, light `gray-200`, short of the selected or checked fill so a press never looks picked. The bordered settings button (landing, join page, How to play, big screen) takes its own open fill instead, dark `gray-800`, light `gray-100` (ticket 220)
> - Disabled controls and plain text links: none

Pending look:

> - The pressed fill holds; the label and icon go `color: transparent`, so the box keeps its size and the control its accessible name; the spinner shows centred in the box. The focus outline (`blue-500`, 2px, offset 2) stays drawn
> - Spinner: a three-quarter arc, its diameter the label's font size (the icon's size on an icon-only control), its stroke 1/8 of the diameter with a 2px minimum, round cap, one turn in 0.8 s linear, in the label's color
> - Reduced motion: a still three-dot glyph of the same size and color in the spinner's place

Shared: Rules added in v17, for the one destructive button so far:

> - The Delete account button on the confirm page is filled `red-600` with white text (4.83:1, the same in both themes), the one red button in the app: it is the first action that destroys something for good and cannot be undone, red already means something you lose, it is what players expect on a button that deletes, and the primary blue would read as the page's ordinary go-ahead beside the calm Keep my account link. It stays the one filled button on its page. This adds a meaning to red, "Delete account, the one destructive action", decided by the owner on 2026-12-09 (ticket 129); SPEC §10's red row takes it at triage, and the quote in Shared: Visual rules follows SPEC

If the confirm's Forfeit button takes red, that changes this rule: record it under New or changed rules, and as a pending decision for the owner.

### Screens

Player screen, during play:

> - Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill
> - Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column
> - Computer: the board on the left; a 248px side column with the scoreboard stacked above the status panel, SET! and its pill
> - Portrait tray (v5): a 128px row of three 72×101 slots, 14px apart, above the 44px pill slot holding Submit, 4px between, 176px in all, the height SET! and its pill take, so nothing else moves. [...]
> - Read-only boards (someone else claiming, No Set, locked out) are not dimmed

Player screen, Game over:

> - Landscape: rank, winner line and Play again in a 250px left column, the standings on the right
> - Computer: a 360px left column, the standings in a `gray-900` panel on the right
> - The standings scroll inside themselves when they do not fit; the page never does

> Portrait: "Room CODE" and the settings button at the right end of the header, the score after the name; the 28px footer goes, so the slack at 375×667 is 33px (was 5px). Landscape: a 32px row at the top of the standings column, 6px above the list, 338 of 345px, 7px spare; the left column loses the 30px of its Room line (2 + 28). Computer: at the right end of the 64px header; the body gains the footer's 32px.

Big screen:

> - Settings button at the top right (v25, ticket 215; Shared: Rules added in v25): boards `cog-big-wait720-dark`, `cog-big-play720-light`, `cog-small-wait-p-dark`, `cog-small-play-l-light`. The fit tables here hold with it, the portrait footer's 44px or 56px now the top row; in landscape playing and ended the right column is 44px shorter on L1 (640×360 282 of 336, 667×375 298 of 351, 844×390 298 of 366) and 64px on L2 and L3; waiting unchanged

## Where to start each board

Start from the newest board of each screen; the built code is the truth for every part this brief does not touch:

- Portrait play: `top-play-p8-dark` (draw it with the settings menu closed); the Set found panel from `result-p8-found-dark`; someone else claiming from `claim-p8-dark`
- Landscape play: `top-play-l-light`
- Computer play: `top-play-c-dark`
- Game over standings: `top-over-p-dark`, `top-over-l-light`, `top-over-c-dark`
- Big screen: `cog-big-play720-light` (wide), `cog-small-play-l-light` (L1)
- Pressed and pending looks: `tap-sheet-dark`, `tap-sheet-light`

## Boundaries

- Change no existing board unless this brief names it. It names none to change: every board here is new. The boards marked `exploring` in the handoff doc (`rank-big-ended-light`, `rank-small-ended-p-dark`, `seg-menu-p-dark`, `seg-landing-d-dark`, `cb-palette-sheet`, `cb-play-p8-light`) are not to be touched or copied from
- For a built screen, the redrawn board is the truth; here no board is redrawn, so the code is the truth for every part of these screens outside the Forfeit control, the confirm, the Forfeited state and the Forfeited tag
- The forfeit announcement to the other players (a band panel or a sentence) is not in this round: SPEC says "Nothing else announces it". Draw none
- SET!, the pill slot and the board never move; no page scroll at 375×667, 667×375 and 1024×640 with 8 players and 18 cards, in every state, the confirm open included; the big screen rail keeps every row in full at 1280×720 with 8 players
- Record every size, color and place you choose for the four new things under the return's headings, with the ratios of any new text and tag colors on each fill they sit on, both themes

## The return

At the end of the work, write the return in exactly this format, `None` under any heading with nothing in it, beginning with the `Design return` line. No command such as `/request` or `/design-entry` before it: a pasted command does not run.

```
Design return for tickets 241.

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
