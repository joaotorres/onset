Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v14, 2026-12-03.

# Design brief: ticket 123

## Context

Onset is a real-time multiplayer web version of the card game Set. Each player plays on their own player screen, a phone or a computer, and an optional big screen (a TV or laptop) shows the room to the whole table. Every page comes in two themes, Dark and Light, picked per browser in the settings menu, and the cards come in two palettes, Classic (red, green, purple) and Color-blind (blue, orange, magenta, with a color mark), picked per browser too. A light screen changes colors only: every element, size and position is the dark screen's (Shared: Rules added in v6).

Glossary terms these screens show:

- **Player screen** and **Big screen**: "One player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote." and "An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player."
- **Room**: "One game, identified by its six-character room code, from waiting through play to the end."
- **Host**: "The browser that created a room, marked by its `host_game` cookie. Not a player: it gets the big screen's Start game and Play again and adds and removes bots, and every host action checks the cookie. The player who joins from that browser is recorded only so their player screen shows the add-bot control; it grants them nothing else."
- **Ready vote**: "The vote each person casts to start a room (I'm ready), or to play again once it has ended (Play again). A bot casts none: it counts as voted to start from the moment it joins, so the room starts once every person has voted, and Play again waits on the active players only, which a bot never is."
- **Standings**: "Every player in a room ranked by score, ties sharing a rank."

Ticket 123 adds one thing to the two game over screens, the big screen's Ended state and every player screen's Game over: a way out besides Play again. Today the only action on either screen is Play again. The new action is a plain text link, **Back to the main screen**, that goes to the landing page (`/`), in the same tab, with no confirmation and nothing changed in the room. It is quieter than Play again, so Play again stays the screen's one primary action, and it sits under Play again. The product has no screen called "the main screen": the words are the user's own, and the main screen is the landing.

## What to design

Five boards, one per screen and layout. Each is self-contained (imports no themed component, as the "11 · Bots" to "15 · Deck levels" boards are), so no existing board changes. They are added in a new row under a new title note, "16 · Leaving after the game (ticket 123)", below the "15 · Deck levels" row. That row's tallest board is 1080px tall at y 55658 and ends at y 56738, so put the title note at x 0, y 57218, in the same `title1` kind, and the boards at y 57498, 80px apart left to right starting at x 0, a board with a callout as wide as the callout makes it. Add the note and the boards to `project/canvas.json` (`notes`, `boards` and `order`). Read each starting board first and start from it, then draw the changes. The starting boards are the closest drawn look, not the truth: the built screens are described under Spec facts and Built screens below, and where a starting board and those differ, the design system and the built description win.

The new part, drawn once and reused: **the Back to the main screen link**. SPEC leaves its look and exact place to you: a text link quieter than Play again; the words are fixed ("Back to the main screen", no arrow unless you give a reason); it never moves Play again; it fits each screen's fit and no-scroll rule below. Decide and say in the return: its size, weight and color on each screen in both themes with the contrast ratios (text 4.5:1 at least on the surface it sits on), its tap target on the player screen (the design system uses 44px for touch targets on links, and at least 24px for the smallest controls), whether it carries an icon or arrow, and its hover (only where the device hovers) and keyboard focus looks (the focus outline of the design system). Two links of the design system are the nearest existing text links to read: the join page's "Use this screen as the big screen instead" (a `blue-300` text link under Join) and the waiting invite's "Show on a big screen →" (a text link, quoted below); you may reuse their color role or choose a quieter one, and say which and why.

The boards, themes alternating so both show every change. A board's state is given: draw exactly it.

1. `back-big-ended-1920-dark`: Big screen, Ended, 1920×1080, dark, Classic cards. Start from `d-big-ended` (dark, ended, podium). A sole winner ("Alex wins"), a podium of three (ranks 1, 2, 3, bars in the players' colors with white rank labels, the ★ over the winner only), 5 players in the rail, the **Play again** button (`green-700`) and the link under it. The board is 3020px wide: the 1920×1080 frame, then a callout beside it (outside the frame, as `hide-big-correct-dark` does) of the link at rest, hovered and keyboard-focused in both themes, with the contrast ratios. A big screen never has a touch target to size; it is read at 2 m and clicked with a mouse or a remote.
2. `back-big-ended-720-light`: Big screen, Ended, 1280×720, light, Classic cards. The tightest fit: 8 players (the rail's 8 rows), the winner's name 20 characters long and wide enough to wrap the headline to a second line ("The winner's name is never cut: a long one wraps the headline to a second line, and the play area still fits", SPEC §8 Big screen, Fit). If no 20-character name wraps the headline at 1280px wide, draw the widest that does not wrap and say so under Open questions. Start from `l-big-ended` (light, 1920×1080) with the sizes of the windows under 768px tall below. Play again and the link must both stay inside the play area, above the 9rem announcement band's space. See Built screens for the sizes and for the arithmetic, which is mine and not the truth: your board is the check. If the link does not fit at these sizes, say which sizes step down (the code chooses sizes by the window's height) and by how much, and draw it so.
3. `back-over-p-dark`: Player screen, Game over, portrait, 375×667, dark. 8 players, one per preset color, ranks 1, 2, 3, 3, 5, 6, 7, 8; the viewer is 2nd ("2nd", "of 8 players · 7 points", "★ Alex wins with 9"). Before voting: the green **Play again** button, the link under it, then the "Room CODE" footer with the settings button as built. Start from `s-gameover-p-dark`. The hardest fit of the three player layouts: the screen keeps no page scroll with 8 players at 375×667, and its standings list scrolls inside itself only on a shorter screen. Say whether all 8 standings rows (32px each, 4px apart) still show with no inner scroll once the link is added, with the arithmetic; if they do not, say what you would give up and draw that, or say it is an open question.
4. `back-over-l-light`: Player screen, Game over, landscape, 667×375, light. 8 players, the viewer 2nd, **voted**: "Ready ✓ · waiting for 2 more" in place of Play again, the link under it, then the Room line with the settings button. Start from `l-gameover-l` with the voted state of `gameover-l-voted`. The left column is 250px (header, rank, winner line, Play again or the voted line); the standings take the right. The link belongs in the left column under Play again, above the Room line.
5. `back-over-c-dark`: Player screen, Game over, computer, 1024×640, dark. 8 players, the viewer 2nd, before voting. Start from `gameover-c-second`. The left column is 360px, the standings are a `gray-900` panel on the right. The link sits under Play again in the left column; the settings button stays in the 32px footer (design system, Settings button placement). Nothing in the column moves except what the link needs.

Voted and not voted have the same height on every player layout (the voted line and Play again are the same 56px, 50px landscape, 60px computer box), so the board of one state shows the fit of both. Draw the link under both the button and the voted line: boards 3 and 5 draw the button, board 4 draws the voted line.

Not drawn, derived from these: the big screen at 1280×800, 1366×768 and 1440×900 (say whether the link fits at each, in a line each), a tie ("It's a tie", "Tied for first at 9"), a bot winning (the bot mark in the headline, winner line and podium, as `bot-big-ended-dark` and `bot-gameover-p-light` draw them), the Color-blind cards, and every theme and palette combination not named. A big screen opened in a browser that is not the host's draws the same Ended state (see Built screens). No Favicon board: the app already has a favicon.

## Built screens

The five boards are drawn from the code as it renders today, with the starting boards for look. The starting boards are older than the code in parts this ticket does not touch (the Ended state's fit sizes, tickets 72 and 73; the end of the game, ticket 108; Hide scores, 109; Deck levels, 110: none changes what these screens show except as noted here), so where a starting board and these facts differ, these win.

**Big screen, Ended (code).** The play area is one centred column (everything vertically centred in it): the line "Game over" (24px uppercase, 0.3em tracking, secondary text; 20px under 900px tall), 12px under it the headline in display type, extra bold, one line "Alex wins" or "It's a tie" (96px at 1080px tall and up, 72px under 1080, 60px under 1010, 48px under 900); then the podium (48px above it at 1080px tall and up, 32px under 1080, 16px under 900) in 2-1-3 order: three columns 224px wide, 24px apart, each the ★ (only over the winner: 60px at 1080, 48px under 1080, 30px under 900), the name (36px bold for 1st, 30px semibold for 2nd and 3rd; 30px and 24px under 900px tall), "N pts" (24px secondary; 20px under 900), 12px (8px under 900) above the bar in the player's color at 85% with the white rank label in display type; bar heights, by the window's height (1080 and up, under 1080, under 1010, under 900, under 768): 1st 224, 176, 144, 112, 96px; 2nd 144, 112, 96, 80, 64px; 3rd 96, 80, 64, 56, 48px. Then the **Play again** form, 56px above the button at 1080 and up (40px under 1080, 20px under 900): a green (`green-700`) rounded button, 80px tall (56px under 900), 56px side padding, 30px display bold white. The right rail (26rem) holds the room tile and the Players scoreboard; the settings button is 56×56 at the bottom right, 40px in from both edges, under the rail.

The play area is the window's height less 248px (two 40px paddings, a 24px gap and the 9rem announcement band, which keeps its room in every state). My arithmetic from those sizes, with a one-line headline: at 1920×1080, 700px of 832px used, so 132px spare; at 1280×720, 386px of 472px, 86px spare, and with a two-line headline 434px of 472px, 38px spare. The link and its gap come out of that spare. At 1280×720 with a wrapped headline it is the tight case.

**Big screen in a non-host browser.** The built Ended state draws Play again on every big screen; the server refuses a press from a browser without the room's `host_game` cookie (403, SPEC §5). So one Ended board stands for every big screen and the link's place does not depend on the host. (SPEC's "though not the Play again it sits under" is about who may use Play again, not about what is drawn.)

**Player screen, Game over (code).** Header first (dot, name and the player's real score; portrait draws its header above this body, landscape and computer inside the left column), then a grid. Portrait stacks: "Game over" label (12px uppercase), the rank (64px display, extra bold), "of N players · P points" (15px secondary), the winner line (17px semibold, "★ Alex wins with 9", "★ You win with 9", "★ Tied for first at 9"), the standings list in the middle taking the free height and scrolling inside itself, then Play again at the foot (56px tall, full width, radius 16, `green-700`, 22px display bold; once voted the same box holds "Ready ✓ · waiting for n more" in outlined `green-700` text on a 12% tint with `green-300` text, light `green-50` and `green-800`). Landscape: a 250px left column (header, "Game over", the rank at 60px, the line, the winner line, then Play again 50px tall in a second row), the standings on the right spanning both rows, 20px between. Computer: a 360px left column, 48px gap, the standings in a `gray-900` panel on the right; the left column is centred vertically as a group (rank 120px, "of N players · P points" 18px, the winner line 22px, then Play again 60px tall with 28px above it); the standings rows are 44px. Standings rows: 32px portrait, 34px landscape, 44px computer, each rank, dot, name, "you", score; the viewer's row tinted. Under 8 players the whole screen has no page scroll.

**Hide scores and Deck levels.** A Hide scores room shows its real scores on both game over screens (the final standings are the reveal), and neither screen shows a deck line (SPEC, Deck levels: "The waiting and game over screens show no deck line, as before."). Neither option changes these boards.

## Spec facts, per screen

Quoted from SPEC.md, each with its heading.

### Leaving after the game (the whole section, `## Leaving after the game`)

> Once a room has ended, its game over screens offer a way out besides Play again: a link back to the main screen. The product has no screen of that name, so the words are the user's, and the main screen is the landing (`/`, §8 Landing).
>
> - **Where**: the big screen's Ended state (§8 Big screen, Ended) and every player screen's Game over (§8 Player screen, state 8), under Play again. Whoever finishes a game, on a phone or at the TV, has the same need. Shown to anyone: leaving needs no host check, so a big screen without the `host_game` cookie shows it too, though not the Play again it sits under.
> - **What it is**: a plain link, **Back to the main screen**, to `/`. A text link, quieter than Play again so Play again stays the screen's one primary action; its look and exact place come from the design pass, within the Ended state's Fit rules (§8 Big screen, Fit) and the player screen's no-scroll rules (§8 Player screen, state 8), and it never moves Play again.
> - **What it does to the room**: nothing. It is a link and sends no request to the server, so no route, no rate limit and no host rule are added (§5). A player who leaves stays a member of the room: they stay in the standings, and the host browser keeps its `host_game` cookie. The room does not wait for them: Play again counts only active players, those seen in the last 30 seconds (§8 Player screen, state 8), so a player who has gone stops holding the vote after 30 seconds. A "Leave room" action that removes a player from the room is not part of this.
> - **How it opens**: in the same tab, with no confirmation, since the game is over and nothing is lost. This matches **Use this screen as the big screen instead** (§8 Join page), which also opens in the same tab. Opening a new tab would keep a finished room open behind it for no use.
> - **Telemetry**: `main_screen_opened` (§17, Custom events), with `screen` saying which game over screen it was on.

### Big screen (`## 8. Big screen (`/games/:code`)`)

> Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide. Two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. [...]

> - **Ended**: "Game over", then "Alex wins" or "It's a tie". Podium in 2-1-3 order; bars carry the real rank, so a tie reads #1 #1, and only a sole winner gets the ★. **Play again**, which restarts the room at once whatever the player screens have voted. Under it the **Back to the main screen** link (Leaving after the game), shown on every big screen, the host's or not.

> - **Fit**: with up to 8 players, their names up to the 20 characters a name may have (§4), the play area keeps everything inside its own box, under the top padding and above the announcement band, waiting and ended alike, on every window from 1280×720 up (1280×720, 1366×768, 1280×800, 1440×900 and 1280×1024 among them, as at 1920×1080), at every height between those too. On a shorter window [...] once ended "Game over", the headline, the podium and **Play again**, shrink with the window's height, the code choosing the sizes; [...] The winner's name is never cut: a long one wraps the headline to a second line, and the play area still fits. At 1920×1080 every size is as built for names of up to 10 characters. History: until ticket 72 the play area kept its 1080 sizes at every height, so with 8 players the waiting hero's top ran off the window at 1280×800 and shorter, as did the ended screen's "Game over" under about 950px tall; [...]

> - **Scoreboard**: [...] With 8 players every row shows in full and the rail ends above the settings button (Settings menu below), waiting, playing and ended alike, on laptops down to 1280×720 and 1366×768 as at 1280×800 and 1920×1080: on a screen under 1000px tall the rows and the rail's spacing shrink, [...]

### Player screen (`## 8. Player screen (`/games/:code/controller`)`)

> Full height, no page scroll. A strip of the player's color across the top, "Room CODE" footer. The player screen stands alone (§1): in every playing state it shows the board, the scoreboard and the deck line (the count, or the level in a Deck levels room), so a room needs no big screen. Waiting and game over keep a header with dot, name and score, since their bodies already list every player. [...] Three layouts, chosen by the viewport alone, whatever the input:
>
> - **Portrait** (narrower than tall, under 1024px wide): [...]
> - **Landscape** (wider than tall, under 1024px wide): three columns, [...]
> - **Computer** (1024px wide and up, Tailwind `lg:`): [...]

> 8. **Game over**: the player's rank ("2nd"), "of N players · P points", the winner line ("★ Alex wins with 9", "★ You win with 9" when the player is the sole winner, or "★ Tied for first at 9"), the standings, then a green **Play again** button, the ready vote (§5 `POST /games/:code/ready`). Once voted: "Ready ✓ · waiting for n more", n being the active players who have not voted. Under Play again, whether or not the player has voted, the **Back to the main screen** link (Leaving after the game). The room restarts with the same mode, fresh deck and zero scores once every active player has voted, straight into play. Accepted risk: active means seen in the last 30s and only a player's own requests refresh it, so after 30s on this screen the first tap may restart the room alone.
>
> The standings list every player in the room, as many as "of N players" counts, one compact row each: rank, dot, name and score. Rows run by score, ties in join order, and tied players share a rank ("1, 1, 3"), as on the big screen podium. No ★, Locked tag or ready marks in the rows: the winner line carries the ★. Names truncate with an ellipsis. The player's own row is highlighted with a surface tint, not a color from the §10 meaning table, and says "you" after the name, as the waiting roster does. The rank is the shared one on a tie, a plain ordinal ("1st", never "=1st"): the winner line and the standings already say who tied. Portrait stacks everything; landscape and computer put the rank, the winner line and Play again in a left column and the standings on the right. With 8 players, one per preset color, the screen keeps no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer. On a shorter screen the list scrolls inside itself, never the page.

### Round flow (`### Round flow`, `## Shared: 2. Game Rules`)

> 6. **Game end**: the game ends **once the deck is empty**, in the same update that deals its last cards [...] In quick mode the game ends when a player reaches 5 points (`Game::QUICK_WIN_SCORE`). The big screen shows the podium and a "Play again" button that restarts the room at once. Each player screen shows **Play again** as a ready vote: the room restarts once every active player has voted (§8, Player screen, Game over).

### Routes (`## Shared: 5. Routes`)

> | POST | `/games/:code/restart` | Play again from the big screen (host, `host_game`, `403` otherwise): reset deck, clear scores and votes, status `playing`, at once. Ignored, still `204`, unless the room has ended: a tap that lands while the room is waiting or playing changes nothing |

The link adds no route (Leaving after the game).

### Join page (`## 8. Join page (`/games/:code/players/join`)`), the precedent link

> In the browser that created the room (its `host_game` cookie matches), a **Use this screen as the big screen instead** text link sits under Join and opens the room's big screen `/games/:code` in the same tab; other browsers do not show it.

### Settings menu (`## 8. Settings menu`)

> **Opening it**: a settings button with the accessible name "Settings", always in the same place on a screen. [...] It never moves SET!, the pill slot or the board, and it keeps the player screen's and the big screen's no-page-scroll rules (§8, Player screen; §10 Component)

### Hide scores, Deck levels (`## Hide scores`, `## Deck levels`)

> **When points show**: `Game#scores_visible?` (§4): the option is off, or the room has `ended`. [...] the broadcast that ends the room shows them all at once, in the final standings as in every room: the big screen's podium and rail and the player screen's header, winner line and standings (§8).

> **When the level changes**: with the broadcast that deals the cards that cross a cut-off, as the count changes with any deal. The waiting and game over screens show no deck line, as before.

### Telemetry (`## Shared: 17. Telemetry`, Custom events), for completeness, no design

> | `main_screen_opened` | `screen`: `big_screen` or `player`, the game over screen it was tapped on | The **Back to the main screen** link (Leaving after the game), on the tap, sent with `{ beacon: true }` since the page navigates away |

### Colors and contrast (`## Shared: 10. Cards and visual system`, Visual system)

> - **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike (the "Room CODE" footer, the big screen's empty band text, "No one yet" and a locked player's entry on its scoreboard, the "/N" of a No Set vote count, the join page's hint under the colors, the tray slot numbers), and the placeholders in form fields, as the white-on-color rules in the meaning table below are. The labels of disabled controls are exempt, as WCAG makes them, and keep the disabled looks `docs/design-system.md` gives

> | green | ready, correct, start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

## Design rules, quoted verbatim from docs/design-system.md v14

### Shared: Themes (v6), the roles these screens use

> Surfaces and borders
>
> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
> | Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
> | Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
> | Own scoreboard entry | `gray-800`, border `gray-500` | `gray-100`, border `gray-500` | |
> | Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |

> Text
>
> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
> | Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
> | Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
> | Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
> | Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |

> Dark text ladder on `gray-950` (v7): primary 19.27:1, values 16.25:1, body 13.66:1, secondary 7.93:1 (6.99:1 on `gray-900`), muted 5.28:1. Muted stays a step apart from secondary rather than merging into `gray-400`, so the footer, the empty band, "No one yet" and a locked player's row stay quieter than labels and the deck line, and dark keeps the five steps light has.

> Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

> Meaning colors as tinted panels. Light: the 50 tint, a 600 border or ring, text in 700 or 800. [...]
>
> | Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |

> Meaning colors as text
>
> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Green (✓, all the same, Right: +1) | `green-400` | `green-700` | 4.80:1 |
> | Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |
> | Podium ★ | `yellow-400` | `yellow-700` | 4.70:1 |

> Disabled, rings, outlines and the rest
>
> | Role | Dark | Light |
> |---|---|---|
> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
> | Card wrapper edge | none | `0 0 0 1px #D1D5DB, 0 1px 3px rgba(3, 7, 18, 0.12)` |

> Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

### Shared: Rules (excerpts)

> - White text on green uses `green-700` (`#15803D`); `green-600` is about 3.3:1. I'm ready and Play again on the player screen (v2)
> - A panel with no border (big screen room tile and player pills, How to play panels, the QR tile) gets a 1px `gray-200` inset edge in light, as a `box-shadow`, so nothing resizes. Panels that already have a border keep it, recoloured (v6)
> - The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the "Room CODE" footer row (v6)
> - A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground. [...] (v9)
> - The remove control's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), so a tap on a phone leaves no stuck hover look (v10)

### Components (excerpts)

> - Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:
>   - Pages (landing, join page, How to play) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon
>   - Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height

> - `players/controller/_header` (v2): header with dot, name and score, on Waiting and Game over. [...] Game over shows the real score

> - `players/controller/_standings` (v2): game over rows, each rank, dot, truncated name, "you" for the player, score. Own row `gray-800` with a `gray-600` border, other rows transparent. Rows 32px portrait, 34px landscape, 44px computer (computer list in a `gray-900` panel)

> - `players/controller/_invite` (v2): the room code in display type, "or open onset.joaotorr.es and enter the code" (`join_host`), the link button (Copy link, Copied ✓, Couldn't copy, Share link), a Show QR button and the "Show on a big screen →" text link

> - Bot mark (v8), sizes at the game over places: Big screen ended headline: 72px between the name and "wins", in secondary text (the headline stays primary); Big screen podium: 30px under the first place's 36px name, 26px under the 30px names; Winner line: 16px, "★ Hard bot [mark] wins with 9"; Standings rows: 14px portrait and landscape, 16px computer

### Screens (excerpts)

> Drawn for v2. Sizes are the boards': portrait 375×667, landscape 667×375, computer 1024×640, landing desktop 1280×800. v6 adds a light board of each screen beside the dark ones, Classic cards unless the board says Color-blind, and the settings button on every screen [...]

> Settings button placement (tickets 40, 41)
>
> - Player screen, portrait: in the "Room CODE" footer, 8px from the right edge, in every state; the menu opens 8px from the right and 46px from the bottom
> - Player screen, landscape: play, on the Room line at the foot of the scores column (that line becomes a 28px row); Waiting, on the Room line under the invite; Game over, on the Room line under Play again
> - Player screen, computer: play, at the right end of the Room footer under the deck line, on the board column's right edge; the menu opens with its right edge there, 46px from the bottom. Waiting and Game over: 40px from the right of the 32px footer; the menu opens 40px from the right and 48px from the bottom
> - Big screen: 56×56, bottom-right, 40px in from both edges, under the rail; the menu opens 40px from the right and 108px from the bottom

> Join page (ticket 08): Join at the bottom (`blue-600`, 56px). For the creating browser, "Use this screen as the big screen instead" under it as a `blue-300` text link

> Big screen (tickets 21, 40, 47, 48, 73): Drawn in light for every state (`l-big-*`, `BigScreenTh`), and in dark for waiting and ended (`d-big-waiting4`, `d-big-waiting1`, `d-big-ended`), which had no dark board before v6. The room tile, the player pills and the QR tile get the light inset edge; band panels follow the light tinted panel rows; the podium ★ is `yellow-700` in light. [...] `bot-big-ended-dark` (a bot wins, a bot on the podium)

> Player screen, Game over (ticket 07)
>
> - Header, the rank in display type (64px portrait, 60px landscape, 120px computer), "of N players · P points" in `gray-400`, the winner line, the standings, Play again (`green-700`) or "Ready ✓ · waiting for n more" as on Waiting
> - Landscape: rank, winner line and Play again in a 250px left column, the standings on the right
> - Computer: a 360px left column, the standings in a `gray-900` panel on the right
> - The standings scroll inside themselves when they do not fit; the page never does
> - A bot wins (v8, `bot-gameover-p-light`): "★ Hard bot [mark] wins with 9", 8 standings rows with 3 bots, ranks 1, 2, 3, 3, 5, 6, 7, 8

### Open questions of the design system that name these screens

> - Answered by triage 07 in SPEC §8 Player screen > 8. Game over: a tied rank stays a plain "1st", and the winner line reads "★ You win with 7" when the viewer wins, as the code already does. Redraw the -win boards to match in the next brief that touches game over

> - Answered by triage 73 in SPEC §8 Big screen, Fit: the fit holds at every height from 720px, between the named windows too [...]

### Changed since the boards

The design system and the handed-off version are both v14: no changelog entry follows the handoff. The starting boards differ in age, though, and these entries changed what the older ones draw; apply them to the boards of this brief:

> - v8, 2026-11-20: ticket 47, bots: the bot mark after a bot's name in every place a player's name shows, at each place's size and color (Components > Bot mark, Shared: Rules added in v8); [...]
> - v9, 2026-11-24: ticket 76, a small visual fix, not from a design pass: a locked entry on the player screen's play scoreboard keeps its name and score at full opacity in muted text, secondary on the player's own entry, so both read at 4.5:1 or more in both themes; only the dot stays faded (Components > players/controller/_scoreboard, Shared: Rules added in v9).
> - v11, 2026-12-02: ticket 108, parts removed, nothing added: the game ends as the deck empties, so the Deck is empty pills (the big screen's row in the meaning fills, the player screen's deck line), the End game vote in `players/controller/_secondary_action` and the orange meaning row with `orange-700` in the meaning fills are gone (Shared: Rules, Components, Screens > Player screen).

(In practice for these boards: a starting board that draws an End game control draws something the game no longer has; the game over screens have none. The older game over boards show the viewer "Ada" in places with the Color-blind cards: draw Classic cards where cards show, and no cards show on these screens.)

## Boundaries

- Change no existing board. The five boards are new, in a new row under a new title note, "16 · Leaving after the game (ticket 123)". Add them and the note to `project/canvas.json`; read the file again right before publishing it, and publish it only because boards and a note are added.
- The built screens are the code's. Where this brief or a starting board and the built screen differ in a part ticket 123 does not touch, the built screen wins. The boards for the screens 123 touches (`d-big-ended`, `l-big-ended`, `bot-big-ended-dark`, `GameOver`, `s-gameover-p-dark`, `gameover-*`, `l-gameover-*`, `bot-gameover-p-light`) are not redrawn: each new board is a new state of the screen beside them. The handoff doc marks `bot-big-ended-dark` and `bot-gameover-p-light` `exploring`: they stay as they are.
- Draw no behaviour the spec does not state. The link goes to `/`, in the same tab, with no confirmation, no request to the server and no change to the room; there is no "Leave room", no dialog, no second link, no new tab, and the link is shown to everyone. A decision a user would notice working differently goes under Decisions the spec does not cover and Open questions, never into a board silently.
- Draw nothing that moves or demotes Play again: it stays the screen's one primary action, with the same size and place it has today. The link never moves it.
- Draw no settings menu change, no new meaning color or palette value if the existing ones will do. If the link needs a new token, say so under New tokens.
- Each board keeps its screen's rules: the big screen's Fit (nothing outside the play area, from 1280×720 up), the player screen's no page scroll with 8 players at 375×667, 667×375 and 1024×640.

## The return

When the boards are drawn, finish with the return, in this exact format. Write `None` under a heading with nothing in it. Begin it with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

```
Design return for tickets 123.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Say, in the return: the link's size, weight and color on the big screen and on each player layout, in both themes, with the contrast ratios; its tap target on the player screen; its hover and keyboard focus looks; where it sits relative to Play again (and to the voted line) on each of the five boards and the gap between them; what it costs each screen's fit, with the arithmetic: the big screen's Ended state at 1920×1080 and at 1280×720 with a wrapped headline (what steps down, if anything, and by how much), and the portrait, landscape and computer Game over with 8 players (whether all 8 standings rows still show without an inner scroll in portrait at 375×667); the answers to the questions under Not drawn (the big screen at 1280×800, 1366×768 and 1440×900); and whether you drew any arrow or icon on the link and why.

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
