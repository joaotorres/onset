Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md version 20, 2026-12-10.

# Design brief: a bot's name beside its level control on the host's roster (ticket 199)

## Context

Onset is a real-time multiplayer game of Set. Each player plays on their own **player screen** (a phone or a computer); a shared **big screen** is optional. Before play a room is **waiting**: every player screen shows a roster of who is in. The **host** (the browser that created the room) can add **bots**, players Onset plays itself at Easy, Medium or Hard. On the host's own player screen each bot's roster row carries two host-only controls: the **level control** (a bordered button showing the bot's level as a word; each tap moves it Easy, Medium, Hard, Easy) and the **remove control** (an "x" icon button).

Ticket 198 will build the level control as design system v20 draws it (boards `lvl-wait-p8-dark`, `lvl-wait-l7-light`). There, a bot's name is cut to one to three letters plus an ellipsis ("Ea…", "M…") in portrait, landscape and computer, because the row's other parts (dot, bot mark, ✓, level control, remove control) never shrink. This ticket asks to give the bot's name more room.

Glossary terms these screens show or name:

- **Player screen**: one player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote. Never "controller", "phone" or "remote"
- **Host**: the browser that created a room. The player who joins from that browser is recorded only so their player screen shows the add-bot control, the level controls and the remove controls
- **Bot**: a player Onset plays itself, added (and removed) by the host while the room is waiting, at Easy, Medium or Hard, its level changeable until play starts. Never "AI", "computer" or "CPU"
- **Level control**: the host's button on each bot showing its level, each tap moving it to the next (Easy, Medium, Hard, then Easy again) in a waiting room. Never on a person, and gone once play starts. Never "level picker" or "difficulty switch"
- **Remove control**: the host's button on each bot, removing that bot in one tap with no confirmation. Never "kick", "delete button" or "close button"
- **Bot mark**: the small bot glyph after a bot's name wherever a player's name shows. A screen reader reads it as "bot", so a bot reads apart from a person who named themselves "Easy bot". Never "bot icon" or "bot badge"
- **Add-bot control**: the host's three buttons, Easy, Medium and Hard, each adding one bot. Disabled, with "Room full", once every color is taken
- **Ready vote**: the vote each person casts to start a room (I'm ready). A bot casts none: it counts as voted from the moment it joins

## What to design

One screen, **Player screen, Waiting, the host's own screen** (ticket 199), at the three layouts the spec names. Decide how a bot's roster row gives its name more room, then draw the screen with it. Six boards at most; these three are the brief:

1. **Portrait 375×667, dark.** Host, 8 players with 3 bots (Easy bot, Medium bot 2, Hard bot), the add-bot control disabled with "Room full", I'm ready, one bot's level control keyboard-focused. No page scroll. In a callout beside the frame: a bot row at rest, with its level control focused, in both themes, for each of Easy, Medium and Hard, so the name room beside each level word shows
2. **Landscape 667×375, light.** Host, 7 players with 2 bots, the add-bot control enabled. No page scroll
3. **Computer 1024×640, dark.** Host, 7 players with 2 bots, one level control hovered and one focused. No page scroll. In a callout: the computer bot row at rest, hovered and focused in light

States: the roster has no loading, empty or error state of its own, and the level control and remove control have none (no pressed, pending, disabled or error look, Components below). The states that matter here are at rest, hover (computer only) and keyboard focus, each in both themes, and the longest bot name, "Medium bot 2" beside Medium. Other players' screens show no controls and stay as drawn: no board. The big screen is not part of this ticket: a bot's pill there already shows its whole name.

No Favicon board: the design system has no `Not designed yet.` Favicon section.

Board names: `name-wait-p8-dark`, `name-wait-l7-light`, `name-wait-c7-dark`, self-contained like the v20 `lvl-*` boards. On the canvas: a title note for ticket 199 and the boards in a new row below the last one (`t193-194-lvl` and its boards at y 65470 and 65750).

### The choice to make

The design tool decides the fix; the user overrides later if needed. The request offers two examples, and v20's open question (quoted below) costs them: the bot mark inside the level control (about 20px back) or no ✓ on bot rows (about 17px back). **Each of those changes a sentence of the spec** (Spec facts below: "Bots sit in the roster with their bot mark and ✓"; the bot mark "beside the name", "right after its name everywhere a player's name shows"). Prefer a fix that keeps every quoted spec sentence, if one gives the name real room (for example a smaller level control, such as a shorter level label or a level glyph whose accessible name stays the spec's, the bot's controls on a line of their own within the row, or the row's parts packed tighter) and keeps the no-scroll rule at the three windows. If the best fix needs a spec sentence changed, draw it, and put it under "Decisions the spec does not cover" as a proposed spec change, naming the sentence and the within-spec option you passed over, so triage settles it.

## Spec facts

All from `SPEC.md`.

**§8 Player screen (`/games/:code/controller`)**

- "Full height, no page scroll."
- "Waiting and game over keep a header with dot, name and score, since their bodies already list every player."
- "**Portrait** (narrower than tall, under 1024px wide) ... **Landscape** (wider than tall, under 1024px wide): three columns ... **Computer** (1024px wide and up, Tailwind `lg:`)"
- 1. Waiting: "\"You're in\", a two-column roster with \"you\" and ✓ marks, then **I'm ready** (the ready vote, §5 `POST /games/:code/ready`). Once voted: \"Ready ✓ · waiting for n more\", n counting people only, since a bot is always ready. ... A bot in the room counts as a player here, so a person with a bot can vote and play (AI opponent). Bots sit in the roster with their bot mark and ✓."
- "On the host's own player screen (the player who joined from the host browser, §4 `host_player_id`) the waiting screen also carries the **add-bot control** (AI opponent), and each bot in the roster a **level control** (AI opponent, Changing a bot's level) and a **remove control** (AI opponent, Removing a bot). Other player screens show the bots, not the controls."
- "Every player's waiting screen also carries the **invite**" (the room code, Copy link or Share link, Show QR, Show on a big screen →).
- "With 8 players and the invite, and on the host's screen the add-bot control, the level controls and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640. The exact layout comes from the design pass."

**Shared: 4. Data Model** (`Player` validations): a name is at most 20 characters, unique in the room case-insensitively.

**AI opponent > Adding a bot**

- "**Name and color**: \"Easy bot\", \"Medium bot\", \"Hard bot\"; a second bot at the same level is \"Easy bot 2\", and so on, so names stay unique (§4)."
- "**Ready at once**: a bot counts as voted in the ready vote from the moment it joins, so its ✓ shows at once."
- "**Shown everywhere a player is**: the waiting roster and pills, both scoreboards, the standings, the podium and the announcements ..., with a bot mark beside the name. The mark is not decoration: it reads \"bot\" to a screen reader (`role=\"img\"`, `aria-label=\"bot\"`), so \"Easy bot, bot\" is heard in every list, pill, row and announcement, and a person who named themselves \"Easy bot\" still reads apart from a bot. The control's look, where it sits on each screen and the bot mark come from the design pass"

**AI opponent > Changing a bot's level**

- "**Who and where**: the host ... with the level control on each bot beside its remove control: its pill on the big screen's waiting state and its row in the waiting roster of the host's own player screen (§8)."
- "**The control**: one button showing the bot's level, Easy, Medium or Hard; one tap moves it to the next, Easy to Medium to Hard and back to Easy, so there is no level picker to open or close ... The control does not change while the request is on its way: the broadcast shows the new level (§7). Its look comes from the design pass"
- "**Accessible name**: \"Change Easy bot to Medium\", the bot's name and the level a tap gives, so it follows the bot's name and level as they change"
- "**When**: only while the room is waiting, as adding and removing; once play starts the control goes."
- "**What changes**: the bot's level (`bot_level`, §4) and its name, which takes the lowest free name of the new level (Adding a bot above), so \"Easy bot\" becomes \"Hard bot\", or \"Hard bot 2\" when a \"Hard bot\" is in the room. Its color stays, it stays ready, and its place in the join order stays, so it keeps its place in every list."
- "**Keyboard focus**: each level control carries a stable `id` named for its bot's id, never its name or level (§7, Hooks), and stays on screen after the redraw, so a keyboard user's focus stays on it and repeated presses of Enter step through the levels"

**AI opponent > Removing a bot**

- "**Who and where**: the host ... with the remove control on each bot: its pill on the big screen's waiting state and its row in the waiting roster of the host's own player screen (§8). ... Its accessible name is \"Remove Easy bot\", the bot's name after \"Remove\"; its look comes from the design pass"
- "**At once, no confirmation**: one tap removes the bot, because adding it back is one tap too."

**Shared: 7. Realtime > Hooks that must survive any markup change**

- "**Keyboard focus survives a redraw.** ... every button, link and form field inside a hook root carries a stable `id` ... A control that a broadcast redraws ... keeps the keyboard focus while it is still on screen and enabled"

**Shared: 10. Cards and visual system > Visual system**

- "**Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size"
- Meaning colors: "green | ready, correct ..., start, play again"; "red | wrong claim ..., timeout, lockout, and Delete account"

## Design rules, quoted verbatim from docs/design-system.md v20

### Shared: Themes (v6), the roles these rows use

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Green (✓, all the same, Right: +1) | `green-400` | `green-700` | 4.80:1 |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |

### Shared: Rules added in v6

- Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)

### Shared: Rules added in v8

- A bot shows the bot mark (Components > Bot mark) right after its name everywhere a player's name shows: big screen pills, rail scoreboard rows, the announcement band, the ended headline and the podium; player screen roster, play scoreboard chips and rows, the status panel (the Set found panel since v19, which replaces the found-set banner), the winner line and the standings. It comes after "you" where both show, and before the ✓, the Locked tag and the score, so it never moves those
- The mark takes secondary text (`gray-400` dark, `gray-600` light); on a claim-filled entry (`yellow-400`) the entry's `gray-950` text; in a band the band's name color
- Room for ticket 48's remove control: on a bot's big screen pill, after the ✓ (pills are content-sized and wrap); on a roster row, after the ✓ at the row's right end, where it truncates the name further rather than moving anything. Drawn in v10 (Components > Remove control)

### Shared: Rules added in v10

- The remove control (Components > Remove control) sits on a bot's big screen pill and on a bot's row in the host's own waiting roster, last after the ✓, nowhere else, never on a person. It exists only while waiting, so it never moves SET!, the pill slot or the board. It is never red or green, in any state: red means wrong or locked, green means ready
- On a pill or a roster row the name is the only part that gives: it truncates with an ellipsis (`min-width: 0`, one line) while the dot, the bot mark, the ✓ and the remove control are `flex: none` and always show in full. v20: the level control joins them, between the ✓ and the remove control (Shared: Rules added in v20)
- The remove control's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), so a tap on a phone leaves no stuck hover look

### Shared: Rules added in v20

- The level control (Components > Level control) sits on every bot's big screen pill and on every bot's row in the host's own waiting roster, after the ✓ and before the remove control, never on a person. A bot's pill or row reads dot, name, bot mark, ✓, level control, remove control. It exists only while waiting, as the remove control, so it never moves SET!, the pill slot or the board
- The level control is `flex: none` with the dot, the bot mark, the ✓ and the remove control: the name is still the only part that gives (Shared: Rules added in v10). It is never red or green, in any state: the level is a setting, not a result
- The level control's hover look applies only where the device hovers (`@media (hover: hover)`), the v10 rule; its focus look is on every screen
- The level shows twice on a bot, in its name ("Easy bot") and in the control (Easy): the name says which bot it is, the bordered button what a tap changes, and both change together
- The host's roster rows, portrait and landscape: the gap between a row's parts goes from 8px (portrait) and 7px (landscape) to 6px, on every row, a person's included, to give a bot's name back part of what the level control takes. Row heights and the gaps between rows are unchanged
- Boards `auto-menu-p-dark`, `lvl-landing-d-light`, `lvl-landing-p-dark`, `lvl-big-720-dark`, `lvl-wait-p8-dark`, `lvl-wait-l7-light`, self-contained, imported by none. They win over the older landing boards for the A bot choice and the page's height, over the `bot-*` boards for a bot's pill and row, and over `SettingsMenu` for a logged-in menu on those pages

### Components > players/controller/_roster

- `players/controller/_roster` (v2): the Waiting roster, two columns, each a dot, the name, "you" for the player and a `green-400` ✓ once ready. v8: a bot's row carries the bot mark after the name, and its ✓ from the start. v10: on the host's own screen a bot's row ends with the remove control after the ✓ (Components > Remove control); the name truncates further, no row height changes. v20: on the host's own screen a bot's row carries the level control between the ✓ and the remove control (Components > Level control), and the gap between a row's parts is 6px on every row in portrait and landscape (was 8px and 7px); the name truncates hard there (Open questions)

### Components > Bot mark

- Bot mark (v8): the Lucide-style "bot" glyph (a rounded head with an antenna, two eyes and two ears), inline stroke SVG, 24 viewBox, stroke 2 (2.4 at 11px), round caps and joins, `stroke="currentColor"`. Not decorative: it is the one sign of a bot that does not rely on the name, so it carries accessible text (what it reads: SPEC, AI opponent). Its color and place: Shared: Rules added in v8. Contrast, as a graphic (3:1 bar):
  - `gray-600` light: 7.56:1 on white, 7.23:1 on `gray-50`, 6.8:1 on the `gray-100` own row
  - `gray-400` dark: 7.8:1 on `gray-950`, 6.8:1 on `gray-900`, 5.6:1 on the `gray-800` own entry
- Sizes, per place; the gap to the name is the row's own (4 to 12px):
  - Player screen waiting roster: 14px portrait, 13px landscape, 16px computer

### Components > Remove control

- Glyph: the Lucide-style "x" (`M18 6 6 18M6 6l12 12`), inline stroke SVG, 24 viewBox, stroke 2.5, round caps, `stroke="currentColor"`, `aria-hidden="true"`: the same weight as the add-bot control's "+", so add and remove read as a pair
- Accessible name: `aria-label="Remove Easy bot"`, the bot's name after "Remove"
- Place: last in the pill or row, after the ✓. A bot's pill reads dot, name, bot mark, ✓, remove control; since v20, dot, name, bot mark, ✓, level control, remove control (Components > Level control). On a roster row the ✓ keeps its `margin-left: auto` and the control follows it
- Box and hit area: a square, transparent at rest, that is both the hit area and what hover and focus draw on, `flex: none`, every size at least 24×24 CSS px (WCAG 2.2 AA, 2.5.8). The negative vertical margins keep a pill at its height; the negative right margin lets the box overhang the pill's padding or the row's right end by its own inner padding, so the glyph sits where the text edge would (on a roster row it ends where a person's ✓ ends):

  | Place | Box and hit area | Glyph | Radius | Margin |
  |---|---|---|---|---|
  | Host's player screen, portrait (28px rows) | 28×28 | 14px | 8 | `0 -7px 0 -6px` |
  | Host's player screen, landscape (26px rows) | 26×26 | 13px | 8 | `0 -6px 0 -5px` |
  | Host's player screen, computer (36px rows) | 32×32 | 16px | 8 | `0 -8px 0 -4px` |

  - The phone rows have no room for a 44px target: the roster rows are 28px and 26px tall, 6px and 4px apart, and the control takes the row's full height. The 36×36 control on a 24px pill is derived from the table, not drawn: boards draw the 28×28 and the 44×44
  - Resting: no fill, the glyph in secondary text. Dark `gray-400` `#9CA3AF`: 6.99:1 on `gray-900` (big screen pill, computer roster panel), 7.93:1 on `gray-950` (portrait and landscape roster). Light `gray-600` `#4B5563`: 7.56:1 on white (big screen pill, computer roster panel), 7.23:1 on `gray-50` (portrait and landscape roster)
  - Hover (the big screen and the computer player screen only, none on phones): the box fills with Raised, borderless and the glyph goes to primary text. Dark `gray-800` `#1F2937` fill, glyph white on the big screen (14.68:1), `gray-50` on the player screen (14.05:1). Light `gray-200` `#E5E7EB` fill, glyph `gray-900` `#111827` (14.33:1)
  - Keyboard focus: the 2px `blue-500` outline at 2px offset on the box, glyph as resting. The ring is 3.68:1 on white, 3.52:1 on `gray-50`, 4.83:1 on `gray-900`, 5.48:1 on `gray-950`. On the small pill (34px tall) and on the roster rows the ring passes the pill's or row's edge by 1 to 4px into the gap between rows; nothing moves
  - Pressed, pending, disabled: none. The action answers 204 and the broadcast removes the bot, as the add-bot control. No error state: a refused or stale removal shows nothing

(Only the player screen rows of the table are quoted; the big screen rows do not change.)

### Components > Level control

- Level control (v20, ticket 194): one `<button>` holding the bot's current level as a word, Easy, Medium or Hard, on a bot's big screen pill and on a bot's row in the host's own waiting roster, between the ✓ and the remove control; never on a person. Rules: Shared: Rules added in v20. What a tap does (Easy to Medium to Hard and back), its accessible name ("Change Easy bot to Medium") and its stable `id` (`bot-level-<id>`): SPEC, AI opponent, Changing a bot's level
  - Look: 1px strong border, no fill, body text, weight 600, `white-space: nowrap`, `flex: none`
  - Hover (hover devices only): the raised borderless fill (dark `gray-800`, light `gray-200`) and primary text, the border unchanged
  - Keyboard focus: the 2px `blue-500` outline at 2px offset
  - Pressed, pending, disabled, error: none. Never red or green. The broadcast shows the new level and the new name, as the add-bot control's broadcast shows a bot
  - Sizes:

  | Place | Height | Text | Side padding | Radius |
  |---|---|---|---|---|
  | Big screen pill, 30px names (1920×1080) | 44px | 22px | 14px | 10 |
  | Big screen pill, small size (20px names) | 28px | 16px | 9px | 8 |
  | Host's player screen, portrait (16px names) | 24px | 12px | 6px | 6 |
  | Host's player screen, landscape (15px names) | 22px | 12px | 5px | 6 |
  | Host's player screen, computer (18px names, 36px rows) | 32px | 14px | 8px | 8 |

  - The 24px-name pill (under 1080px tall, from 820px) is not drawn: the build steps between the two big screen rows as the remove control's table does
  - Boards `lvl-big-720-dark` (big screen 1280×720, dark, 8 long names with 3 bots, Room full; the control at rest, hovered and focused in both themes and a bot pill at 1920×1080 in a callout), `lvl-wait-p8-dark` (portrait, dark, host, 8 players with 3 bots, Medium bot 2's control focused), `lvl-wait-l7-light` (landscape, light, host, 7 players with 2 bots; the computer row at rest, hovered and focused in both themes in a callout)

### Screens > Player screen, Waiting (tickets 10, 47, 48)

- Landscape and computer put the roster and the invite side by side
- Host's screen (v8): the add-bot control's row right under the roster, before the invite in portrait, in the roster column in landscape and inside the roster panel on computer; no page scroll with 8 players in portrait and 7 in landscape and computer (the two-column roster is 4 rows at 7 as at 8). Boards `bot-waiting-p-alone-light`, `bot-waiting-p8-dark`, `bot-waiting-l7-dark`, `bot-waiting-c7-light`. Other players' screens: the roster as those boards draw it, bots with their mark and ✓, and no add-bot row (the roster runs straight into the invite)
- Remove control on the host's roster (v10, ticket 48): a bot's row ends dot, name, bot mark, ✓, remove control (Components > Remove control); the name truncates further, nothing else moves and no row height changes. In portrait (a 164px column) "Easy bot" and "Easy bot 2" still show whole and "Medium bot 2" is cut ("Medium bo…"). No page scroll with the controls: boards `bot-remove-p8-dark` (375×667, 8 players with 3 bots, I'm ready, add-bot control disabled with "Room full", one remove control focused), `bot-remove-l7-light` (667×375, 7 players with 2 bots, add-bot control enabled) and `bot-remove-c7-dark` (1024×640, 7 players with 2 bots, one remove control hovered and one focused). Other players' screens: no remove control and no add-bot row, bots with their mark and ✓ as the v8 boards draw them (no board)
- Hide scores (v13, ticket 109): ... Landscape and computer, derived from `bot-waiting-l7-dark` and `bot-waiting-c7-light` (7 players, host): landscape's left column has 345px (375 − 6 − 24); the header 32, "You're in" 24, the roster 116, the add-bot row 40, I'm ready 50 and four 10px gaps make 302, so 43px are free and the 12px/16px subtitle, 4px under the title, costs 20px: 23px left, one line (about 252px of the column's 327px). Computer: the roster panel's inner height is 416px; "You're in" 36, the roster 168, the add-bot row 48, I'm ready 56 and three 18px gaps make 362, so 54px are free and a 16px/22px subtitle, 6px under the title, costs 28px: 26px left, 322px wide in a 454px panel. Neither Waiting screen scrolls
- Player screen Waiting, Deck levels (v14, ticket 110): ... Board `deck-waiting-p8-light` (375×667, light, host, 8 players with 3 bots, voted, add-bot control disabled, remove controls as v13, both options on): two lines under "You're in", 4px under the title and 2px apart, the body gap 12px for a body of 549px of 553px, no page scroll. Derived, not drawn: landscape (from `bot-waiting-l7-dark`) has 43px free in the 345px column, the first line costs 20px (4 + 16) and the second 18px (2 + 16), so 5px spare (3px with a 4px gap between the lines), each line one line of about 275px of 327px; computer (from `bot-waiting-c7-light`) has 54px free in the 416px panel, the first line costs 28px (6 + 22) and the second 24px (2 + 22), so 2px spare, one line each of about 358px of 454px, the thinnest margin of any screen: a build must add no pixel to that column. A third line on any Waiting screen would not fit
- Level control on the host's roster (v20, ticket 194; Components > Level control): a bot's row reads dot, name, bot mark, ✓, level control, remove control, on the host's own screen only; other players' screens show a bot's level in its name alone. The gap between a row's parts is 6px on every row (was 8px portrait, 7px landscape). Only the name gives: in the 164px portrait column a bot's name has about 40px beside Easy and Hard (two letters, "Ea…") and about 28px beside Medium (one letter); landscape's 157px column a little less; computer's 216px column 40px to 55px (Open questions). No row height changes and no Waiting screen scrolls. Boards `lvl-wait-p8-dark` (375×667, dark, host, 8 players with 3 bots, add-bot control disabled with "Room full", Medium bot 2's control focused) and `lvl-wait-l7-light` (667×375 in a 1367px board, light, host, 7 players with 2 bots, add-bot control enabled; a callout draws the computer row at rest, hovered and focused in both themes)

Note on the two "..." above: they cut the Hide scores and Deck levels sentences down to the height budgets, which hold in a Hide scores or Deck levels room too: a fix that makes a bot's row taller must still fit those rooms' Waiting screens, the computer's 2px spare included.

### Open questions (the one this brief answers)

- Bot names on the host's phone and computer rosters (v20, ticket 194): beside the level control a bot's name has about 40px in portrait (two letters, "Ea…"), about 28px beside Medium (one letter) and 40px to 55px on computer, so the host tells bots apart by their color and level word, not their name. Two fixes, neither drawn, each changing an existing rule: the bot mark inside the level control (about 20px back to the name; changes the v8 and v10 part order) or no ✓ on bot rows, since a bot is always ready (about 17px back; changes the v10 rule that the ✓ always shows). Drawn as the rules stand; asked on ticket 194 as a Design question

### Changed since the boards

None. The canvas was last handed off at v20, the design system's current version.

## Boundaries

- Change no existing board. Draw the three new boards above; `lvl-wait-p8-dark` and `lvl-wait-l7-light` stay as v20's record, and your boards win over them for a bot's roster row once the design entry lands
- The level control is not built yet (ticket 198 builds it from v20); the rest of the host's Waiting screen is built, and its boards (`bot-remove-*`, `lvl-wait-*`) match the code. Change only the bot's row: the header, "You're in", the add-bot row, I'm ready, the invite and the footer stay as drawn
- The big screen, other players' screens and every playing state are out of scope
- A fix that changes a spec sentence quoted above, or what a screen reader hears, is a proposal (see The choice to make), not a given

## The return

When the design is done, return exactly this, writing `None` under a heading with nothing in it. Begin the return with the `Design return` line itself: no command such as `/request` or `/design-entry` before it, since a pasted command does not run.

```
Design return for tickets 199.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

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
