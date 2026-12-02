Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v11, 2026-12-02.

# Design brief: tickets 104 and 105

## Context

Onset is a real-time multiplayer web version of the card game Set. Each player plays on their own player screen, a phone or a computer, and an optional big screen (a TV or laptop) shows the room to the whole table. Every page comes in two themes, Dark and Light, picked per browser in the settings menu, and the cards come in two palettes, Classic (red, green, purple) and Color-blind (blue, orange, magenta, with a color mark), picked per browser too. A light screen changes colors only: every element, size and position is the dark screen's (Shared: Rules added in v6).

Glossary terms these screens show:

- **Claim**: "A player's call of SET!, which gives them the sole right to pick three cards and submit them before the claim window closes. Only the room's current claim is ever judged: if it is never submitted, it is judged on its picks when the window closes."
- **Board**: "The face-up cards in play, 12 to 18 of them."
- **Bot**: "A player Onset plays itself, added (and removed) by the host while the room is waiting, at Easy, Medium or Hard. It only claims Sets, after a delay its level sets, and never votes."
- **Player screen** and **Big screen**: "One player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote." and "An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player."

Two tickets, drawn together because both change what the room sees while one player's claim runs, on the same two screens:

- **104: show a player's picks in real time, in their color.** While a claim runs, the cards the claimer has picked wear a ring in the claimer's player color on the big screen and on every other player's screen, from the first pick until the claim resolves. The claimer's own screen does not change.
- **105: the SET! call announcement takes the caller's color.** The big screen's Claiming band and the other players' status panel and the ring around their disabled SET! are drawn in the caller's player color instead of yellow. The scoreboards keep solid yellow for the claiming row and the caller's own "Your SET!" bar stays yellow.

The player colors are the 8 presets, `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`: a red, a green, a light yellow, a purple, a teal, a pink, a cyan and a light green. They must read on both themes and both card palettes. A bot is a player with a color like any other.

## What to design

Six boards, no more. Each is self-contained (imports no themed component, as the "11 · Bots" and "12 · Bots" boards are, so no existing board changes) and is added in a new row under a new title note, "13 · Claiming · picks and caller color (tickets 104, 105)", below the "12 · Bots" row. Read the existing boards listed under Boundaries first and start from them, then draw the changes. The two screens, each at its widths from the design system's screen anatomy: big screen 1920×1080; player screen portrait 375×667, landscape 667×375, computer 1024×640; one board of each layout, themes alternating so both show every change.

Big screen, the Claiming state (the play area with the card grid and the deck line, the announcement band, the rail with the Players scoreboard and the room tile, the settings button), as `l-big-claiming` and `bot-big-claiming-light` draw it, with the new rings and the new band:

1. **`claim-big-dark`, 1920×1080, dark, Classic cards.** A person calls: "Alex is calling SET!", Alex's player color `#9B59B6` (purple, the one near the Classic purple cards and the purple No Set meaning). 12 cards on the board, 5 players on the rail, Alex's row solid yellow. Alex has picked 2 cards: both wear a ring in `#9B59B6`. The countdown ring and seconds in the caller's color, some seconds in.
2. **`claim-big-bot-light`, 1920×1080, light, Color-blind cards.** A bot calls: "Hard bot [bot mark] is calling SET!", the bot's color `#F1C40F` (the light yellow, the hardest color on a light tint and next to the yellow row). The bot's three cards all wear the ring at once, from the start of its 2 seconds. 15 cards on the board, the bot's rail row solid yellow with the bot mark. Orange and magenta cards are among the picks, so the ring is seen next to the Color-blind orange.

Player screen, someone else claiming (state 4): the scoreboard with the caller's chip or row solid yellow, the board with the caller's rings, the deck line, the status panel "Alex is calling SET!", the disabled SET! with its ring, the disabled No Set, the "Room CODE" footer and settings button as built. 8 players and 18 cards, the largest board:

3. **`claim-p8-dark`, 375×667, dark, portrait, Classic cards.** The caller's color `#1ABC9C` (teal), 3 picks. One of the three picked cards is also one the last replace dealt, so it carries the green arrival outline too (the outline holds for 3 seconds after a correct Set, and a new claim can start inside them): show how the two marks sit on one card.
4. **`claim-l-light`, 667×375, light, landscape, Classic cards.** The caller's color `#2ECC71` (green, near the green meaning and the Classic green cards), 1 pick (the first, as a claim begins).
5. **`claim-c-dark`, 1024×640, dark, computer, Color-blind cards.** The caller's color `#00BCD4` (cyan, near the Color-blind blue), 2 picks.

The colors sheet:

6. **`claim-colors-sheet`, 1440 wide, the height it needs, one board.** For each of the 8 player colors, in dark and in light, side by side: the band's Claiming panel as a small sample with its tint, ring, countdown ring, seconds and name; the player screen's status panel with the SET! ring as a small sample; and the pick ring on one card of each Classic color and each Color-blind color (six cards) on the board's surface. Beside each sample, the contrast ratios that matter (name and seconds on the tint, the ring against the surface and the neighbors the spec lists, the countdown ring's progress against its track) and the shade values. This sheet is the source of the rule; the five screens use it.

States the design must cover, each on the board named:

- **Opening with no picks** (a claim a tap started, a call by the SET! button): no rings on the board, only the band, the panel and the SET! ring in the caller's color. Draw it on no extra board: board 3 or 5 would be the same with the rings removed; say in the return that the rule is "no rings, the rest as drawn".
- **1, 2 and 3 picks** (boards 4, 1 and 3; board 2 the bot's three at once). A pick or an unpick moves the rings at once, so there is no animation to draw.
- **A bot's claim** (board 2): the band with the bot mark, its three cards ringed together.
- **Light and dark**: boards 1, 3 and 5 dark, 2 and 4 light; the sheet draws every color in both.
- **Both card palettes**: Classic on boards 1, 3 and 4, Color-blind on 2 and 5; the sheet draws every player color on all six card colors.
- **The two marks on one card** (board 3): the caller's ring and the green arrival outline.
- **No loading, empty or error state.** A pick that changes nothing, a claim no longer current and a refused request (429) broadcast nothing and show nothing. Draw none.
- **The claimer's own screen** does not change: the blue selected ring, the tray, the n/3 count, the yellow "Your SET!" bar. No board; say so in the return.
- **The scoreboards** keep solid yellow for the claiming row on both screens. Only show it as the boards above carry it.
- **Other states of the band and panel** (No Set, Refused, Correct, Wrong, Time's up, locked out) are unchanged: no board.

Things the design tool decides (visual choices, recorded under "Decisions the spec does not cover"):

- **The ring's form.** Its width, its offset from the card, its corner radius, whether it is one ring or a ring with an inner edge for contrast, and how it fits where cards sit close: the gap between cards is 5px on phones, 12px on computer, 24px on the big screen, and the ring lies on the card's wrapper, so the card, its shapes and its colors are never restyled and the board never moves or shrinks. It must read at the smallest card (54×76 on a phone in portrait, 55×77 in landscape) and at the biggest (240px tall).
- **How it reads apart from** the blue selected ring (4px, only on the claimer's own screen), the green arrival outline (3px, 3 seconds after a deal), the light-theme card edge and the focus outline, and apart from the card's own color, for every one of the 8 player colors, in both themes and both palettes. The light yellow, the light green, the cyan, the teal and the red and purple near the cards are the hard ones. If one ring cannot read for all 8 on all six card colors, a two-part ring (a dark or light inner edge) is allowed.
- **Shades.** The band's and the panel's tint, ring, countdown progress, seconds and name for each player color in each theme, so the name and the seconds hold 4.5:1 on the tint and the ring and the countdown progress hold 3:1 against what they sit on, for all 8, light yellow, light green and cyan included. **The rule must be one the build can follow from the color alone.** `Player#color` is one hex that is fixed for the room; the Turbo Stream partials are rendered once for every screen in a room, so nothing in them may depend on the viewer's theme (SPEC §10 Themes: every themed color comes from CSS keyed on `<html>`, never from markup rendered per theme). So the rule is a formula from the hex that CSS can compute (a `color-mix` of the hex with white or with black per theme, a fixed percentage), not eight hand-picked values, because a room from before ticket 54 may hold a player with any hex. Give the formula and its percentages per theme, and check it on all 8 presets; say where one preset needs more than the formula gives, if any.
- **The status panel's tint on the player screen.** The panel is `gray-900` with a 2px `yellow-400` border today (white and `yellow-500` in light), with no tint. The spec says the panel's tint, its countdown ring and its name take the caller's color: say what "tint" is there (the fill, or only the border and a wash) and how it sits beside the No Set and Refused panels, which are also tinted purple. A player whose color is near purple, red or green calls SET!: the words, not the color, say whether it is a call, a find or a miss.
- **The disabled SET! ring** in the caller's color: width, track, the seconds inside, the small "SET!" label.
- **The caller's color against yellow.** The caller's scoreboard row is solid yellow and the band is the caller's color: for the yellow player (`#F1C40F`) and the light green, say how the band and the row stay distinct.
- **Where the other words go**: "is calling SET!", the bot mark and the hint words stay in the neutral text colors (the bot mark in the band's name color, as Components > Bot mark says: take the caller's name color there).

## Spec facts, per screen

Quoted from `SPEC.md`, each with its heading.

### Everyone else sees the picks, live (11. Selection submission UX (decision))

> **Everyone else sees the picks, live** (ticket 104). While a claim runs its picks are public to the room: the big screen and every player screen but the claimer's show the cards the claimer has picked, each wearing a ring in the claimer's color (`Player#color`), so the room sees what is being tried and by whom.
>
> - **When it shows.** From the first pick the server stores. A claim a tap started (§8, Player screen, Idle) opens with no picks on the other screens, as its start broadcast carries none, and that card's ring follows with the first pick request. A pick or an unpick moves the rings at once. The three picks stay shown through Submit, until the claim resolves. A bot's claim opens already holding its three cards (How a bot plays), so they show from the broadcast that opens it, for its 2 seconds, as a person's picks do
> - **When it clears.** With the claim: found, wrong or time's up, the claim stops being the room's current one (§6 Key invariants) and the rings go with it, while the result takes over as it does today (the found-set banner, the lockout, the band, the arrival outline)
> - **What broadcasts.** A pick request that changes the stored picks, and a bot's claim opening, redraws the big screen's `#board` and the `#controller_status` of every player but the claimer, and nothing else: no scoreboard, no announcement, no per-bot render (§7). A request that changes nothing (the same picks, an invalid selection, a claim no longer current, `429`) broadcasts nothing. Each of those regions carries the claim's `updated_at` in its version (§7, Screens ignore broadcasts older than what they show), so two pick broadcasts delivered out of order never leave a screen on the older picks. A screen opened or redrawn for any other reason mid-claim shows the stored picks in the same way, from the server's state
> - **The claimer's own screen** is unchanged: the blue selected ring, the tray, the n/3 count and the hint (§8, Player screen, state 3, and §10 Palette). It takes no pick broadcast, since it already holds its picks and a redraw of it would race the picks it has in flight, and it shows no ring in its own color
> - **What it looks like.** A ring on each picked card in the claimer's color, on the card's wrapper, so the card, its shapes and its colors are never restyled (§10 Component). The cards stay where they are and keep their size: a pick never moves or shrinks the board. It is a visual mark only: the call is announced by name already (§8), and a screen reader reads no per-card state for another player's picks. The ring's exact form, and how it reads apart from the blue selected ring, the green arrival outline and the card's edge, in both themes and both card palettes, for every one of the 8 player colors, light yellow and green among them, comes from the design pass
> - **Privacy.** The picks are game state, not personal data, and a room already sees every claim's player and result. The room sees a claimer's picks while the claim runs, and everyone else is locked out of calling SET! meanwhile (§6), so seeing them gives no advantage; they are never stored beyond the `Claim` record (§4), as before

### The claim (4. Data Model, Claim; 2. Game Rules, Round flow; 6. Round State Machine)

> `card_ids` | json | The current picks, 0 to 3 ints, replaced on every tap while pending (§11), and shown to the room as they change; the picks judged, at submit or at expiry, once resolved (SPEC §4, `Claim`)

> 3. A player taps **"SET!"** on their player screen, or a card on the board their player screen shows (§8, Player screen), which also selects that card. Server timestamps the request and atomically locks the claim to the first arrival.
> 4. The claiming player has **15 seconds** (`Game::CLAIM_TIMEOUT`) to pick 3 cards on their player screen and submit them. A tap picks a card, a second tap unpicks it, and the server keeps the current picks (§11). With exactly 3 picks the player taps **Submit** and the server judges those 3 at once; if the 15 seconds run out first, the server judges the picks it holds. (SPEC §2, Round flow)

### Big screen (8. Big screen (`/games/:code`))

> Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide. Two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload.
>
> - **Scoreboard**: rows sorted by score, dot, name, big score. [...] The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag. With 8 players every row shows in full and the rail ends above the settings button (Settings menu below), waiting, playing and ended alike [...]
> - **Playing**: "N cards left in the deck" top right. The card grid (§10). Cards dealt by the last replace get a green outline that fades over 3s. While a claim runs, the cards its player has picked wear a ring in that player's color (§11, Everyone else sees the picks, live).
> - **Announcement band**: always 9rem tall so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen." Otherwise one tinted panel:
>   - Claiming (the caller's color): countdown ring, "Alex is calling SET!". The panel takes the caller's player color (`Player#color`, a bot's included) in place of yellow: the tint, the ring and countdown, the seconds and the name; the other words stay in the neutral text colors. The shades come from the design pass, one per player color and theme, so the name and the seconds hold the text contrast of §10 on the tint for all 8 colors, light yellow, green and teal among them. A color close to a meaning color (a red, green or purple player) does not change what the panel says: the words do. The scoreboard row keeps solid yellow (Scoreboard above).
>   - No Set (purple): ring, "Alex called No Set", "Agree on your screen, or find one first", and "n/m agreed".
>   - Refused (purple): ring counting the block down, "Alex says there's a Set", "No Set is back when the ring runs out". [...]
>   - Correct (green): the three cards, "Alex found a Set", "+1". Fades after 3s.
>   - Wrong / Time's up (red): the cards for a wrong claim, the reason with the lockout's real length, 3 or 15 seconds (§2 Round flow), and "−1" when a point was lost (`Claim#penalized`).

At 1920×1080 every size is as built: cards 240px tall (15rem), the rail as `l-big-claiming` draws it. (SPEC §8 Big screen, Fit; ticket 107 changed the card grid's sizing only on windows narrower than 1920×1080 allows, so the 1920 boards are right.)

### Player screen (8. Player screen (`/games/:code/controller`))

> Full height, no page scroll. A strip of the player's color across the top, "Room CODE" footer. The player screen stands alone (§1): in every playing state it shows the board, the scoreboard and the deck line (the count, or the level in a Deck levels room), so a room needs no big screen. [...] Three layouts, chosen by the viewport alone, whatever the input:
>
> - **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.
> - **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.
> - **Computer** (1024px wide and up, Tailwind `lg:`): a board-sized card grid on the left and a side column with the scoreboard stacked above the state's panel, SET! and its pill, so the board keeps the width.
>
> Shared by all three during play:
>
> - **Scoreboard**: every player in score order, ties in join order, each a dot, the name (truncated) and the score. [...] The claiming player's entry turns solid yellow and a locked-out player's is greyed with a red **Locked** tag, as on the big screen. The player's own entry has a surface tint, as in the game over standings. Portrait fits 8 players in at most two rows.
> - **Deck**: "N cards left in the deck" under the board, centred on it. [...] In the computer layout the "Room CODE" footer sits directly under that line, centred on the board as well [...]
> - **Board**: cards dealt by the last replace get the green outline that fades over 3s (§10 `animate-arrive`), in every state that shows the board. The board is read-only in every state but idle and claiming (mine). While another player's claim runs (state 4), that player's picked cards wear a ring in their color (§11, Everyone else sees the picks, live); the player's own picks keep the blue selected ring (state 3).
> - Other players' wrong claims and time's ups show only on the scoreboard (their Locked tag and score), with no banner.
> - With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit.
>
> SET! sits in the same fixed slot across idle, locked out, someone else claiming and the No Set countdown, so the thumb never has to move. The pill slot under it holds the state's secondary action: **No Set** or **I agree, no Set**, with **There's a Set** (the refusal) beside it while the player may refuse.

> 3. **Claiming (mine)**: a solid yellow bar with the countdown ring, "Your SET!", a hint line and an n/3 count, and the **Submit** pill in the pill slot, in every layout. [...] The player's own picks stay the blue selected ring on their own screen and are not drawn in their color there; the other screens show them in it (§11, Everyone else sees the picks, live). [...]
> 4. **Someone else claiming**: caller's dot and name, "is calling SET!", a ring around the disabled SET! with the seconds inside. No Set disabled. The status panel and the ring around SET! take the caller's player color (`Player#color`, a bot's included) in place of yellow, as the big screen's Claiming panel does (§8 Big screen, Announcement band): the panel's tint, its countdown ring and its name, and the SET! ring; the other words stay in the neutral text colors, and the shades come from the design pass, per player color and theme, at the contrast of §10. The board shows the caller's picks live: each picked card wears a ring in the caller's color, from their first pick until the claim resolves (§11, Everyone else sees the picks, live). The scoreboard entry keeps solid yellow, so the one sign of whose entry is claiming stays the same everywhere.

### Bots (AI opponent)

> - **Shown everywhere a player is**: the waiting roster and pills, both scoreboards, the standings, the podium and the announcements ("Easy bot is calling SET!", "Easy bot found a Set", "Easy bot wins"), with a bot mark beside the name. The mark is not decoration: it reads "bot" to a screen reader (`role="img"`, `aria-label="bot"`), so "Easy bot, bot" is heard in every list, pill, row and announcement, and a person who named themselves "Easy bot" still reads apart from a bot. [...] (SPEC AI opponent, Adding a bot)
> - **Its claim** shows on every screen as a person's, with the ring, and its three cards wear its color on every screen from the moment the claim opens (§11, Everyone else sees the picks, live): the bot holds all three at once, never picking them one at a time. After 2 seconds it submits its three cards, judged as any Submit (§11), so a bot never makes a wrong claim and is never locked out (SPEC AI opponent, How a bot plays)

### Colors and contrast (Shared: 10. Cards and visual system)

> Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars, the ring on a card another player has picked while their claim runs (§11) and the call's announcement, the big screen's Claiming panel and the other players' status panel and SET! ring (§8). The claimer's own "Your SET!" bar stays yellow: it is their own state, not an announcement to others. (SPEC §10, Visual system)

The meaning table as SPEC §10 now reads (the quote in `docs/design-system.md` predates it; SPEC wins):

> | Color | Meaning |
> |---|---|
> | blue-600 | SET! and primary actions |
> | violet-600 | quick game |
> | yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
> | purple | No Set. It used to be red; red now only means wrong or locked |
> | red | wrong claim, timeout, lockout |
> | green | ready, correct, start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

> Both themes hold the same contrast:
>
> - **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size [...] (SPEC §10, Visual system)

> **The theme never reaches a broadcast.** Turbo Stream partials (§7) are rendered once for every screen in a room, so nothing in them depends on the viewer's theme: every themed color comes from CSS keyed on `<html>`, never from markup rendered per theme (SPEC §10, Themes)

> **Never in a broadcast.** Cards render inside Turbo Stream partials shared by every screen in a room (§7), so the `_card` partial draws the same markup for every viewer: the card colors come from CSS keyed on `<html>`, and the color mark is always in the markup, shown only under Color-blind (SPEC §10, Palette)

The player's color on `Player` (SPEC §4): "`color` | string | Hex code, chosen at join: one of the 8 presets (`Player::PRESET_COLORS`), so a room holds at most 8 players." and "`color` matches a hex pattern, and on create is one of `Player::PRESET_COLORS`: checked on create only, so a row from before the rule (any hex was accepted until ticket 54) still saves its score and lockout."

## Design rules, quoted verbatim from docs/design-system.md v11

### Shared: Tokens (excerpt)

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

### Shared: Themes (v6) (excerpt)

Two themes, Dark and Light, each color one CSS value per theme keyed on `<html>`, on the same markup. Dark is every value this file gave before v6, but for the three dark rows v7 raises to contrast (ticket 46): muted text, placeholders and the field border at rest. Ratios are WCAG contrast on the value's own ground: the light page (`gray-50` `#F9FAFB`) unless stated; dark ratios, where given, on `gray-950` `#030712` unless stated. Every value is from the Tailwind default palette but dark `muted` `#7C8390` (Shared: Tokens).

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

Text

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |

Dark text ladder on `gray-950` (v7): primary 19.27:1, values 16.25:1, body 13.66:1, secondary 7.93:1 (6.99:1 on `gray-900`), muted 5.28:1.

Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

Meaning colors as tinted panels. Light: the 50 tint, a 600 border or ring (yellow uses 500), text in 700 or 800

| Panel | Dark | Light |
|---|---|---|
| Someone else claiming | `gray-900`, 2px `yellow-400` | white, 2px `yellow-500` |
| No Set status panel | `purple-950`, `purple-500`, sub `purple-200` | `purple-50`, `purple-600`, sub `purple-800`, title `gray-900` |
| Refused status panel | `gray-900`, `purple-500`, `gray-300` text | white, `purple-600`, `gray-700` text |
| Locked out | `red-950`, `red-600`, `red-200` text | `red-50`, `red-600`, `red-700` text |
| Found-set banner | `green-950`, `green-500`, +1 `green-400` | `green-50`, `green-600`, +1 `green-700` |
| Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |
| Base error box | `red-950`, `red-700` border, `red-200` | `red-50`, `red-600` border, `red-800` |
| Band, Claiming | `yellow-400` 10%, 2px `yellow-400` ring, name and seconds `yellow-400` | `yellow-50`, `yellow-500` ring, name and seconds `yellow-800` |
| Band, No Set and Refused | `purple-500` 10%, `purple-500` ring, name `purple-400`, seconds `purple-300` | `purple-50`, `purple-600` ring, name `purple-700`, seconds `purple-800` |
| Band, Correct | `green-500` 10%, `green-500` ring, `green-400` | `green-50`, `green-600` ring, `green-700` |
| Band, Wrong / Time's up | `red-500` 10%, `red-500` ring, `red-400` | `red-50`, `red-600` ring, `red-700` |
| Big screen Locked pill | `red-500` 15%, `red-400` | `red-100`, `red-700` |

Meaning colors as text

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Green (✓, all the same, Right: +1) | `green-400` | `green-700` | 4.80:1 |
| Red (field errors, ✗, Wrong) | `red-400` (`red-300` label, `red-200` value in the Not a Set row) | `red-700` (label), `red-800` (value) | 6.19:1, 7.60:1 on `red-50` |
| Purple titles and band names | `purple-300`, `purple-400` | `purple-700` | 6.68:1 |
| Locked label under SET! | `red-300` on `gray-800` | `red-700` on `gray-200` | 5.22:1 |

Disabled, rings, outlines and the rest

| Role | Dark | Light |
|---|---|---|
| Disabled filled pill (v5 rule) | `purple-700` 35% + `purple-200`; `blue-600` 35% + `blue-200` | `purple-100` + `purple-700` (5.92:1); `blue-100` + `blue-700` (5.49:1) |
| Countdown progress | `yellow-400`, `red-500`, `purple-400` | `yellow-600` (2.81:1, the seconds inside carry the count), `red-600`, `purple-600` |
| Countdown track | `gray-800` (player screen), `gray-700` (big screen) | `gray-300` |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Selected card ring, 4px | `blue-400` | `blue-500` |
| Arrive outline, 3px | `green-400` | `green-600` (3.15:1) |
| Card wrapper edge | none | `0 0 0 1px #D1D5DB, 0 1px 3px rgba(3, 7, 18, 0.12)` |
| Shadows | cards `rgba(0, 0, 0, 0.55)`; banner and menu `rgba(0, 0, 0, 0.6)` | cards `rgba(3, 7, 18, 0.16)`; banner 0.12; menu 0.18 |

### Shared: Rules added in v2 (excerpt)

- Card face `#FAFAFA` with a `#E5E5E5` border. Selected: a 4px `blue-400` ring and scale 0.95. Arrive: a 3px `green-400` ring. Light shades of both rings in Shared: Themes (v6)
- Player screen card size, in every layout: `cw = floor(min((boardW - (cols - 1) * gap) / cols, ((boardH - 2 * gap) / 3) * 5 / 7))`, `cols = cards / 3`, gap 5px on phones and 12px on computer. At 8 players and 18 cards: portrait 54×76, landscape 55×77, computer 106×148. Portrait at 3 players and 12 cards: 71×99. Landscape shrinks the cards to fit the width, with no sideways scroll; at 12 cards they fill the height
- SET! slot 128×128 in every layout, the button 104px (108px on computer). Ring states put a 128px ring around a 100px disabled `gray-800` button
- Portrait keeps the status slot at 64px in every state, so the board never resizes on a state change

### Shared: Rules added in v5, v6 (excerpt)

- A disabled filled pill keeps its label legible: the fill at 35% with the light tint of its color as text at full opacity [...], never the whole button faded
- Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
- Light tinted panels use the 50 tint of their color, a 600 border or ring (yellow: 500) and text in 700 or 800. Meaning fills with white text are the same in both themes
- Countdown rings in light: progress in the 600 shade, track `gray-300`. The seconds digits carry the count
- Card wrapper edge, light only: on the card's wrapper, never inside `_card`, wherever a card sits on a light surface (board, tray, found-set banner, band, landing fan, How to play)
- Card colors: Classic is the default; Color-blind is the IBM palette plus the color mark (`cards/_card`) [...]

### Shared: Rules added in v7, v8, v9 (excerpt)

- Dark muted text and dark placeholders are `muted` `#7C8390`, never `gray-500`. Dark muted sits only on `gray-950`, `gray-900` (the placeholders in their fields) or the No Set band, never on `gray-800` (3.85:1)
- A bot shows the bot mark (Components > Bot mark) right after its name everywhere a player's name shows: big screen pills, rail scoreboard rows, the announcement band, the ended headline and the podium; player screen roster, play scoreboard chips and rows, the status panel, the found-set banner, the winner line and the standings. It comes after "you" where both show, and before the ✓, the Locked tag and the score, so it never moves those
- The mark takes secondary text (`gray-400` dark, `gray-600` light); on a claim-filled entry (`yellow-400`) the entry's `gray-950` text; in a band the band's name color
- A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground.

### Components (excerpt)

- `games/_scoreboard`: big screen score rows, sorted by score
- `games/_announcement`: the 9rem announcement band and its tinted panels. Refused (v4): the No Set panel's tint, ring and type; the ring counts the block down (`purple-400` progress, `purple-300` seconds), "Alex says there's a Set" in 48px display bold with the name in `purple-400`, "No Set is back when the ring runs out" in 24px `gray-300`, nothing on the right. At 1280px wide the headline wraps onto two balanced lines inside the band, as "Alex called No Set" does
- `games/_ring`: big screen countdown ring, size-24, seconds inside
- `players/controller/_board_strip`: the play card grid with the deck line, sized by the card size rule in portrait and landscape
- `players/controller/_button_ring`: thin ring around the round SET! button
- `players/controller/_small_ring`: countdown ring with seconds, any size
- `players/controller/_scoreboard` (v2): the play scoreboard, every player in score order. Portrait: chips, 4 per row, at most 2 rows, the Locked tag a red badge on the chip's top-right corner. Landscape and computer: one row per player, the Locked tag inline before the score. Own entry `gray-800` with a `gray-500` border; claiming entry solid `yellow-400` with `gray-950` text; locked entry (v9): the dot at 45% opacity, the name and score at full opacity in muted text on a plain entry [...] and in secondary text on the player's own entry [...], in the chips and both row layouts; the red Locked tag unchanged. Never the whole entry faded (Shared: Rules added in v9)
- `players/controller/_status_panel` (v2): one fixed slot above SET!, portrait 64px tall, landscape 144×104, computer 248×76. Variants:
  - claim bar: `yellow-400`, ring, "Your SET!", "Tap 3 cards", n/3
  - someone else claiming: `gray-900` with a `yellow-400` border, "Alex is calling SET!"
  - No Set: `purple-950` with a `purple-500` border, ring, "No Set called by Alex", "n/m agreed"
  - locked out: `red-950` with a `red-600` border, "Wrong! −1" or "Time's up! −1", the "−1" only when a point was lost (SPEC §8 Player screen, state 6), `animate-shake`
  - refused (v4): `gray-900` with a `purple-500` border, laid out as someone else claiming in each layout: the refuser's dot, the name bold and "says there's a Set" in `gray-300`. No ring. `gray-900`, not `purple-950`, so it does not read as a call still running
  - idle: empty, the slot keeps its size
- `cards/_card`: the card SVG, 200×280 viewBox, sized only by its 5:7 wrapper. v6: its three colors come from CSS keyed on `<html>` (Classic or Color-blind, Shared: Tokens), and it always renders the color mark, which CSS hides under Classic. Face, border, shapes and shading do not change. Card wrapper edge (v6, light only): on the wrapper, never inside the partial (Shared: Rules added in v6)
- Bot mark (v8): the Lucide-style "bot" glyph (a rounded head with an antenna, two eyes and two ears), inline stroke SVG, 24 viewBox, stroke 2 (2.4 at 11px), round caps and joins, `stroke="currentColor"`. Not decorative: it is the one sign of a bot that does not rely on the name, so it carries accessible text. Sizes, per place: big screen rail scoreboard rows 26px; big screen announcement band (Claiming, Correct) 44px inline in the 60px headline, `vertical-align: -4px`, between the name and the rest, in the band's name color (Claiming `yellow-400` dark, `yellow-800` light; Correct `green-400` dark, `green-700` light); player screen play scoreboard 11px in portrait chips, 13px in landscape rows, 16px in computer rows, `gray-950` on the claiming row; status panel (someone else claiming) 16px, 4px closer to the name than the panel's 10px gap

### Screens (excerpt)

Drawn for v2. Sizes are the boards': portrait 375×667, landscape 667×375, computer 1024×640, landing desktop 1280×800. v6 adds a light board of each screen beside the dark ones, Classic cards unless the board says Color-blind, and the settings button on every screen.

- Big screen (tickets 21, 40, 47, 48, 73): drawn in light for every state (`l-big-*`, `BigScreenTh`), and in dark for waiting and ended. The room tile, the player pills and the QR tile get the light inset edge; band panels follow the light tinted panel rows; the podium ★ is `yellow-700` in light. Bots (v8): `bot-big-claiming-light` (Claiming band and rail row of a bot)
- Player screen, during play (ticket 09):
  - Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill
  - Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column
  - Computer: the board on the left; a 248px side column with the scoreboard stacked above the status panel, SET! and its pill
  - Deck: "N cards left in the deck" with the board
  - Someone else claiming: the disabled SET! shows the seconds large with a small "SET!" label under them, inside the yellow ring
  - Read-only boards (someone else claiming, No Set, locked out) are not dimmed
  - A bot claiming (v8, `bot-play-p8-other-dark`): its chip solid yellow with a `gray-950` mark, the status panel "Hard bot [mark] is calling SET!", the other bots' chips with the mark
  - Found-set banner: in portrait it covers the scoreboard for its 3s; the board under it shows the replaced cards with the arrive outline
- Settings button placement: Player screen, portrait: in the "Room CODE" footer, 8px from the right edge, in every state. Big screen: 56×56, bottom-right, 40px in from both edges, under the rail

### Changed since the boards

The canvas was last handed off at v10 (`docs/design-handoff.md`). The design system is at v11. Three v11 entries came after; none redraws a board, and the boards do not show them yet. Apply them to any board this brief touches:

- "v11, 2026-12-02: ticket 113, the records corrected to SPEC, nothing new designed: the Open questions note on the Locked out boards gives the lockout as 3 s when the claim cost a point and 15 s otherwise (ticket 106), and says all the Locked out boards, dark and light, are redrawn in the next brief that touches lockout." (No Locked out board here.)
- "v11, 2026-12-02: ticket 111, the records corrected to the build, nothing new designed: the locked-out `_status_panel` variant reads "Wrong! −1" or "Time's up! −1" with the "−1" only when a point was lost (Components > players/controller/_status_panel)." (No Locked out board here.)
- "v11, 2026-12-02: ticket 108, parts removed, nothing added: the game ends as the deck empties, so the Deck is empty pills (the big screen's row in the meaning fills, the player screen's deck line), the End game vote in `players/controller/_secondary_action` and the orange meaning row with `orange-700` in the meaning fills are gone (Shared: Rules, Components, Screens > Player screen)." (The deck line is just the count, with no "empty" state and no End game vote anywhere on the new boards.)

Where the code and a board differ for a built screen, the code is the truth. The boards you start from (`l-big-claiming`, `bot-big-claiming-light`, `play-p8-other`, `l-play-p-other`, `play-l-other`, `l-play-l-other`, `play-c-other`, `l-play-c-other`, `bot-play-p8-other-dark`) draw yellow, with no rings. Draw the new boards from them, with these as built: the play scoreboard shows no "you" (ticket 91); a locked entry keeps its text at full opacity (ticket 76); there is no "Deck is empty" state and no End game vote (ticket 108); at 1920×1080 the big screen's 18 cards are 240px tall and the rail is the one `l-big-claiming` draws. The bots are built: the bot mark and "Hard bot" names are the shipped ones.

## Boundaries

- Change no existing board. This brief adds the six boards above under a new title note and changes nothing else on the canvas. `l-big-claiming`, `BigScreenTh`, `bot-big-claiming-light`, `play-p8-other`, `play-p3-other`, `play-l-other`, `play-c-other`, `l-play-p-other`, `l-play-l-other`, `l-play-c-other`, `bot-play-p8-other-dark` and every other board stay as they are, yellow and ringless. They are not redrawn: the builds since they were drawn (106, 107, 108, 111) sit in lockout, the deck line's empty state and the big screen's card fit below 1920×1080, parts these boards do not draw; the `bot-*` boards are marked `exploring`. The next brief that touches a claiming board redraws it. Where a new board and an older one differ, say so in the return
- The boards are self-contained: no themed component (`BigScreenTh`, `PlayPortraitTh`, `PlayLandscapeTh`, `PlayComputerTh`) is edited, because every other board imports one of them
- The claimer's own screen, the No Set, Refused, Correct, Wrong, Time's up and locked-out states, the scoreboards' yellow, the card partial's shapes, shading and colors, and the cards' sizes stay as built. A pick never moves or shrinks the board
- Behaviour stays in the spec. Anything you find that a user would notice working differently (when a ring clears, who sees it, what a bot shows) is not a design decision: record it under "Open questions", not in the design
- Tickets 109 (hide scores) and 110 (deck levels) are for a later round: draw no placeholder, no "Scores hidden" note and no deck level here
- Add the six boards to `project/canvas.json` and no other board

## The return

When the design is done, write the return in the format below, and begin it with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run. Write `None` under a heading with nothing in it.

```
Design return for tickets 104, 105.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

What each heading must hold for these tickets:

- **New tokens:** the shade formula for a player color (the tint, ring, countdown progress, seconds and name of the band's Claiming panel and of the status panel, per theme), as numbers a CSS `color-mix` can follow from `Player#color` alone, and what it gives for each of the 8 presets in each theme, with the contrast ratios
- **New components:** the pick ring: its width, offset, radius, its one or two parts, its colors per theme, where it sits on the card's wrapper, and how it sits with the blue selected ring, the arrival outline and the light card edge on one card; the same ring's sizes on the big screen (240px cards, 24px gaps), the computer player screen (106×148, 12px gaps), the phone portrait (54×76, 5px gaps) and landscape (55×77)
- **New or changed rules:** the Claiming band and the someone-else status panel in the caller's color (what takes it: tint, ring, countdown, seconds, name, the SET! ring; what stays neutral), the bot mark's color in the band, the player-screen panel's tint, how the yellow scoreboard row and the caller's color stay apart for the yellow and the light green player, and the meaning table's yellow row as it should read. Say what stays yellow (scoreboard entries, the claimer's own bar) and that the Claiming band rows in the tinted panels table are replaced
- **Decisions the spec does not cover:** each visual choice you made, and, as a behaviour a user would notice, anything the spec does not decide
- **Open questions:** anything for triage, including any of the 8 colors on any card color or theme where no ring you could draw holds the contrast
- **Artboards added or changed:** the six boards, with each one's state, size, theme and card palette, and the title note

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
