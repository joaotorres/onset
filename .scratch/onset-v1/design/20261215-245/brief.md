Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md version 28, 2026-12-15.

# Design brief: the forfeit notice (ticket 245)

## Context

Onset is real-time multiplayer Set: each player plays on their own **player screen** (a phone or a computer), and an optional **big screen** (a TV or laptop the table can see) shows the board, the scores and an announcement band. Version 27 drew **Forfeit**: a person may stop playing mid-game, their score frozen, and the others play on. Today nobody else is told, except a greyed scoreboard row with a Forfeited tag. This round draws the short notice "Alex forfeited" that the others see for 5 seconds: on the big screen as a panel in the announcement band, on every other player screen as a panel in the status slot.

Glossary terms these screens show: **Player screen**, **Big screen**, **Forfeit** ("A person stopping play before the game ends ... It lasts one game"; never "concede", "resign", "quit" or "leave"), **Bot** (never forfeits), **Lockout**, **No Set call**, **Refusal**, **Found Set**, **Hide scores**, **Theme** (light and dark), **Card colors** (Classic and Color-blind).

## What to design

Six boards, each self-contained, imported by none. Use the canvas's existing boards for everything the notice does not touch (see Boundaries). "Alex" stands for any forfeiter; a 20-character name means one such as "MAXIMILIANO WOLFGANG".

1. **`notice-big-light`**: big screen, 1280×800, light, playing, idle (no claim, no call): the announcement band (144px) shows the Forfeited panel, "Alex forfeited"; Alex's rail row greyed with the Forfeited pill. Callout: the same band in dark, and the panel with a 20-character name at 1280 wide, kept within two lines.
2. **`notice-big1080-dark`**: big screen, 1920×1080, dark, playing, idle, the band's Forfeited panel; callout of the panel in light at 1920.
3. **`notice-small-big-p-dark`**: big screen on a small window, portrait P1 375×667, dark, playing: the compact band (144px) with the Forfeited panel. Callout: landscape L1 667×375, light, its 80px band with a 20-character name cut with an ellipsis on the first line.
4. **`notice-p8-dark`**: player screen, portrait 375×667, dark, 8 players, idle (the viewer in play): the 64px status slot shows the notice with Alex's dot; SET! and No Set unchanged under it; Alex's chip tagged Forfeited. Callout: the light notice, a 20-character name, and the notice beside the Forfeited state on a forfeited viewer's portrait screen.
5. **`notice-l-light`**: player screen, landscape 667×375, light, idle: the notice in the 144×104 slot. Callout: dark, and the forfeited viewer's landscape screen (notice above the Forfeited state).
6. **`notice-c-dark`**: player screen, computer 1024×640, dark, the viewer has forfeited (the Forfeited state in place of SET! and the pill slot) and another player's notice shows in the 248×76 slot. Callout: the light notice on an in-play idle computer screen.

States, for both places:

- **Default**: the idle band or idle status slot shows the notice for 5 s from the forfeit.
- **Kept out**: a running claim, No Set call, refused block, found Set or Wrong / Time's up result keeps the place; on a player screen the viewer's own lockout panel too. Nothing to draw: those panels show as built, and the notice takes the place for what is left of its 5 s once they end. Say in the return whether a callout is needed.
- **Hide scores room**: the notice carries no number, so it is unchanged. No board needed.
- **End**: the place goes back to the empty-band text or the empty idle slot. A fade, if you give it one, is your call (see the spec facts).
- No loading, empty or error state: the notice is not an action and sends nothing.

No Favicon board: `docs/design-system.md` has no `## Favicon` section saying `Not designed yet.`

## Spec facts

### SPEC, Forfeit

- "**The notice** (ticket 245): a forfeit that does not end the room is announced to the others, "Alex forfeited", for `Game::RESULT_TIME` (5 seconds) from the player's `forfeited_at`: on the big screen as the announcement band's Forfeited panel (§8 Big screen, Announcement band) and on every other player screen, a forfeited one's included, as a panel in the status slot with the forfeiter's dot (§8 Player screen, Forfeit), each read out by a screen reader through the screen's live region (§8 Views & UX, Announcements). It is the quietest thing either place shows: it takes the band or the status slot only where they would otherwise show nothing of the room's (the band's empty-band text, the idle status slot), so a claim, a No Set call, the refused block, a found Set and a Wrong or Time's up result keep the place, and the notice shows for whatever of its 5 seconds is left once they end; a claim or a No Set call started meanwhile takes the place at once. On the player screen a player's own lockout panel keeps the slot too. Two forfeits within 5 seconds: the later one shows, from its own `forfeited_at`. A forfeit that ends the room has no notice: the game over screens show at once, as for any end, the forfeiter's Forfeited tag in the standings saying who. The forfeiter's own screen shows the Forfeited state, never the notice of their own forfeit. ... Its look comes from the design pass."
- "**Who**: a person in play, while the room is `playing`. Not a bot, which never forfeits"
- "**The forfeiter's screen**: stays in the room and keeps updating: the board (read-only), the scoreboard and the deck line, as for everyone. In place of SET! and the pill slot it shows the **Forfeited** state ... The status slot keeps showing the room's panels (someone claiming, a No Set call, a found Set) without their actions."
- "**Everyone else's screens**: the forfeiter's scoreboard row, on the big screen and every player screen, keeps its place by score, greyed with a **Forfeited** tag in place of any Locked tag"

### SPEC, §8 Big screen (`/games/:code`), Announcement band

- "**Announcement band**: always 9rem tall from 1280×720 up, shorter only on short windows (Small windows, below), so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen." Otherwise one tinted panel:"
- "Forfeited (ticket 245): "Alex forfeited", the headline alone, for `Game::RESULT_TIME` from the forfeit, and only where the band would otherwise show the empty-band text: every panel above keeps the band, and the notice takes the rest of its 5 seconds once they end (Forfeit, The notice). A bot never forfeits, so it carries no bot mark. Its tint and look come from the design pass; no red, green or purple, which say a claim's result and No Set. A fade, if the design gives it one, runs from `forfeited_at`, on the player screen's notice too (§10 Visual system, Animations keep their clock). No number, so a Hide scores room shows it as it is."
- Refused, for comparison: "The name is truncated with an ellipsis so the headline stays within two lines at 1280px wide."

### SPEC, §8 Big screen, Small windows

- "a name that does not fit truncates with an ellipsis, as the rail's rows do, the band's included, so each band panel's headline stays within two lines"
- "The announcement band keeps one fixed height on a window, so the grid never jumps, but steps down on short windows"
- "no page scroll, the cards shrinking to fit (§10, Component); nothing overlaps; no line breaks inside a word"

### SPEC, §8 Player screen (`/games/:code/controller`)

- "**Forfeit**: ... When another player forfeits and the game goes on, the status slot shows the forfeit notice, "Alex forfeited" with their dot, for 5 seconds where it would otherwise be empty (idle, and a forfeited player's screen with nothing running), in every layout (Forfeit, The notice); SET! and the pill slot stay as they are under it. Its look comes from the design pass."
- "With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit."
- "Other players' wrong claims and time's ups show on the scoreboard (their Locked tag and score) and as the red border on their picks, with no banner or panel."

### SPEC, §8 Views & UX, Announcements

- "**A forfeit** is read on both screens as its notice shows (ticket 245): "Alex forfeited" on the big screen and every other player screen while the notice holds the band or the status slot, so a notice kept out by a running claim or call is read when it takes the place, and not at all when its 5 seconds end first (Forfeit, The notice)"
- "Each game screen holds one live region, `role="status"` ... rendered once with the page, outside every broadcast target ... which is why the panels inside `#controller_status` and `#announcement` carry no live role of their own, so nothing is read twice." So the notice panel itself carries no `role="status"`.

### SPEC, §8 Views & UX, Reduced motion

- "When the device asks for reduced motion (`prefers-reduced-motion: reduce`), nothing the app renders moves ... Fades that only change a colour or an opacity move nothing and stay"

### SPEC, §10 Visual system, Animations keep their clock

- "Every room update replaces whole regions (§7), and a replaced element starts its animation again, so the three one-shot animations run from the moment the server stamped for what they show, never from the render"

## Design rules (quoted from docs/design-system.md v28)

### Shared: Themes (v6), text roles

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Muted ("Room CODE" in the player screen's top row, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |

### Shared: Themes (v6), tinted panels (the rows nearest the notice)

| Panel | Dark | Light |
|---|---|---|
| Refused status panel | `gray-900`, `purple-500`, `gray-300` text | white, `purple-600`, `gray-700` text |
| Set found panel (v19, replaces the found-set banner) | `green-950`, `green-500` border, name primary text, "found a Set" `gray-300`, +1 `green-400` | `green-50`, `green-600` border, name primary text, "found a Set" `gray-700`, +1 `green-700` |
| Notice (v17: news after a redirect, not a meaning color) | `gray-900`, `gray-800` border, `gray-200` text (14.3:1) | white, `gray-200` border, `gray-800` text (14.68:1) |
| Band, Claiming (v12, replaces the yellow band) | the `tint` (10%) over the page, 2px edge in `ring` (`C`), countdown progress, seconds and name in `strong`, track `gray-700`; "is calling SET!" stays primary text; the bot mark takes the name color | the `tint` (12%) over the page, 2px edge in `ring` (`C` 70% + black), progress, seconds and name in `strong` (`C` 55% + black), track `gray-300` |
| Band, No Set and Refused | `purple-500` 10%, `purple-500` ring, name `purple-400`, seconds `purple-300` | `purple-50`, `purple-600` ring, name `purple-700`, seconds `purple-800` |
| Band, Correct | `green-500` 10%, `green-500` ring, `green-400` | `green-50`, `green-600` ring, `green-700` |
| Band, Wrong / Time's up | `red-500` 10%, `red-500` ring, `red-400` | `red-50`, `red-600` ring, `red-700` |
| Big screen Forfeited pill (v27) | `gray-800`, `gray-300` (9.97:1) | `gray-200`, `gray-700` (8.32:1) |
| Forfeited tag, player screen (v27) | `gray-600`, white (7.56:1) | `gray-600`, white (7.56:1) |

### SPEC §10 Visual system, as quoted in the design system

- "**Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size"

| Color | Meaning |
|---|---|
| blue-600 | SET! and primary actions |
| violet-600 | quick game |
| yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen, the border on a claim's picks on every screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
| purple | No Set. It used to be red; red now only means wrong, locked or Delete account |
| red | wrong claim (its picks' border too), timeout, lockout, and Delete account, the one destructive action (the confirm page's filled button, Accounts, Deleting an account; decided by the owner, 2026-12-09, ticket 129) |
| green | ready, correct (a found Set's border too), start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

- "A card just dealt wears the arrival outline in a color of its own, none of those above, so new cards never read as a found Set"
- "Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars and the call's announcement"
- "`.found-set-flash`: the big screen's Correct panel and the player screen's Set found panel, shown for `Game::RESULT_TIME` (5s), holding 4s and fading over the last 1s (design pass v19)."
- "`font-display`: Bricolage Grotesque (Google Fonts link in the layout). Only for display text: wordmark, room code, scores, SET!, headlines, countdown digits. Body copy stays on the default sans."
- The v28 arrival outline: "The arrival outline is cyan: `#67E8F9` (cyan-300) dark, `#155E75` (cyan-800) light ... It takes none of the meaning table's hues: violet (First to 5), purple (No Set), blue (SET! and focus), yellow, green and red (the claim borders)."

### Components > games/_announcement

"`games/_announcement`: the 9rem announcement band and its tinted panels. Claiming (v12): the caller's shades, not yellow: the `tint` fill, a 2px `ring` edge, the countdown ring's progress, the seconds and the name in `strong`, "is calling SET!" in the primary text color, the bot mark in the name color; rows in Shared: Themes (v6), tinted panels. Refused (v4): the No Set panel's tint, ring and type; the ring counts the block down (`purple-400` progress, `purple-300` seconds), "Alex says there's a Set" in 48px display bold with the name in `purple-400`, "No Set is back when the ring runs out" in 24px `gray-300`, nothing on the right. At 1280px wide the headline wraps onto two balanced lines inside the band, as "Alex called No Set" does. ... v19: the Correct and Wrong / Time's up panels carry no cards; the board shows them, bordered green or red (Components > Claim border). Correct shows "Alex found a Set" and "+1" for `Game::RESULT_TIME`, holding 4s and fading over the last 1s (`.found-set-flash`) (`result-big-correct-light`) ... A claim started meanwhile takes the band at once with its Claiming panel. v22: on small windows the band is 144px, 112px or 80px by the window's height, with the compact panels, and its empty box takes no room while waiting and ended (Shared: Rules added in v22)"

Bot mark sizes: "Big screen announcement band (Claiming, Correct): 44px inline in the 60px headline, `vertical-align: -4px`" (no bot mark on this panel; the line gives the 1920 headline size).

### Shared: Rules added in v22 (the compact band)

- "The band's height, the same in every playing state on one window: 144px (9rem, as built) at 500px tall and up, 112px from 420px to 499px, 80px under 420px. The QR floor of 160px is unchanged. Compact band, P1: radius 16, padding 0 16, ring 80, seconds 28px, 14px gap, headline 22px display bold on a 1.1 line, subline 13px. L1 (80px): radius 12, padding 0 12, ring 56, seconds 20px, 12px gap, headline 17px on at most 2 lines, subline 12px on 16px. The headline's name is an inline-block, `max-width: 100%`, cut with an ellipsis, so it takes at most the first line and the verb phrase goes to the second. ... Idle: the empty-band text centred in muted, 15px on L1, 16px on P1. The 112px step is not drawn: the build sizes its ring and type between the two"
- "Every name is on one line and cut with an ellipsis, never broken mid-word: the scoreboard rows, the pills, the band headline (its first line only), the ended headline and the podium."
- "Boards `small-big-waiting-p-dark`, `small-big-waiting-l-light`, `small-big-claiming-p-dark`, `small-big-noset-l-light`, `small-big-ended-p-light`, `small-big-menu-l-dark`, self-contained, imported by none. They draw only windows under 1280×720; every big screen board from 1280×720 up stays the truth there"

### Components > players/controller/_status_panel

"`players/controller/_status_panel` (v2): one fixed slot above SET!, portrait 64px tall, landscape 144×104, computer 248×76. Variants:
  - someone else claiming (v12): the caller's `tint` over the panel surface with a 2px `ring` border, the dot in the player's color, the name bold in `strong`, "is calling SET!" in `gray-300` dark and `gray-700` light; no ring of its own (Shared: Rules added in v12)
  - refused (v4): `gray-900` with a `purple-500` border, laid out as someone else claiming in each layout: the refuser's dot, the name bold and "says there's a Set" in `gray-300`. No ring. `gray-900`, not `purple-950`, so it does not read as a call still running
  - idle: empty, the slot keeps its size. Also empty while another player's wrong claim or time's up shows (v19): their picks' red border and their Locked row carry it
  - Set found (v19): Components > Set found panel
  - while the viewer has forfeited (v27): every variant above still shows, without its actions; Components > Forfeited state"

### Components > Set found panel (the layout pattern per slot size)

"Set found panel (v19, ticket 185): the `_status_panel` variant for a found Set, in the status slot on every player screen, for `Game::RESULT_TIME`, holding 4s and fading over the last 1s (`.found-set-flash`), as the deal comes in. Radius 14, 2px border; dark `green-950` with a `green-500` border, light `green-50` with a `green-600` border (Shared: Themes (v6)). The finder's dot, the name bold in primary text, "found a Set" (`gray-300` dark, `gray-700` light), "+1" in Bricolage 800 (`green-400` dark, `green-700` light). `role="status"`, so it is announced. No cards: the board shows them, bordered green
  - Portrait: fills the 64px slot (padding 0 12px), one row, name 17px, "+1" 28px at the right
  - Landscape: the 144×104 slot, a centred column: dot and name 17px, "found a Set" 13px, "+1" 26px
  - Computer: the 248×76 slot, one row, "+1" 32px at the right"

(Its `role="status"` predates ticket 232's single live region; the notice carries none, per the spec facts above.)

### Shared: Rules added in v27 (Forfeit)

- "Forfeiting a game (ticket 241; SPEC Forfeit). The control, its confirm, the Forfeited state and the Forfeited tag and pill. Nothing that was built moves or changes size."
- "A forfeited entry keeps its place in the live scoreboard and ranks by score in the game over standings and the ended rail, greyed as a locked entry is (v9: the dot at 45%, name and score in muted text on a plain entry, secondary on the own entry; never the whole entry faded), with the Forfeited tag before the score. Greyed, measured: dark `#7C8390` on `gray-950` 5.28:1, light `gray-500` on `gray-50` 4.63:1; own entry dark `gray-400` on `gray-800` 5.78:1, light `gray-600` on `gray-100` 6.87:1. Forfeited and locked at once shows Forfeited only. The podium carries no tag"
- "The Forfeited tag on the player screen is `gray-600` with white text, 7.56:1, in both themes. Portrait chips: a badge where the Locked badge sits (top −8, right 4), 9px/700 uppercase, padding 1px 5px, radius 6. Rows: inline before the score; landscape 9px/700 uppercase, padding 1px 3px; computer 10px, padding 1px 6px; game over standings 10px at 32px and 34px rows (padding 1px 5px, radius 5), 12px at 44px rows. In a landscape row the name's ellipsis goes first; the tag and the score never truncate"
- "The big screen's Forfeited pill takes the Locked pill's place, size and scale, gray in place of red: light `gray-200` with `gray-700` (8.32:1), dark `gray-800` with `gray-300` (9.97:1). 14px/600 at 1280; 20px/600, padding 3px 12px, radius 10 at 1920; on the small big screen the 10px/700 uppercase tag in the same pair"
- "The Forfeited state takes the place of SET! and the pill slot, centred: a 56px circle (48px in landscape), dark `gray-800` (light as `forfeit-l-light` draws it) with a 24px flag in secondary text, decoration only, "You forfeited" in Bricolage 700 20px primary, then "Your score stays at P" 15px body text. The status slot above keeps showing every panel (No Set, Set found, someone else claiming) without its actions; no pill shows during a No Set countdown"
- "Boards `forfeit-p8-dark` ..., `forfeit-p8-confirm-light` ..., `forfeit-p8-out-dark` (375×667, the Forfeited state while Alex claims; ...), `forfeit-l-light` (667×375, Forfeited during a No Set countdown; ...), `forfeit-c-dark` (1024×640, the confirm modal; callout of the Forfeited side column, ...) and `forfeit-big-light` (1280×720, a Locked row and a Forfeited row; callout of dark, 1920, the small big screen and the ended rail), self-contained, imported by none. They win over every older board for the top row's left end and for forfeited entries; for everything else those boards stand"

### Screens > Player screen, during play

- "Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill"
- "Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column"
- "Computer: the board on the left; a 248px side column with the scoreboard stacked above the status panel, SET! and its pill"
- "The top row (v24, ticket 214; Shared: Rules added in v24): portrait, a 28px row under the color strip and above the scoreboard holding "Room CODE" and the settings button, the footer gone: 6 + 28 + 84 + 285 + 24 + 64 + 176 = 667 of 667px. ... SET!, the pill slot and the board keep their size. Boards `top-play-p8-dark` (375×667, dark, as `deck-play-p8-dark`, the menu open), `top-play-l-light` (667×375, light, as `deck-play-l-light`), `top-play-c-dark` (1024×640, dark, as `deck-play-c-dark`)"
- "Forfeit (v27, ticket 241; Shared: Rules added in v27): the Forfeit control at the start of the top row in every playing state, the confirm in the QR sheet's form, then the Forfeited state in place of SET! and the pill slot while the status slot keeps its panels without actions; the player's own entry tagged Forfeited. Nothing moves."

### Screens > Big screen

- "Forfeited (v27, ticket 241): a forfeited row keeps its place, greyed, with the gray Forfeited pill where Locked sits, during play and in the ended rail; no Forfeit control on the big screen. Board `forfeit-big-light` (Shared: Rules added in v27)"
- "Big screen at 1280×800 with 15 cards: 40px padding, the 416px rail, a 744px play area, 5 columns of 106×148 cards with a 24px gap, the 36px deck line, the 144px band" (Shared: Rules added in v19)

No changelog entries after v28: the boards are current, so there is no "Changed since the boards" part.

## Boundaries

- Add the six boards above. Change no existing board.
- The notice fills only the empty band and the idle status slot. Everything else on these screens is as built, and the code is the truth for it: the board, the rail and the scoreboard, SET! and the pill slot, the top row, the deck line. Copy them from the newest boards: `cog-big-play720-light`, `forfeit-big-light` and `arrive-big-light` for the big screen, `small-big-claiming-p-dark` and `small-big-noset-l-light` for small windows, `top-play-p8-dark`, `top-play-l-light` and `top-play-c-dark` for the player screen, and `forfeit-*` for the Forfeit control, the Forfeited tag and pill, and the Forfeited state.
- Nothing that is built moves or changes size: the band keeps its height, the status slot keeps its size, and the no-page-scroll sums hold.
- The panel never uses red, green, purple, yellow, violet, blue or cyan, and carries no bot mark. If you give it a fade, it runs from `forfeited_at` and changes only opacity or colour, so it stays under reduced motion.
- The notice panel carries no `role="status"` or other live role: the screen's one live region reads "Alex forfeited".

## The return

When the design is done, write the return in exactly this format:

```
Design return for tickets 245.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Write `None` under any heading with nothing in it. Begin the return with the `Design return` line. Do not begin it with a command such as `/request` or `/design-entry`: a pasted command does not run.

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
