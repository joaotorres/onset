Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v29, 2026-12-24.

# Design brief: the TV screen (ticket 257)

## Context

Onset is a real-time party game of Set: a shared **big screen** (a TV or laptop) shows the cards, and each player joins from a phone, their **player screen**, to call SET! and pick cards. Smart TVs with an old browser cannot run the big screen, so they get the **TV screen**, a simpler version at `/tv` that shows a room and controls nothing.

Who uses it: people in a living room, about 2 m from the TV, holding phones. One of them types the room code once with a TV remote (arrow keys and OK). After that nobody touches the TV.

Terms these screens show or need:

- **TV screen**: the big screen's simpler version, for smart TV browsers too old for the big screen. It shows a room and has no controls; its card colors are chosen on its code form
- **Room**: one game and its players, named by a room code of 6 capital letters and digits, such as `K7PQ4M` (never I, O, 0 or 1). **Host**: who created it
- **Bot**: a computer player ("Easy bot", "Medium bot 2", "Hard bot"), shown with the **bot mark** after its name
- **Board**: the 12, 15 or 18 cards on the table. **Set**: three cards that match the rule
- **Claim**: a player's call of SET! and the up to three cards they pick within 15 seconds. **Found Set**: a correct claim
- **Lockout**: 3 or 15 seconds in which a player cannot call, shown as **Locked**
- **No Set call**: a player says the board has no Set and the others agree or refuse. **Refusal**: "there's a Set"
- **Forfeit**: a player leaves the running game for good, their row stays, greyed
- **Ready vote**: players tap I'm ready (or Play again) on their own screens; all of them starts the game
- **Hide scores**, **Deck levels**, **Win by 2**: three options a room may carry, in any mix
- **Card colors**: Classic, or Color-blind, which adds a **color mark** in two corners of each card

## What to design

Two pages, both new: there is no TV board on the canvas yet. **Dark theme only.** At most 6 boards, all self-contained, named `tv-*.dc.html`, in a row or section of their own. States that change one region go in a callout beside a frame, drawn at true size, not on a board of their own.

The main question: one layout, sized in `vw` and `vh`, that keeps the big screen's look and reads from a sofa, inside a 5% safe margin on every side. The safe area is 1728×972 at 1920×1080 and 1152×648 at 1280×720. Nothing but the page background may sit in the margin.

### Screen 1: the code form, `/tv` (ticket 257)

1. **`tv-code-1080-dark`**, 1920×1080: the form at rest, Room code field focused, Classic marked. Callout:
   - the field at rest, focused, and after "Room not found" (empty, red border, message under it)
   - the Card colors choice: Classic marked, Color-blind marked, and the keyboard focus on a marked and on an unmarked option (focus and marked must read apart)
   - **Show the room** at rest and focused
   - the whole form at 1280×720, reduced is fine, with its sizes written beside it

   There is no loading or success state of its own: a found room navigates to screen 2. No settings button, no footer, no account links.

### Screen 2: the room, `/tv/:code` (ticket 257)

2. **`tv-wait-720-dark`**, 1280×720, waiting, the tightest case: 8 players with 20-character names among them and 3 bots, 6 ready, all three option lines, `onset.joaotorr.es` as the address, the Players scoreboard in join order with the hidden-score mark and the "Scores hidden" note. The line "6 of 8 ready" with "Tap I'm ready on your screen to start". Callout:
   - the line in its two other forms, "Need at least 2 players" and "Need a person to play", each alone
   - the hero of a room with no option line
   - a room just created, with no players: no pills, "No one yet" in the scoreboard, "Need at least 2 players"
3. **`tv-play-720-dark`**, 1280×720, playing, the tightest case: 18 cards, Classic, 8 players, a claim running with 2 picks in the yellow border, the Claiming panel with a 20-character caller name and its countdown, the caller's row solid yellow, one Locked row and one Forfeited row, "N cards left in the deck". Callout:
   - "Reconnecting…" over the screen, in its place, at true size
   - the line "This screen needs JavaScript to update.", in its place
4. **`tv-play-1080-dark`**, 1920×1080, playing, 12 cards, Color-blind with the color marks, 5 players, right after a found Set's deal: three new cards in the arrival outline, the band empty. Callout:
   - the green border on a found Set's three cards and the red one on a time's up's 2 picks
   - a picked card that also wears the arrival outline
   - the deck line in a Deck levels room at beginning, middle and end
   - the scoreboard of a Hide scores room
5. **`tv-band-sheet-dark`**: every announcement band panel at 1920 and at 1280, true size, on `gray-950`: empty, Claiming (one preset large, then all 8 presets), Claiming by a bot, No Set, Refused, Correct with and without "+1", Wrong with "−1", Time's up without it, Forfeited. Each with a 20-character name at 1280
6. **`tv-ended-1080-dark`**, 1920×1080, ended: "Game over", "Alex wins", the podium, the final scoreboard with a Forfeited row, "Tap Play again on your screen" and "waiting for 3 more". Callout:
   - a tie for first ("It's a tie", two chips reading 1, no ★)
   - the vote line with nobody voted yet: "Tap Play again on your screen" alone
   - the ended column at 1280×720 with a 20-character winner, the headline wrapped or fitted, and a bot on the podium

For every part, give its size as `vw` or `vh` in the return, with the px it makes at 1920×1080 and 1280×720. Then check the numbers, without drawing, at **1920×980** and **1536×780**, both wider for their height than 16:9: whatever is tied to height must be in `vh`, or the 18-card board and the 8 rows overflow there. Report the spare px of each column at all four sizes, for waiting, playing with 18 cards, and ended.

## Spec facts, per screen

Quoted from `SPEC.md`. The headings are the spec's.

### Both screens

TV screen, How it is built and drawn:

> **Dark theme only**, whatever the `theme` cookie says, in the dark theme's colors (§10, Themes)

> **Size.** Landscape only, one layout sized in `vw` and `vh`, inside a margin of 5% of the screen on every side, since a TV may crop its edges. It fits 1920×1080, 1920×980, 1536×780 and 1280×720 with 18 cards and 8 players with 20-character names, in every state, with all three option lines: no page scroll, nothing overlapping, a name that does not fit cut with an ellipsis. The QR is never under 160px. The look comes from the design pass

> **Its own layout**: one plain CSS file and one ES5 script, both served by Propshaft, and the display font's link (§10 Visual system), the system sans standing in where it does not load. No Tailwind, importmap, Turbo, Stimulus or telemetry (§17)

> **Not used in its CSS or script**, since Chromium 69 lacks them: flex `gap`, `aspect-ratio`, `min()`, `max()`, `clamp()`, `inset`, `:is()`, `:where()`, `:has()`, `:focus-visible`, `@layer`, container queries, `oklch()`, `color-mix()`, CSS nesting, `dvh`, optional chaining, `??`, private fields and ES modules. A spec fails when one appears

What that means for the drawing: no look may depend on those. No size that is "the smaller of two". Every color is a fixed hex or `rgba()`. `text-wrap: balance` is missing there too. The display font may not load, so leave room for a wider system sans. Your board files may use any CSS you like, but the design must be possible without it.

### Screen 1, the code form

TV screen, Getting there:

> **The code form.** The h1 "TV screen", the line "Enter the code of a room. Create one on a phone or computer first.", a **Room code** field, the **Card colors** choice (**Classic**, **Color-blind**) with the current one marked, and a **Show the room** button. It works with a TV remote: a large field, large controls and a visible focus on each. It is a plain GET form to `/tv` and needs no script. The code is stripped and upcased, as `/join` does it. A code that finds a room redirects to `/tv/:code`; a blank or unknown one brings the form back with "Room not found" under the field, the field empty with a red border, as on the landing (§8 Landing), and the card colors choice kept

> **Card colors.** Submitting the form, found room or not, writes the `card_colors` cookie (§10, Palette) with its year, or deletes it for Classic, and `/tv/:code` reads it, Classic without one.

> **A room that is not there.** `/tv/:code` with an unknown code redirects to `/tv` with "Room not found". When the idle cleanup deletes the room while its screen is open (§12), the state answers `404` and the screen goes to `/tv` with the same message

> **Titles** (§8 Views & UX, Page titles and headings): "TV screen · Onset" and "TV screen · Room CODE · Onset", the room's page with a hidden h1 "Room CODE" as on the big screen.

"Room not found" is the only error, and it has no limit or wait of its own. An on-screen keyboard may cover the lower half of a TV while the field is being typed in, so the field belongs in the upper half.

### Screen 2, the room, in every state

TV screen, What it shows:

> Everything the big screen shows in the same state (§8 Big screen), with the same words, and nothing a visitor to `/games/:code` could not see. It respects Hide scores, Deck levels and Win by 2 as the big screen does. There is no control and no link on it: no Start game, Play again, add-bot, level or remove control, **Join from this computer →**, **Back to the main screen**, settings button or byline footer.

> **Waiting**: the QR, "Scan to join, or open HOST and enter" with the room code, the room's option lines and the player pills with their ✓ and bot mark. Where Start game stands, one line: "n of m ready" and "Tap I'm ready on your screen to start", or, while the room cannot start, "Need at least 2 players" or "Need a person to play" alone

> **Playing**: the room tile, the scoreboard with its claiming row and its Locked and Forfeited tags, the deck line, the board and the announcement band with every panel. The picks' yellow border, the result's green or red border and the arrival outline show on the cards (§11). Motion is a change of opacity or nothing: the panels and the outline fade as on the big screen, from the moment the server stamped

> **Ended**: "Game over", the headline and the podium, and the final scoreboard. Where Play again stands, one line: "Tap Play again on your screen", followed once someone has voted by "waiting for n more", n the active players yet to vote, left out when it is 0

TV screen, How it updates:

> **Lost connection.** The last screen stays. After 3 failed requests in a row a small line, "Reconnecting…", shows over it until a request succeeds.

> **Scripts off**: the page shows the room as it was when it loaded, with the line "This screen needs JavaScript to update."

There is no loading state: the page arrives with the room drawn in it, and its content is swapped only when something changed. "Reconnecting…" may show in any state, so its place must be free, or safely covered, in waiting, playing and ended alike.

TV screen, How it is built and drawn:

> **The board is one `<svg>`** with a `viewBox`, each card in a `<g transform="translate(x y)">`, so it scales with no CSS maths, in the big screen's order: 3 rows flowing into columns. The shapes are the shared card partial's own, extracted, never a second copy (§10 Component)

So 12, 15 and 18 cards are 4, 5 and 6 columns of 3 rows. Borders and outlines on the cards are drawn inside that `<svg>`: give their widths and the gaps between cards in card units (a card is 200×280 units), and leave a border's reach free at the edge of the viewBox.

### Screen 2, waiting

§8 Big screen:

> The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload. The join hero holds the only QR on the screen: once play starts, late joining is blocked, so nothing needs one.

> In a Hide scores room the hero also says "Scores are hidden until the game ends" (Hide scores), where the design pass puts it within the Fit rules below. In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels), placed the same way. In a Win by 2 room it also says "First to 5, and a win needs a 2-point lead" (Win by 2), placed the same way; a room may carry all three option lines.

> Player pills with a ✓ once ready, bots included with their bot mark (AI opponent).

The big screen's hero also carries a rules line between the code and the option lines, plain text and not a link, so the TV shows it too: "New to Set? The rules are at onset.joaotorr.es/how-to-play". With no players the pills are absent and the scoreboard says "No one yet" in muted text. HOST is `onset.joaotorr.es`. The Players scoreboard shows while waiting too, as on the big screen. A room has at most 8 players, a name at most 20 characters.

### Screen 2, playing

§8 Big screen:

> **Scoreboard**: rows sorted by score, dot, name, big score. In a Hide scores room the rows run in join order and each score is the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag. A player who has forfeited keeps their row, ranked by their frozen score, greyed with a **Forfeited** tag in place of any Locked tag (Forfeit).

> **Playing**: "N cards left in the deck" top right; in a Deck levels room the deck level instead, "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker beside the words, in the same place and with no number (Deck levels).

> **Announcement band**: always 9rem tall from 1280×720 up, shorter only on short windows (Small windows, below), so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen." Otherwise one tinted panel:

> Claiming (the caller's color): countdown ring, "Alex is calling SET!". The panel takes the caller's player color (`Player#color`, a bot's included) in place of yellow: the tint, the ring and countdown, the seconds and the name; the other words stay in the neutral text colors.

> No Set (purple): ring, "Alex called No Set", "Agree on your screen, or find one first", and "n/m agreed".

> Refused (purple): ring counting the block down, "Alex says there's a Set", "No Set is back when the ring runs out". The name is truncated with an ellipsis so the headline stays within two lines at 1280px wide.

> Correct (green): "Alex found a Set", "+1", for the found Set's 3 seconds (`Game::FOUND_SET_TIME`), then it fades. No cards: the board shows them, bordered green.

> Wrong / Time's up (red): "Alex · Wrong!" or "Alex · Time's up!", under it the reason with the lockout's real length, 3 or 15 seconds (§2 Round flow), and "−1" when a point was lost (`Claim#penalized`), for `Game::RESULT_TIME`. The reason: "Not a Set" for a wrong claim; for a time's up the picks it held, "2 cards picked, not 3", "1 card picked, not 3" or "No cards picked", so the line says what the red border on the board marks. As in "Not a Set · locked out for 3 seconds".

> Forfeited (ticket 245): "Alex forfeited", the headline alone, for `Game::RESULT_TIME` from the forfeit, and only where the band would otherwise show the empty-band text

> In a Hide scores room the Correct and Wrong panels carry no "+1" or "−1" while the game runs (Hide scores); every other word stays.

On the TV the band's height is yours to set, in `vh`, but it is one height in every state, so the board never moves. A claim's ring counts down from 15 seconds.

§11 Selection submission UX:

> A yellow border on each picked card, on the card's wrapper, so the card, its shapes and its colors are never restyled (§10 Component). The cards stay where they are and keep their size: a pick never moves or shrinks the board.

> **Found Set (green).** The three cards stay on the board with the green border for the 3 seconds, the board frozen, and then the deal replaces them in their own slots, no other card moving (§2 Round flow); the new cards get the arrival outline, for 3 seconds from the deal

> **Wrong or time's up (red).** The picks stay on the board, as every card does, with the red border: the three of a wrong Set, the 1 or 2 a time's up holds, nothing when it holds none.

### Screen 2, ended

§8 Big screen:

> **Ended**: "Game over", then "Alex wins" or "It's a tie" [...] Podium in 2-1-3 order; bars carry the real rank, so a tie reads #1 #1, and only a sole winner gets the ★.

> On the ended podium each name takes one line and is cut with an ellipsis where it is wider than its column (14rem, 224px), the bot mark and the points always showing in full, so the podium never grows taller for a long name and the headline above is the one place the whole name shows.

In a Hide scores room the scores show again once the game has ended.

## Design rules, quoted from docs/design-system.md v29

Where a table has a light value too, only the dark one is quoted. The boards on the canvas are current with v29: no entry is waiting to be applied.

### Tokens

| Token | Value | Use |
|---|---|---|
| `--font-display` | Bricolage Grotesque, ui-sans-serif, system-ui, sans-serif | Display text only |
| `--animate-arrive` | `arrive 3s ease-out forwards`, the arrival outline (`#67E8F9` dark, `#155E75` light; v28, was green-400) to transparent from 50% | Cards dealt by the last replace |
| `.found-set-flash` | `found-set-fade-out 3s`, opaque until 66.7% (ticket 243: holds 2s, fades over the last 1s of `Game::FOUND_SET_TIME`; v19 had 5s, opaque until 80%) | The big screen's Correct panel and the player screen's Set found panel |
| `muted` (v7, dark only) | `#7C8390`, on the gray hue a third of the way from `gray-500` to `gray-400`, outside the Tailwind palette | Dark muted text and dark form placeholders (Shared: Themes (v6), Text). Light muted stays `gray-500` |

> `font-display`: Bricolage Grotesque (Google Fonts link in the layout). Only for display text: wordmark, room code, scores, SET!, headlines, countdown digits. Body copy stays on the default sans.

| Palette | Color 0 | Color 1 | Color 2 |
|---|---|---|---|
| Classic (the default) | red `#C1121F`, 5.96:1 | green `#198A1E`, 4.28:1 | purple `#5E2CA5`, 8.45:1 |
| Color-blind, with the color mark | blue `#4F7BF7`, 3.65:1 | orange `#D96800`, 3.39:1 | magenta `#DC267F`, 4.35:1 |

> Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

Caller shades, `C` being the player's hex:

| Shade | Dark | Used for |
|---|---|---|
| `tint` | `color-mix(in srgb, C 10%, transparent)` | The band's fill and the status panel's fill. An alpha fill, so it sits on what is under it: the page (band) or the panel surface |
| `ring` | `C` | The band's 2px edge, the status panel's 2px border |
| `strong` | `color-mix(in srgb, C 70%, white)` | The name and the seconds, the countdown progress, the SET! ring's progress |

The TV has no `color-mix()`, so use the values it gives: `tint` is `C` at 10% alpha in `rgba()`, `ring` is `C`, and `strong` is, from the same file:

| Color | Dark `strong` |
|---|---|
| red `#E74C3C` | `#EE8277` |
| green `#2ECC71` | `#6DDB9C` |
| light yellow `#F1C40F` | `#F5D657` |
| purple `#9B59B6` | `#B98BCC` |
| teal `#1ABC9C` | `#5FD0BA` |
| pink `#E91E63` | `#F06292` |
| cyan `#00BCD4` | `#4DD0E1` |
| light green `#8BC34A` | `#AED580` |

Claim border colors, ratios against the page, then the `#FAFAFA` face:

| Border | Dark |
|---|---|
| Pick (yellow), a claim in progress | `yellow-400` `#FACC15`, 13.2:1, 1.5:1 |
| Found (green), a found Set | `green-500` `#22C55E`, 8.8:1, 2.2:1 |
| Miss (red), a wrong claim or a time's up | `red-500` `#EF4444`, 5.4:1, 3.6:1 |

### Dark theme roles

| Role | Dark |
|---|---|
| Page | `gray-950` |
| Panel | `gray-900` |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` |
| Field border at rest | `gray-500` (v7, was `gray-700`): 3.67:1 against `gray-900`, 4.16:1 against `gray-950` |
| Field border with an error | `red-500` |
| Input fill | `gray-950` (desktop), `gray-900` (phone) |
| Primary text | `gray-50` (white on the big screen) |
| Body text | `gray-300` |
| Secondary text (labels, deck line, "you", byline) | `gray-400` |
| Muted (big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) |
| Band, Claiming (v12, replaces the yellow band) | the `tint` (10%) over the page, 2px edge in `ring` (`C`), countdown progress, seconds and name in `strong`, track `gray-700`; "is calling SET!" stays primary text; the bot mark takes the name color |
| Band, No Set and Refused | `purple-500` 10%, `purple-500` ring, name `purple-400`, seconds `purple-300` |
| Band, Correct | `green-500` 10%, `green-500` ring, `green-400` |
| Band, Wrong / Time's up | `red-500` 10%, `red-500` ring, `red-400` |
| Big screen Locked pill | `red-500` 15%, `red-400` |
| Big screen Forfeited pill (v27) | `gray-800`, `gray-300` (9.97:1) |
| Green (✓, all the same, Right: +1) | `green-400` |
| Red (field errors, ✗, Wrong) | `red-400` |
| Podium ★ | `yellow-400` |
| Countdown track | `gray-700` (big screen) |
| Focus outline, 2px, offset 2px | `blue-500` |
| Segmented control, selected | `gray-500` + white (v26, was `gray-700`): 4.16:1 on the `gray-950` track, 3.67:1 on `gray-900`, white text 4.83:1 |
| Segmented control, unselected text | `gray-400` |
| Segmented track | `gray-950` on a panel, `gray-900` on the page |
| Podium rank chip (v26) | `gray-950` + white (20.13:1) |
| QR tile | white, dark modules |

Hex values of the grays: 950 `#030712`, 900 `#111827`, 800 `#1F2937`, 700 `#374151`, 500 `#6B7280`, 400 `#9CA3AF`, 300 `#D1D5DB`, 50 `#F9FAFB`.

The 2px focus outline was made for a desk. On a TV at 2 m you may draw it thicker, in the same `blue-500` or lighter if it does not read on the primary button; name it as a new rule in the return.

### Rules

> **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size

> **A form field's border at rest** at least 3:1 against the field's fill and against the surface around it

Each color means one thing everywhere:

| Color | Meaning |
|---|---|
| blue-600 | SET! and primary actions |
| violet-600 | quick game |
| yellow-400 | a claim in progress |
| purple | No Set. It used to be red; red now only means wrong, locked or Delete account |
| red | wrong claim (its picks' border too), timeout, lockout, and Delete account |
| green | ready, correct (a found Set's border too), start, play again |

> Countdown rings: `r=45` in a 100 viewBox, gray track, colored progress with round caps, rotated -90° so they drain clockwise from the top. Seconds sit inside the ring, or inside the button the ring surrounds.

> QR codes: dark modules on a white tile. Inverted codes fail on some phone cameras.

> A locked player's entry quiets its text with a color, never with opacity: text faded by opacity falls under 4.5:1 on its ground. Muted on a plain entry, as the big screen's locked row [...] Only the player's dot keeps the 45% fade

> What stays yellow: the scoreboard rows and chips of the claiming player on both screens (solid `yellow-400`, `gray-950` text, the bot mark `gray-950` on it)

> On the row itself the dot keeps its 2px black 20% edge, so a `#F1C40F` dot is seen on `#FACC15`

> A bot shows the bot mark (Components > Bot mark) right after its name everywhere a player's name shows: big screen pills, rail scoreboard rows, the announcement band, the ended headline and the podium [...] and before the ✓, the Locked tag and the score, so it never moves those

> The mark takes secondary text (`gray-400` dark, `gray-600` light); on a claim-filled entry (`yellow-400`) the entry's `gray-950` text; in a band the band's name color

> The Correct panel and the found-set banner lose their "+1" and nothing replaces it: box, cards, dot and text keep their size and place, the text left-aligned

### The card

> `cards/_card`: the card SVG, 200×280 viewBox, sized only by its 5:7 wrapper. [...] Face, border, shapes and shading do not change

> Color mark (v6, Color-blind only): one solid mark per card color, filled in the card's own color, no stroke, never shaded. It sits in the top-left corner and again, turned 180°, in the bottom-right, like a playing card's index [...] Each fits a 28-unit box, centred at (22, 20) and at (178, 260), in the free bands above y 40 and below y 240 and clear of the shape stack (x 45 to 155). Points in units from the box centre; the bottom-right copy negates them:
>
> - Color 0 (blue): a triangle, (0, −14) (14, 12) (−14, 12)
> - Color 1 (orange): a plus, arms 14 long and 9 thick: (−4.5, −14) (4.5, −14) (4.5, −4.5) (14, −4.5) (14, 4.5) (4.5, 4.5) (4.5, 14) (−4.5, 14) (−4.5, 4.5) (−14, 4.5) (−14, −4.5) (−4.5, −4.5)
> - Color 2 (magenta): a five-point star, outer radius 15, inner 6.2, nudged 1.5 down: (0, −13.5) (3.64, −3.52) (14.27, −3.14) (5.9, 3.42) (8.82, 13.64) (0, 7.7) (−8.82, 13.64) (−5.9, 3.42) (−14.27, −3.14) (−3.64, −3.52)

Copy the shapes and their shading from `notice-big1080-dark`; the face is `#FAFAFA` with a `#E5E5E5` border.

### Claim border and arrival outline

> Two `box-shadow` spreads on the card's wrapper, so it follows the wrapper's corner radius (radius plus spread) and the card, its shapes, its colors and its size are never touched and the board never moves. Top first: `0 0 0 {k}px <page>, 0 0 0 {k+w}px <border>`

> Two parts, because the card face is `#FAFAFA`: a bright border touching it would fall to 1.5:1 for dark yellow. The page-colored gap flanks the border, so the border against the page is what counts

| Place | Card | Gap between cards | `k` (gap) | `w` (ring) | Reaches from the card | Half the gap |
|---|---|---|---|---|---|---|
| Big screen | 171×240 | 24px | 3px | 6px | 9px | 12px |
| Big screen, small windows L2 and L3 (v22) | 80×112 at 1280×600 | 16px | 2px | 4px | 6px | 8px |

> on small windows the big screen's `k` and `w` follow its board gap, not its card size, so the border reaches less than half the gap and two neighbouring bordered cards never touch

> Arrival outline [...] stays against the card, as built, and the border goes outside it past the same gap, from the card out: 3px of outline, `k` px of page, `w` px of border.

On the big screen the outline is "4px at a 4px offset". On the TV the whole `<svg>` scales, so `k`, `w` and the outline become fixed card units, one set for all sizes. They must still read on the 18-card board at 1280×720, the smallest card.

### Scoreboard, hidden scores, tags

> `games/_scoreboard`: big screen score rows, sorted by score. v13: in a Hide scores room (while waiting or playing) the rows run in join order, each score is the hidden-score mark (40px at 1920, 30px at 1280, in place of the 48px and 36px scores) and the "Players" heading line carries the "Scores hidden" note

> The eye-off mark, an eye with a slash, inline stroke SVG from the same 24px set as the bot mark and the settings gear, 24 viewBox, stroke 2.5, round caps and joins, `stroke="currentColor"`, one mark at every size. Its box is the number's line box, a square of the number's font size, in the same slot, so nothing shifts when the room ends.

> Big screen rail: on the "Players" heading's own 28px line, right-aligned over the score column, 18px at 1920 and 16px at 1280

> The big screen's Forfeited pill takes the Locked pill's place, size and scale, gray in place of red: [...] dark `gray-800` with `gray-300` (9.97:1). 14px/600 at 1280; 20px/600, padding 3px 12px, radius 10 at 1920

> A forfeited entry keeps its place in the live scoreboard and ranks by score in the game over standings and the ended rail, greyed as a locked entry is [...] Forfeited and locked at once shows Forfeited only. The podium carries no tag

> Bot mark (v8): the Lucide-style "bot" glyph (a rounded head with an antenna, two eyes and two ears), inline stroke SVG, 24 viewBox, stroke 2 (2.4 at 11px), round caps and joins, `stroke="currentColor"`.

Bot mark sizes: "Big screen waiting pills: 26px at 1920 (30px names), 22px at 1280 (24px names), 18px on the small pill"; "Big screen rail scoreboard rows: 26px"; "Big screen announcement band (Claiming, Correct): 44px inline in the 60px headline"; "Big screen ended headline: 72px between the name and "wins", in secondary text"; "Big screen podium: 30px under the first place's 36px name, 26px under the 30px names".

### Waiting: pills and option lines

> The small pill: 34px tall, 20px semibold text on a 28px line, padding 3px 16px, radius 12, 10px between its parts, dot 14px, bot mark 18px, ✓ 18px, [...] 6px between pills across and down (4 rows are 154px). Not-ready pills keep secondary text

> Only the name gives

> Hide scores line (v13, ticket 109): "Scores are hidden until the game ends" with the same eye-off mark beside it

> Deck waiting line (v14, ticket 110): "The deck shows as beginning, middle or end" with the marker in its scale form as its mark: three hollow steps, no lit one, edge and fill in the line's own text color, so it reads at the text's 4.5:1 and implies no level.

> Win by 2 line (v28, ticket 242): "First to 5, and a win needs a 2-point lead" with a double chevron-up as its mark: two strokes, `M6 12l6-6 6 6` and `M6 19l6-6 6 6` on a 24 grid, `currentColor`, round caps, `aria-hidden`.

> Big screen hero: 16px on a 22px line, semibold, primary text, an 18px mark

> Waiting lines: Hide scores, Deck levels, then "First to 5, and a win needs a 2-point lead", the newest last; each shows only with its option, so a room carries one, two or three.

The TV has no Start game button and no add-bot tile, so it has more room than the big screen: use it for larger option lines and pills where the four sizes allow. 16px is small at 2 m.

### Deck line

> Deck level line (v14, ticket 110): in a Deck levels room, "Deck:" in secondary text, the level word, then the marker, in the slot "N cards left in the deck" has in other rooms, in every layout. No transition between levels is drawn

| Place | "Deck:" | Level word | Marker | Row it sits in |
|---|---|---|---|---|
| Big screen, top right | 20px, secondary | 30px display type, bold, primary | 10px bars | the 36px row, right-aligned, as the count's |

> Deck level marker (v14, ticket 110): three bars side by side, ascending, so it reads as a stair and a level; one, two or three lit for beginning, middle, end. A lit step is solid, filled with primary text; an unlit step is hollow, an edge in `gray-500` and no fill.

| Place | Bars | Heights | Edge | Radius | From the words |
|---|---|---|---|---|---|
| Big screen | 10px wide, 5px apart | 14, 22, 30px (30px in the 36px row) | 2.5px | 3px | 12px |

### Forfeit notice

> Band panel (`games/_announcement`): the band panels' shape, the flag circle first, then the headline in Bricolage 700, the name in primary text and " forfeited" in body text, left-aligned. The name breaks at its own spaces and the headline never takes a third line

| Band | Height | Padding | Radius | Circle | Flag | Gap | Headline |
|---|---|---|---|---|---|---|---|
| Big, 1280 wide | 144px | 0 32px | 24 | 72px | 32px | 24px | 48px on 1.05, balanced, at most 2 lines |
| Big, 1920 wide | 144px | 0 32px | 24 | 96px | 40px | 24px | 60px on 1.05, at most 2 lines |

> Dark `gray-900` fill with a 2px `gray-800` edge [...] The name in primary text (dark `gray-50`, 16.98:1 on `gray-900`; [...]), "forfeited" in body text (dark `gray-300`, 12.04:1; [...]). None of red, green, purple, yellow, violet, blue or cyan

> dark a `gray-800` circle with a `gray-400` flag (5.78:1)

### Podium

> The podium rank sits on a `gray-950` (`#030712`) chip with white text, 20.13:1, the same in both themes and on every preset; the bar stays the player's color at 85% (`background-color: <hex>D9`).

> The chip: font size the rank's size as built (48, 36 and 36px from 900px tall, 30, 24 and 24px under 900px, 22px on small windows), weight as built, line-height 1, padding 0.12em 0.32em, radius 0.3em, centred in the bar at the built top offset (16px, 8px under 900px tall).

> A tie for first: both chips read 1, and neither shows the ★

### Form parts

> Room not found: "Room not found" in `red-400` under the code field, the field empty with a `red-500` border

The room code field's text: "display face, 24px, weight 700, letter-spacing 0.24em, tabular figures". Card colors is the segmented control of the roles table. **Show the room** is the primary button, `blue-600` with white text in display type. All three grow for a TV.

### Boards to start from

References for look and wording, not to be changed: `notice-big1080-dark` and `claim-big-dark` (playing at 1920, the latter's cards still ringed in the caller's color), `result-big-timeup-dark` (red border, Color-blind, 1280×800), `hide-big-correct-dark`, `deck-big-play-dark`, `win-big-wait720-dark` (waiting at 1280×720 with three option lines), `back-big-ended-1920-dark` (ended, dark; its podium rank has no chip yet, see `rank-big-ended-light`), `forfeit-big-light` (its callout has the dark pills), `top-landing-d-dark` (the dark form card and field).

Big screen sizes, for comparison: a 416px rail, 40px padding, 24px gaps, a 144px band, a 36px deck row, 171×240 cards at 1920×1080. With the 5% margin a TV has less room than that at 1280×720, so the big screen's px cannot all carry over.

## Boundaries

- Change no board that exists. This brief names none for redrawing: the boards above are references, and where one differs from the rules quoted here, the rules win. For the big screen itself the code is the truth
- Draw only the two TV pages. The big screen, the player screens and the landing do not change
- No control, link, button, footer or settings gear on the room's screen, not even a small one
- Do not change the words quoted from the spec. A wording you find wrong goes under Open questions
- No light theme, no portrait layout, no motion but opacity
- For a built screen, the redrawn board is the truth. Neither TV page is built yet
- Follow the return format even when a heading has nothing under it

## The return

At the end of the work, answer with exactly this. Write `None` under a heading with nothing in it. Begin with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

```
Design return for tickets 257.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Under New or changed rules, include the table of sizes in `vw` and `vh` with their px at 1920×1080 and 1280×720, the card units of the borders, outline and gaps, and the spare px at 1920×1080, 1920×980, 1536×780 and 1280×720.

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
