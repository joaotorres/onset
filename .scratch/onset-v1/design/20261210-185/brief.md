Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md version 18, 2026-12-10.

# Design brief: ticket 185, a claim's picks and its result as the selection's border

## Context

Onset is real-time multiplayer Set. Each player plays on their own device (the **player screen**: phone portrait, phone landscape or computer); a shared **big screen** (a TV or laptop) is optional. A player calls SET!, which gives them the **claim**: 15 seconds to pick three cards and submit them. These screens are seen by everyone in a room during play.

Today the picks show live on the other screens as a ring in the caller's player color, the claimer's own screen rings them blue, and a correct claim's cards leave the board at once while a banner over the player screen's board (and the big screen band's panel) shows them for 3 seconds. Ticket 185 changes that: the picks wear a **yellow border** on every screen while the claim runs, then the result shows **on the same cards**: a **green border** for a found Set, a **red border** for a wrong claim or a time's up, for 5 seconds. Nothing covers the board any more.

Glossary terms these screens show:

- **Board**: the face-up cards in play, 12 to 18 of them.
- **Claim**: a player's call of SET!, which gives them the sole right to pick three cards and submit them before the claim window closes.
- **Found Set**: a correct claim's three cards, which stay on the board bordered green for 5 seconds, the board frozen, before the deal replaces them, so the whole room sees the Set. (Avoid: found-set banner, flash.)
- **Lockout**: the time after a wrong or timed-out claim during which that player cannot claim again: 3 seconds for a player who lost a point by it, 15 for one at 0, who had none to lose.

## What to design

Six boards, each self-contained (import no themed component), each a new board that wins over the older boards it supersedes (Boundaries below). Draw each from the newest board of its screen named here, keeping everything this brief does not touch exactly as that board draws it.

1. **`result-big-correct-light`**: big screen, 1920×1080, light theme, Classic cards. 12 cards, 5 players. A found Set showing: the three found cards in place on the board with the **green border**, the board frozen; the band's Correct panel, "Alex found a Set" and "+1", **no cards**; Alex's rail row already +1 (no longer the solid yellow claiming row). From `deck-big-play-dark` (the newest big screen play board) recoloured to light as `l-big-correct` and `claim-big-bot-light` do. Ticket 185.
2. **`result-big-timeup-dark`**: big screen, 1280×800, dark theme, Color-blind cards. 15 cards. A time's up with **2 picks**, by a player at 0 points (so no "−1", lockout 15 s): those two cards wear the **red border**; the band's Time's up panel with its reason and the lockout's length, **no cards**; that player's rail row greyed with the red **Locked** tag. Play is open: no other mark on the board. From `deck-big-play-dark` and `l-big-wrong` / `cb-big-correct-dark` for the 1280×800 sizes. Ticket 185.
3. **`result-p8-found-dark`**: player screen portrait, 375×667, dark, Classic. 8 players, 18 cards, the viewer (Ada) is not the finder. A found Set showing: the three cards bordered **green** in place on the board, the board read-only; the status slot (64px) holds the new **green Set found panel**, the finder's dot, "Alex found a Set" and "+1", no cards; SET! disabled with **no ring**; the pill slot's No Set disabled. No banner anywhere. Alex's chip shows the new score. On 18 cards the three go with no replacements when the showing ends. From `deck-play-p8-dark`. Ticket 185.
4. **`result-p-mine-light`**: player screen portrait, 375×667, light, Classic. 3 players, 12 cards. Claiming (mine), 2 picks: both picked cards wear the **yellow border**, in place of the blue selected ring (and its scale 0.95, see below); one of them was just dealt and also carries the green **arrival outline**, and one other card carries the arrival outline alone. The yellow "Your SET!" bar with its ring, "Tap 3 cards", 2/3, the tray with two filled slots, Submit disabled. From `cb-play-p-claim2-light`, with the deck line and footer of `deck-play-p8-dark`. Ticket 185.
5. **`result-l-other-light`**: player screen landscape, 667×375, light, Color-blind. Someone else claiming, the caller the light yellow player `#F1C40F` (the hard case: a yellow caller panel and SET! ring beside yellow pick borders), 3 picks wearing the **yellow border**, one of them also carrying the arrival outline. Status panel and SET! ring in the caller's shades as now; No Set disabled. From `claim-l-light` and `deck-play-l-light`. Ticket 185.
6. **`result-c-wrong-dark`**: player screen computer, 1024×640, dark, Classic. The claimer's own screen just after a wrong claim that cost a point: the three picks wear the **red border**; the locked-out panel "Wrong! −1" (shake once); SET! the lockout countdown with "Locked" at the right length, **3 s** (draw it at 2 s left); the pill slot's No Set enabled; the viewer's own row with the Locked tag. From `deck-play-c-dark` and `play-c-wrong`. Ticket 185. This board also settles the Open question on the Locked out boards for this layout (see Design rules, Open questions).

Callouts beside the frames, not boards of their own (as `claim-colors-sheet` and the v13/v14 boards draw them):

- Beside board 1: the **three borders** (yellow picks, green found Set, red wrong) at the four card sizes (big screen 171×240, computer 106×148, portrait 54×76, landscape 55×77), in both themes and both card palettes, each also stacked with the arrival outline, and the light card wrapper edge beside them. With the contrast ratios against the page and against the card face, and what tells each border apart (see the open points under Spec facts, The borders).
- Beside board 3: the green Set found panel at the three slot sizes (portrait 64px tall full width, landscape 144×104, computer 248×76) in both themes; the finder's own variant, "You found a Set" with their own dot; the Hide scores variant with no "+1"; and a locked-out viewer's SET! keeping its lockout countdown during the showing.
- Beside board 6: another player's wrong claim on a viewer's screen (idle panel, red border on that claimer's picks, their row Locked, no banner or panel), and the dark Time's up variant of the panel with no "−1" and the ring at 15 s.

No Favicon board: the design system has no `## Favicon` section.

## Spec facts, per screen

All quoted from `SPEC.md`, under the heading named.

### Shared by every screen: the borders

§10 Cards and visual system, Palette:

> Card face, the same under both palettes: near-white (`#FAFAFA`). Card border: subtle, `#E5E5E5`. A claim's picks wear a **yellow border** on every screen while the claim runs, the claimer's own included, then the claim's result as a **green border** (a found Set) or a **red border** (a wrong claim, a time's up) on the same cards (§11, The result on the board). The borders' form, and how each reads apart from the others, the green arrival outline and the card's edge, in both themes and both card palettes, come from the design pass. History: until ticket 185 the claimer's own picks wore `ring-4 ring-blue-400 scale-95` (`light:ring-blue-500`) and the other screens ringed them in the claimer's player color.

§10 Visual system, the meaning table rows:

> | yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen, the border on a claim's picks on every screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
> | red | wrong claim (its picks' border too), timeout, lockout, and Delete account, the one destructive action (the confirm page's filled button, Accounts, Deleting an account; decided by the owner, 2026-12-09, ticket 129) |
> | green | ready, correct (a found Set's border too), start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

> Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars and the call's announcement, the big screen's Claiming panel and the other players' status panel and SET! ring (§8). The claimer's own "Your SET!" bar stays yellow: it is their own state, not an announcement to others.

§10 Visual system:

> - `.found-set-flash`: the big screen's Correct panel, shown for `Game::RESULT_TIME` (5s); how long it holds before it fades comes from the design pass. Until ticket 185 it held 1.5s and faded by 3s, on the player screen's found-set banner too.

§11, Everyone else sees the picks, live:

> - **When it shows.** From the first pick the server stores. A claim a tap started (§8, Player screen, Idle) opens with no picks on the other screens, as its start broadcast carries none, and that card's border follows with the first pick request. A pick or an unpick moves the borders at once. The three picks stay shown through Submit, until the claim resolves. A bot's claim opens already holding its three cards (How a bot plays), so they show from the broadcast that opens it, for its 2 seconds, as a person's picks do
> - **When it clears.** With the claim: found, wrong or time's up, the claim stops being the room's current one (§6 Key invariants) and the yellow border turns into the result's, on the same cards (The result on the board, below), while the rest of the result shows as before (the lockout, the band, then the arrival outline)
> - **The claimer's own screen** keeps its tray, n/3 count and hint (§8, Player screen, state 3), its picks wearing the same yellow border (§10 Palette). It takes no pick broadcast, since it already holds its picks and a redraw of it would race the picks it has in flight
> - **What it looks like.** A yellow border on each picked card, on the card's wrapper, so the card, its shapes and its colors are never restyled (§10 Component). The cards stay where they are and keep their size: a pick never moves or shrinks the board. It is a visual mark only: the call is announced by name already (§8), and a screen reader reads no per-card state for another player's picks (the claimer's own cards keep `aria-pressed`, §7). The border's exact form, and how it reads apart from the green and red result borders, the green arrival outline and the card's edge, in both themes and both card palettes, comes from the design pass

§11, The result on the board (ticket 185):

> A claim's result shows on its picks, where the room was already looking, in place of a banner over the board: the yellow border turns green for a found Set and red for a wrong claim or a time's up, on the big screen and every player screen, the claimer's own included, for `Game::RESULT_TIME` (5 seconds, `flash_claim_id`, §4).
>
> - **Found Set (green).** The three cards stay on the board with the green border for the 5 seconds, the board frozen, and then the deal replaces them (§2 Round flow); the new cards get the green arrival outline as before, for 3 seconds from the deal. On a 15 or 18-card board the three cards go with no replacements, at the same moment. The Set that ends the game (the deck emptied, or `QUICK_WIN_SCORE` reached) shows its 5 seconds too, and game over follows
> - **Wrong or time's up (red).** The picks stay on the board, as every card does, with the red border: the three of a wrong Set, the 1 or 2 a time's up holds, nothing when it holds none. Play is open at once, as before (§2 Round flow): a red-bordered card is an ordinary card, which anyone may claim and pick. The red border clears when the 5 seconds end or the next claim starts, whichever is first, so the yellow border of a new claim never sits beside an old red one
> - **Nothing covers the board.** The player screen has no found-set banner (§8, Player screen, state 7), and the big screen's band panels carry no cards (§8, Big screen, Announcement band): the words, who found it and "+1" or the reason and "−1", stay in the status slot and the band
> - **Arrival outline.** Unchanged, 3 seconds from the deal (§10 `animate-arrive`). How the green result border and the green arrival outline read apart, on the same slots one after the other, comes from the design pass

§2 Round flow, item 4:

> - **Correct Set** (3 picks that form a Set): +1 point at once. Then the **found Set shows** for **5 seconds** (`Game::RESULT_TIME`): the 3 cards stay where they are on the board, bordered green on every screen, and the board stays frozen, as during a claim: no SET!, no card tap and no No Set from anyone. When the 5 seconds end, those 3 cards are removed and 3 new cards are dealt from the deck (none on a 15 or 18-card board, Edge cases). Board unfreezes.
> - **Wrong Set** (3 picks that do not): −1 point, never below 0, and the claiming player is locked out (cannot claim again). The 3 picks stay on the board, as every card does, bordered red on every screen for `Game::RESULT_TIME`, or until the next claim starts (§11, The result on the board). The lockout's length depends on whether the point was lost: a player who had points (score above 0 before the −1, so the claim is `penalized`, §4) is locked out for **3 seconds** (`Game::SHORT_LOCKOUT`), since the point is the cost; a player at 0, who loses nothing, for **15 seconds**, as long as the claim window [...]. Board unfreezes.
> - **Time's up** (fewer than 3 picks): same penalty as a wrong Set: −1 point, never below 0, and the same lockout, 3 or 15 seconds by the same rule, and the same red border on the picks it holds, 1 or 2 of them, none with none. Board unfreezes.

Hide scores, What hides:

> every points number. The big screen's scoreboard scores, the player screen's scoreboard scores and its header's score on Waiting, the "+1" of the player screen's Set found panel (§8, Player screen, state 7) and of the big screen's Correct panel, and the "−1" of the big screen's Wrong or Time's up panel and of the player's locked-out panel, which then read "Wrong!" or "Time's up!" alone, as for a player with nothing to lose (§8). A "+1" or "−1" would let the room count the scores back.

### Big screen (boards 1, 2)

§8 Big screen, Playing:

> The card grid (§10). Cards dealt by the last replace get a green outline that fades over 3s. While a claim runs, the cards its player has picked wear the yellow border (§11, Everyone else sees the picks, live), then its result's border, green or red (§11, The result on the board).

§8 Big screen, Announcement band:

> - Claiming (the caller's color): countdown ring, "Alex is calling SET!". The panel takes the caller's player color (`Player#color`, a bot's included) in place of yellow: the tint, the ring and countdown, the seconds and the name; the other words stay in the neutral text colors. [...] The scoreboard row keeps solid yellow (Scoreboard above).
> - Correct (green): "Alex found a Set", "+1", for the found Set's 5 seconds (`Game::RESULT_TIME`), then it fades. No cards: the board shows them, bordered green.
> - Wrong / Time's up (red): the reason with the lockout's real length, 3 or 15 seconds (§2 Round flow), and "−1" when a point was lost (`Claim#penalized`), for `Game::RESULT_TIME`. No cards: the board shows the picks, bordered red. A claim started meanwhile takes the band at once with its Claiming panel, as the red border clears.
> - History: until ticket 185 the Correct and Wrong panels showed the claim's three cards, for 3 seconds, and a Wrong panel held the band through a claim started meanwhile.
> - In a Hide scores room the Correct and Wrong panels carry no "+1" or "−1" while the game runs (Hide scores); every other word stays.

The band is "always 9rem tall so the grid never jumps" (same section): dropping the cards must not change its height.

§8 Big screen, Scoreboard:

> The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag.

### Player screen (boards 3 to 6)

§8 Player screen, Shared by all three during play:

> - **Board**: cards dealt by the last replace get the green outline that fades over 3s (§10 `animate-arrive`), in every state that shows the board. The board is read-only in every state but idle and claiming (mine). While a claim runs, its picks wear the yellow border, on the claimer's own screen (state 3) as on every other (state 4, §11, Everyone else sees the picks, live), and once it resolves its result's border, green or red, on every player screen (§11, The result on the board).
> - Other players' wrong claims and time's ups show on the scoreboard (their Locked tag and score) and as the red border on their picks, with no banner or panel.
> - With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit.

State 3, Claiming (mine):

> a solid yellow bar with the countdown ring, "Your SET!", a hint line and an n/3 count, and the **Submit** pill in the pill slot, in every layout. Portrait puts the bar in the status slot above a tray of three slots, which fill as cards are tapped, in place of SET!; landscape and computer show the bar as one block in place of the panel and SET!. The hint follows the picks: "Tap 3 cards" at 0, 1 and 2 picks, "Tap Submit" at 3, "Judging…" from the Submit tap until the claim resolves. [...] The player's own picks wear the yellow border, as every other screen shows them (§10 Palette; §11, Everyone else sees the picks, live). [...] Tap a card to pick it, tap again to unpick, up to three; three picks stay changeable until Submit is tapped or the time runs out. Submit is shown disabled below three picks and enabled at exactly three [...]

State 4, Someone else claiming:

> caller's dot and name, "is calling SET!", a ring around the disabled SET! with the seconds inside. No Set disabled. The status panel and the ring around SET! take the caller's player color (`Player#color`, a bot's included) in place of yellow [...] The board shows the caller's picks live: each picked card wears the yellow border, from their first pick until the claim resolves (§11, Everyone else sees the picks, live). The scoreboard entry keeps solid yellow, so the one sign of whose entry is claiming stays the same everywhere.

State 6, Locked out:

> (after a wrong claim or a timeout): the panel tints red and shakes once. "Wrong! −1" or "Time's up! −1" when the claim cost a point (`Claim#penalized`, §4), else "Wrong!" or "Time's up!" alone, as the big screen shows "−1" only then; in a Hide scores room never "−1" while the game runs (Hide scores). SET! becomes the lockout countdown with "Locked", counting the lockout's own length (`Player#lockout_seconds`): 3 seconds when the player lost a point, else 15, the claim ring's length. The pill slot keeps the idle secondary action, **No Set**, enabled: lockout only blocks SET! (§2 Edge cases).

State 7, Set found:

> for the found Set's 5 seconds (`Game::RESULT_TIME`, §2 Round flow) the three cards stay where they are on the board, bordered green, the board read-only. The status slot shows a green panel, "Alex found a Set" and "+1" ("You found a Set" on the finder's own screen, with their own dot), with no cards, since the board shows them; in a Hide scores room no "+1" (Hide scores). It is announced to a screen reader, as the banner was (`role="status"`). SET! is disabled with no ring and the pill slot's No Set disabled, for everyone: a locked-out player's SET! keeps its lockout countdown (state 6). Then the deal replaces the three cards, which get the arrival outline, and the screen goes back to idle, or to game over when the deal ends the room. Nothing covers the board, in any layout. History: until ticket 185 a banner across the top of the screen, over the board's top in portrait, showed the cards, the name and "+1" for 3 seconds while play went on under it.

### Open points the design decides (the spec leaves them to the design pass)

- The form of each border (width, offset, gap) at each card size, and how yellow, green and red read apart from one another, from the green arrival outline and from the light card wrapper edge, in both themes and both card palettes. Yellow on the light page (`gray-50`) and on the near-white card face is the hard case for contrast; green border against the green arrival outline, on the same slots one after the other, is the hard case for telling apart.
- Whether the claimer's own picks keep the scale 0.95 that went with the blue ring (the spec now names only the yellow border). Note that the claimer's own board is focusable, unlike every other screen's, so the border sits beside the 2px `blue-500` focus outline there.
- How long the big screen Correct panel holds before it fades within its 5 seconds (`.found-set-flash`), and whether the player's green Set found panel fades too.
- The green Set found panel's look in the status slot at each layout's size.

## Design rules, quoted verbatim from docs/design-system.md

### Shared: Tokens

> | `--animate-arrive` | `arrive 3s ease-out forwards`, green-400 outline to transparent from 50% | Cards dealt by the last replace |
> | `.found-set-flash` | `found-set-fade-out 3s`, opaque until 50% | Correct-claim panels and the found-set banner |

> Card palettes (v6), card color 0, 1, 2, the same in both themes, picked per browser under Card colors. Ratios against the `#FAFAFA` face; shapes are graphics, so 3:1 is the bar:
>
> | Palette | Color 0 | Color 1 | Color 2 |
> |---|---|---|---|
> | Classic (the default) | red `#C1121F`, 5.96:1 | green `#198A1E`, 4.28:1 | purple `#5E2CA5`, 8.45:1 |
> | Color-blind, with the color mark | blue `#648FFF`, 2.91:1 | orange `#FE6100`, 2.91:1 | magenta `#DC267F`, 4.35:1 |

> Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

> Caller shades (v12, tickets 104, 105): three shades computed from `Player#color` (the hex, `C`) by a fixed percentage per theme, so no markup depends on the theme and a room from before ticket 54, whose player may hold any hex, gets the same rule. CSS computes each with `color-mix`, keyed on `<html>` (Shared: Themes (v6)). Drawn and checked on `claim-colors-sheet`:
>
> | Shade | Dark | Light | Used for |
> |---|---|---|---|
> | `tint` | `color-mix(in srgb, C 10%, transparent)` | `color-mix(in srgb, C 12%, transparent)` | The band's fill and the status panel's fill. An alpha fill, so it sits on what is under it: the page (band) or the panel surface (status panel: `gray-900` dark, white light) |
> | `ring` | `C` | `color-mix(in srgb, C 70%, black)` | The band's 2px edge, the status panel's 2px border, the pick ring |
> | `strong` | `color-mix(in srgb, C 70%, white)` | `color-mix(in srgb, C 55%, black)` | The name and the seconds, the countdown progress, the SET! ring's progress |
>
> The dot stays `C` in both themes. What the formula gives for the 8 presets (`ring` is `C` itself in dark):
>
> | Color | Dark `strong` | Light `ring` | Light `strong` |
> |---|---|---|---|
> | light yellow `#F1C40F` | `#F5D657` | `#A9890A` | `#856C08` |

> Pick ring gap (v12): the page color of the theme, `gray-950` dark, `gray-50` light. No new value.

### Shared: Themes (v6)

> Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

> | Panel | Dark | Light |
> |---|---|---|
> | Someone else claiming (v12) | the `tint` (10%) over `gray-900`, 2px border in `ring` (`C`); name bold in `strong`; "is calling SET!" `gray-300` | the `tint` (12%) over white, 2px border in `ring` (`C` 70% + black); name bold in `strong` (`C` 55% + black); "is calling SET!" `gray-700` |
> | Locked out | `red-950`, `red-600`, `red-200` text | `red-50`, `red-600`, `red-700` text |
> | Found-set banner | `green-950`, `green-500`, +1 `green-400` | `green-50`, `green-600`, +1 `green-700` |
> | Band, Correct | `green-500` 10%, `green-500` ring, `green-400` | `green-50`, `green-600` ring, `green-700` |
> | Band, Wrong / Time's up | `red-500` 10%, `red-500` ring, `red-400` | `red-50`, `red-600` ring, `red-700` |
> | Big screen Locked pill | `red-500` 15%, `red-400` | `red-100`, `red-700` |

> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Green (✓, all the same, Right: +1) | `green-400` | `green-700` | 4.80:1 |
> | Red (field errors, ✗, Wrong) | `red-400` (`red-300` label, `red-200` value in the Not a Set row) | `red-700` (label), `red-800` (value) | 6.19:1, 7.60:1 on `red-50` |
> | Locked label under SET! | `red-300` on `gray-800` | `red-700` on `gray-200` | 5.22:1 |

> | Role | Dark | Light |
> |---|---|---|
> | Countdown progress | the caller's `strong` (v12: the Claiming band and the SET! ring while someone else claims), `red-500`, `purple-400` | the caller's `strong`, `red-600`, `purple-600` |
> | Countdown track | `gray-800` (player screen), `gray-700` (big screen) | `gray-300` |
> | Pick ring (v12) | two parts on a picked card's wrapper: the theme's page color, then the caller's `ring`; widths in Components > Pick ring | the same, in `gray-50` and the light `ring` |
> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
> | Selected card ring, 4px | `blue-400` | `blue-500` |
> | Arrive outline, 3px | `green-400` | `green-600` (3.15:1) |
> | Card wrapper edge | none | `0 0 0 1px #D1D5DB, 0 1px 3px rgba(3, 7, 18, 0.12)` |
> | Shadows | cards `rgba(0, 0, 0, 0.55)`; banner and menu `rgba(0, 0, 0, 0.6)` | cards `rgba(3, 7, 18, 0.16)`; banner 0.12; menu 0.18 |

### Shared: Rules added in v2

> - Card face `#FAFAFA` with a `#E5E5E5` border. Selected: a 4px `blue-400` ring and scale 0.95. Arrive: a 3px `green-400` ring. Light shades of both rings in Shared: Themes (v6)
> - Player screen card size, in every layout: `cw = floor(min((boardW - (cols - 1) * gap) / cols, ((boardH - 2 * gap) / 3) * 5 / 7))`, `cols = cards / 3`, gap 5px on phones and 12px on computer. At 8 players and 18 cards: portrait 54×76, landscape 55×77, computer 106×148. Portrait at 3 players and 12 cards: 71×99. Landscape shrinks the cards to fit the width, with no sideways scroll; at 12 cards they fill the height
> - SET! slot 128×128 in every layout, the button 104px (108px on computer). Ring states put a 128px ring around a 100px disabled `gray-800` button
> - Portrait keeps the status slot at 64px in every state, so the board never resizes on a state change

### Shared: Rules added in v6

> - Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
> - Light tinted panels use the 50 tint of their color, a 600 border or ring and text in 700 or 800 (v12: the Claiming panels, which take the caller's shades, excepted). Meaning fills with white text are the same in both themes
> - Both disabled No Set pills, while someone else claims and blocked after a refusal, follow the v5 rule in both themes: dark `purple-700` at 35% with `purple-200` text at full opacity, never the whole button at 35%. The old dark boards still draw the whole button faded; this rule wins
> - Card wrapper edge, light only: on the card's wrapper, never inside `_card`, wherever a card sits on a light surface (board, tray, found-set banner, band, landing fan, How to play)

### Shared: Rules added in v12

These are the rules ticket 185 overturns for the cards: the pick ring in the caller's color becomes the yellow border, and the claimer's blue selected ring goes too. The band, the status panel and the SET! ring keep the caller's color (bullets 1, 2, 3 stand for them).

> - The call's announcement to everyone else takes the caller's color, in the derived shades (Shared: Tokens, Caller shades), never a meaning color: the big screen's Claiming band, the other players' status panel and the SET! ring around their disabled button, and the rings on the cards the caller has picked. For a bot caller too: a bot is a player with a color
> - What takes the shades: the band's tint, 2px edge, countdown progress, seconds and name, and the bot mark in the band (the band's name color, in place of `yellow-400` dark and `yellow-800` light); the status panel's tint, 2px border and bold name; the SET! ring's progress (128px ring, 5px stroke, track `gray-800` dark and `gray-300` light, around the 100px disabled button). The dot stays the player's own color
> - What stays yellow: the scoreboard rows and chips of the claiming player on both screens (solid `yellow-400`, `gray-950` text, the bot mark `gray-950` on it) and the claimer's own "Your SET!" bar and its ring. So the one sign of whose entry is claiming stays the same everywhere, and yellow now means a claim in progress on those two only
> - The pick ring marks a card in the caller's color and is not a new meaning: the words ("is calling SET!") say what is happening, a call, never a find or a miss. A screen reader reads nothing per card
> - A claim opening with no picks (a tap on a card or on SET! started it) draws no rings, the rest as drawn (`claim-p8-dark` or `claim-c-dark` with the rings removed). The claimer's own screen does not change: the blue selected ring, the tray, the n/3 count, the yellow "Your SET!" bar
> - The other band and panel states (No Set, Refused, Correct, Wrong, Time's up, locked out) are unchanged

### Shared: Rules added in v13

> - The Correct panel and the found-set banner lose their "+1" and nothing replaces it: box, cards, dot and text keep their size and place, the text left-aligned, as the Wrong panel already leaves the "−1"'s space for a player with nothing to lose. So the Correct, Wrong and Time's up panels and the locked-out panel agree. The portrait found-set banner covers the scoreboard, and so its note, for its 3 seconds as before

### Components > Pick ring

The construction (two `box-shadow` spreads on the wrapper, a page-colored gap) and the widths are the starting point for the new borders; their color and whether they still need the gap is for this pass.

> - Pick ring (v12, tickets 104, 105): the mark on each card another player has picked while their claim runs, on the big screen and every player screen but the claimer's (SPEC §11, Everyone else sees the picks, live). Two `box-shadow` spreads on the card's wrapper, so it follows the wrapper's corner radius (radius plus spread) and the card, its shapes, its colors and its size are never touched and the board never moves. Top first: `0 0 0 {k}px <page>, 0 0 0 {k+w}px <ring>`, where `<page>` is the gap color (Shared: Tokens, Pick ring gap) and `<ring>` the caller's `ring` shade
>   - Two parts, because the card face is `#FAFAFA`: a bright ring touching it would fall to 1.6:1 for the light yellow. The page-colored gap flanks the ring, so every ring is 4.31:1 or more on the page in dark and 3.20:1 or more in light (sheet)
>   - Widths, scaled to the card:
>
>   | Place | Card | Gap between cards | `k` (gap) | `w` (ring) | Reaches from the card | Half the gap |
>   |---|---|---|---|---|---|---|
>   | Big screen | 171×240 | 24px | 3px | 6px | 9px | 12px |
>   | Computer player screen | 106×148 | 12px | 2px | 3px | 5px | 6px |
>   | Phone portrait | 54×76 | 5px | 1px | 2px | 3px | 2.5px |
>   | Phone landscape | 55×77 | 5px | 1px | 2px | 3px | 2.5px |
>
>   - On the big screen and the computer two neighboring picked cards keep their rings apart (6px and 2px clear). On a phone two neighboring picked cards' rings overlap by 1px, in one color: the picks of one claim read as one frame, and no card of the neighbor is covered
>   - Never on a focusable card: the board is read-only on the screens that draw it (SPEC §8 state 4), so no focus outline competes with it
>   - Light card edge (`0 0 0 1px #D1D5DB` and its soft shadow): stays on cards with no ring. A picked card in light shows the gap and the ring in its place: the gap, in `gray-50`, covers the 1px edge and the soft shadow is dropped on that card
>   - Blue selected ring (4px, scale 0.95): never on the same screen. The claimer's own screen takes no pick broadcast and draws no pick ring, and every other screen draws no selected ring
>   - Green arrival outline (3px): stays against the card, as built, and the pick ring goes outside it past the same gap, from the card out: 3px `green-400` (`green-600` light), `k` px of page, `w` px of ring. The ring is at `k` from the card with no outline and at `3 + k` while the outline shows (the 3-second window), and steps inward 3px when the outline ends, already invisible. On a phone that reaches 3.5px over the neighbor's edge, only while the outline shows. Drawn on `claim-p8-dark` (a teal caller, the hard case: teal against `green-400` is 1.38:1) and zoomed on the sheet
>   - A ring on the white card face is under 3:1 for some colors in dark (green 2.01, light yellow 1.59, teal 2.31, cyan 2.20, light green 2.01; red 3.66, purple 4.47 and pink 4.16 pass); the sheet marks those with an asterisk. The gap flanks the ring, so the ring against the page is what counts: a note, not an open color

### Components

> - `games/_announcement`: the 9rem announcement band and its tinted panels. Claiming (v12): the caller's shades, not yellow: the `tint` fill, a 2px `ring` edge, the countdown ring's progress, the seconds and the name in `strong`, "is calling SET!" in the primary text color, the bot mark in the name color; rows in Shared: Themes (v6), tinted panels. [...] Correct (v13): in a Hide scores room the panel has no "+1", and nothing takes its place: the cards, "Alex found a Set" and the dot keep their size and place, the text left-aligned, as the Wrong panel leaves the "−1"'s space for a player with nothing to lose (Shared: Rules added in v13)

> - `players/controller/_status_panel` (v2): one fixed slot above SET!, portrait 64px tall, landscape 144×104, computer 248×76. Variants:
>   - claim bar: `yellow-400`, ring, "Your SET!", "Tap 3 cards", n/3
>   - someone else claiming (v12): the caller's `tint` over the panel surface with a 2px `ring` border, the dot in the player's color, the name bold in `strong`, "is calling SET!" in `gray-300` dark and `gray-700` light; no ring of its own (Shared: Rules added in v12)
>   - locked out: `red-950` with a `red-600` border, "Wrong! −1" or "Time's up! −1", the "−1" only when a point was lost (SPEC §8 Player screen, state 6), `animate-shake`. v13: in a Hide scores room never the "−1" while the game runs: it reads "Wrong!" or "Time's up!" alone, as for a player with nothing to lose (no board; derived)
>   - idle: empty, the slot keeps its size

> - `players/controller/_found_banner` (v2): `green-950` panel with a `green-500` border, the 3 cards small, the caller's dot, "Alex found a Set" and "+1" in `green-400`. Absolutely positioned over the top of the board area, over the scoreboard in portrait. `pointer-events: none`, `.found-set-flash`. v13: in a Hide scores room no "+1", nothing in its place, the text left-aligned (Shared: Rules added in v13)

This component goes (SPEC §8 Player screen, state 7). Its colors are the starting point for the new green Set found panel in the status slot.

> - `players/controller/_scoreboard` (v2): [...] Own entry `gray-800` with a `gray-500` border; claiming entry solid `yellow-400` with `gray-950` text; locked entry (v9): the dot at 45% opacity, the name and score at full opacity in muted text on a plain entry (dark `muted` on `gray-900`, 4.65:1; light `gray-500` on white, 4.84:1) and in secondary text on the player's own entry (dark `gray-400` on `gray-800`, 5.77:1; light `gray-600` on `gray-100`, 6.88:1), in the chips and both row layouts; the red Locked tag unchanged. Never the whole entry faded (Shared: Rules added in v9)

### Screens > Player screen, during play

> - Portrait, top to bottom: the scoreboard, the board at full width, the status slot (64px, empty in idle), the 128×128 SET! slot and its pill
> - Landscape: the board on the left, a 9rem action column (status panel, SET!, pill), a scores column
> - Computer: the board on the left; a 248px side column with the scoreboard stacked above the status panel, SET! and its pill
> - Claiming (mine): portrait, the claim bar takes the status slot and the 3-slot tray and Submit replace SET! and its pill. Landscape and computer: one yellow block replaces the panel and SET!, and Submit takes the pill slot (v5)
> - Portrait tray (v5): a 128px row of three 72×101 slots, 14px apart, above the 44px pill slot holding Submit, 4px between, 176px in all, the height SET! and its pill take, so nothing else moves. An empty slot is a dashed `gray-700` box with its number (1, 2, 3) centred in display type, 24px/700 (`text-2xl`), in muted text (dark `#7C8390` since v7, light `gray-500`); a filled slot shows the picked card. Slots fill in pick order
> - Submitted (v5): the board's cards are disabled, the three picks keep the selected ring, the tray and the n/3 count stay as at 3/3, the countdown ring keeps draining and Submit shows its submitted state. The board never dims, at 3 picks or after the tap
> - Read-only boards (someone else claiming, No Set, locked out) are not dimmed
> - Found-set banner: in portrait it covers the scoreboard for its 3s; the board under it shows the replaced cards with the arrive outline

The last bullet is what ticket 185 removes; in Submitted the picks now keep the yellow border.

### Open questions that this brief touches

> - The dark Locked out boards (`-wrong`, `-timeup`) still draw the 5-second ring, though lockout is now 3 s when the claim cost a point and 15 s otherwise (ticket 106; it was 15 s for everyone from ticket 20 to 106). The v6 light boards draw 15 s (12 s left), the length of a claim that cost no point. All the Locked out boards, dark and light, are redrawn in the next brief that touches lockout, with the ring at the right length and "−1" only when a point was lost (SPEC §8 Player screen, state 6)

Board 6 and its callout draw the Locked out state at the right lengths for the computer layout; say in the return which Locked out boards that leaves still wrong.

> - The arrival outline and the pick ring (ticket 104): `animate-arrive` fades to transparent and holds (`forwards`), so its class may stay on a card after the 3 seconds. The ring's extra 3px past the outline must end with the animation, not with the class's removal, or a card dealt earlier keeps a ring 3px further out. A build detail in ticket 104's scope (Components > Pick ring)

## Boundaries

- Change no existing board unless this brief names it. The six boards are new; the older boards they supersede stay on the canvas as they are, and the return lists them as superseded: the big screen's `l-big-correct`, `l-big-wrong`, `l-big-claiming`, `claim-big-dark`, `claim-big-bot-light`, `hide-big-correct-dark`, `cb-big-correct-dark`, `cb-big-correct-light`; the player screen's `play-*-found`, `play-*-wrong`, `play-*-timeup`, `play-*-claiming`, `play-*-other`, `play-*-submitted`, their `l-play-*` light counterparts, `claim-p8-dark`, `claim-l-light`, `claim-c-dark`, `hide-play-l-dark-found`, `cb-play-p-found-dark`, `cb-play-p-found-light`, `cb-play-p-claim2-dark`, `cb-play-p-claim2-light`.
- These screens are built. For everything this brief does not change (the rail and scoreboards, the deck line, the "Room CODE" footer and settings button, the room tile, the card sizes and gaps, the status slot's size, SET! and the pill slot), the newest boards named in What to design are the truth as built, and so is the running code: draw them as those boards do, unchanged.
- Nothing may resize the board, move SET! or the pill slot, or change the band's 9rem or the status slot's size. No page scroll at 375×667, 667×375 and 1024×640 with 8 players and 18 cards.
- The card partial is never restyled: every border sits on the card's wrapper.
- The band, the status panel and the SET! ring keep the caller's color while a claim runs; only the cards' borders turn yellow.

## The return

At the end of the work, write the return in exactly this format, `None` under any heading with nothing in it. Begin it with the `Design return` line, with no command such as `/request` or `/design-entry` before it, since a pasted command does not run:

```
Design return for tickets 185.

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
