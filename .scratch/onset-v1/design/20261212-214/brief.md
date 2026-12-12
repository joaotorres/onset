Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v23, 2026-12-12.

# Design brief: the player screen's top row (ticket 214)

## Context

Onset is real-time multiplayer Set: each player plays on their own device (the player screen), and a shared big screen is optional. This brief is about the player screen only, the one view a player holds from joining to the end of a game, on a phone (portrait or landscape) or a computer.

Today the room code ("Room CODE") and the settings button sit in a footer at the bottom of the player screen. Ticket 214 moves both to one top row under the player's color strip, the settings button at the top right as on every other page, and removes the footer. The big screen is not part of this brief (ticket 215 moves its button next round).

Glossary terms these screens show:

- **Player screen**: one player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote.
- **Room**: one game, identified by its six-character room code, from waiting through play to the end.
- **Settings menu**: the menu on every page where a player chooses how Onset looks on their browser (Theme, Card colors). Stored per browser, never on the player.
- **Board**: the face-up cards in play, 12 to 18 of them.
- **Host**, **Bot**, **Add-bot control**, **Level control**, **Remove control**: the host's player screen shows the add-bot control and, on each bot's roster row, the level and remove controls.
- **Hide scores**, **Deck levels**: game options; Hide scores keeps points off every screen until the game ends, Deck levels shows the deck as beginning, middle or end.
- **Ready vote**: I'm ready on Waiting, Play again on Game over.
- **Standings**: every player ranked by score, ties sharing a rank.

## What to design

The top row on the player screen, in the three states that have different bodies (Waiting, during play, Game over) and the three layouts, 9 boards. Each board is a copy of the newest board of that screen, named below, with the footer removed and the top row added; everything else on it stays as that board draws it, except what the row's height moves.

Layouts (design system, Screens): portrait 375×667, landscape 667×375, computer 1024×640. Portrait is narrower than tall and under 1024px wide; landscape wider than tall and under 1024px wide; computer 1024px wide and up.

| Board | From | Size | State drawn |
|---|---|---|---|
| `top-wait-p8-dark` | `roster-wait-p8-dark` | 375×667 | Waiting, host, Hide scores, 8 players with 3 bots, not voted, Room full; menu closed |
| `top-wait-l7-light` | `roster-wait-l7-light` | 667×375 | Waiting, host, Hide scores and Deck levels, 7 players with 2 bots, voted; menu closed |
| `top-wait-c8-dark` | `roster-wait-c8-dark` | 1024×640 | Waiting, host, Hide scores, 8 players with 3 bots, Show QR kept; **menu open** |
| `top-play-p8-dark` | `deck-play-p8-dark` | 375×667 | Idle, 8 players, 18 cards, Deck levels; **menu open** |
| `top-play-l-light` | `deck-play-l-light` | 667×375 | Idle, 8 players, 18 cards, Hide scores and Deck levels; menu closed |
| `top-play-c-dark` | `deck-play-c-dark` | 1024×640 | Idle, 8 players, 18 cards, Hide scores and Deck levels; menu closed |
| `top-over-p-dark` | `back-over-p-dark` | 375×667 | Game over, 8 players, 2nd, before voting; menu closed |
| `top-over-l-light` | `back-over-l-light` | 667×375 | Game over, 8 players, 2nd, voted; **menu open** |
| `top-over-c-dark` | `back-over-c-dark` | 1024×640 | Game over, 8 players, 2nd, before voting; menu closed |

On each board draw:

- The color strip, then the top row: "Room CODE" (muted text, the code in letter-spaced type) and the settings button at the row's right end. Choose, and use the same choice on every board unless a layout needs otherwise, whether the code sits centred in the row or beside the button, and, in landscape and computer during play, whether the row spans the screen or only the right-hand column's top so the board keeps its height
- No footer: nothing under the deck line, under the invite, under Back to the main screen
- The settings button at rest on the closed boards; on the three open boards the button in its open look and the menu open, placed away from its button as the menu placement rule says (below a top-right button), and over what it covers
- Keyboard focus on the settings button on one board (a callout is fine), the 2px `blue-500` outline at 2px offset
- Each board fits its window with no page scroll; give the arithmetic per layout (the height the footer had, the height the row takes, what moved), as the design system's v14 and v15 entries do
- Draw the 1280×800 computer Waiting (`roster-wait-c8-tall-light`, QR on screen) as a note only, no board: say in the return whether the row there is the same as at 1024×640

There is no loading, empty or error state of the row itself: the room code is always known when the screen renders, and the settings button has only closed, open and focused.

## Spec facts

### SPEC §8 Player screen (`/games/:code/controller`)

> Full height, no page scroll. A strip of the player's color across the top, and under it the top row (below).

> **Top row**: in every state and every layout, "Room CODE" and the settings button (Settings menu) sit at the top of the screen, under the color strip, the settings button at the top right as on every other page. There is no footer. Whether the code sits centred or beside the button, and whether the row spans the screen or, in landscape and in the computer layout during play, only the right-hand column's top so the board keeps its height, come from the design pass. The row takes the height the footer had, so the no-page-scroll windows below still hold with 8 players and 18 cards; in portrait during play it sits above the scoreboard. History: until ticket 214 "Room CODE" and the settings button sat in a footer at the bottom of the screen, in the computer layout during play directly under the deck line.

> - **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.
> - **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.
> - **Computer** (1024px wide and up, Tailwind `lg:`): a board-sized card grid on the left and a side column with the scoreboard stacked above the state's panel, SET! and its pill, so the board keeps the width.

> - **Deck**: "N cards left in the deck" under the board, centred on it; in a Deck levels room "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker, in the same place and every layout, with no number (Deck levels). Nothing sits under it: the room code is in the top row (above).

> - With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit.

> SET! sits in the same fixed slot across idle, locked out, someone else claiming and the No Set countdown, so the thumb never has to move.

Waiting (state 1):

> With 8 players and the invite, and on the host's screen the add-bot control, the level controls and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640, the roster scrolling inside itself where its 8 rows do not fit (the roster, above). The on-screen QR (above) never adds a page scroll or makes the roster scroll where it would not without it: a window with no room for it keeps Show QR. The exact layout, at which windows the roster scrolls and from which height the QR shows, come from the design pass.

> Where the window has no room for every row beside the rest of the waiting screen, the roster scrolls inside itself, never the page, as the game over standings do; the rows scroll, while "You're in", the add-bot control, the invite and I'm ready stay on screen.

> - The room code in large type, with "or open HOST and enter the code" (`join_host`), as on the big screen.

(That is the invite's own room code, which stays; the top row's "Room CODE" is a separate, small line.)

Game over (state 8):

> Portrait stacks everything; landscape and computer put the rank, the winner line and Play again in a left column and the standings on the right. With 8 players, one per preset color, the screen keeps no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer. On a shorter screen the list scrolls inside itself, never the page. The **Back to the main screen** link keeps its full touch target (44px) in every layout, and in portrait all 8 rows show at 375×667. On a portrait screen too short for that, the 12px gap above the Play again block gives first, shrinking to nothing, and only then does the list scroll inside itself, never the link or the page. Landscape and computer have no such gap: their standings are a column of their own.

### SPEC §8 Settings menu

> - **Opening it**: a settings button with the accessible name "Settings", always in the same place on a screen. On the pages that carry the account links (Accounts, Where an account shows), they sit beside it. Where it sits on each screen and how the menu opens (a sheet, a popover) comes from the design pass, but for two: on the player screen it sits at the top right, in the top row (§8, Player screen), as on the pages with account links; on the big screen it sits at the top right too, in every state and layout, the two columns and the small windows alike (§8, Big screen). History: until ticket 215 the big screen's sat at the bottom right, under the rail. It never moves SET!, the pill slot or the board, and it keeps the player screen's and the big screen's no-page-scroll rules (§8, Player screen; §10 Component)

> - **Closing it**: Escape, a tap outside it or its close button. A tap outside only closes the menu and never reaches what it lands on, so it cannot press SET!, pick a card or follow a link: a stray SET! costs a point. Escape and the close button return focus to the settings button; a tap outside leaves focus where it was. Leaving the page closes it too, so Back or Forward to that page shows it closed

> - **The game carries on under it**: an open menu never pauses play. Broadcasts keep updating the board, the scores and the status panel, and the menu stays open; on the portrait player screen it covers SET! until it is closed

> - **Outside every broadcast target**: the menu and its button sit outside the regions Turbo Streams replace (§7, Hooks), so a room update never closes it or resets it, unlike the QR sheet inside `#controller_status`

> - **Name and colors**: ... not on the big screen or the player screen, which show nothing of accounts

The player screen has no account links: nothing sits beside the settings button but the room code.

Note on "it covers SET! until it is closed": that sentence was written when the menu opened upward from the footer. If the menu opening below the top-right button no longer reaches SET! on the portrait board, draw it as it falls, and put it under Open questions so the spec line is corrected.

### SPEC §10 Visual system

> - **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike (the player screen's "Room CODE", the big screen's empty band text, "No one yet" and a locked player's entry on its scoreboard, the "/N" of a No Set vote count, the join page's hint under the colors, the tray slot numbers), and the placeholders in form fields, as the white-on-color rules in the meaning table below are. The labels of disabled controls are exempt, as WCAG makes them, and keep the disabled looks `docs/design-system.md` gives

### As built today (the code; the boards may differ by a pixel or two)

- The color strip is a 4px top border in the player's color on the full-height `main`, which has 16px padding
- The footer is one line, "Room CODE", 12px type on a 16px line, centred, 8px under the body, in muted text, the code letter-spaced. During play on a computer it is centred on the board column (it skips the 248px side column and the 32px gap)
- The settings button is placed out of the flow on that line, adding no height: 8px from the right edge on phones, 10px from the bottom; on a computer 40px from the right (Waiting, Game over) or at the board column's right edge during play
- The menu and its button sit outside `#controller_status`, the region every room update replaces

## Design rules (quoted from docs/design-system.md v23)

### Muted text role (Shared, colors)

> | Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |

### Settings button (Components)

> - Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:
>   - Pages (landing, join page, How to play, the form pages since v16, stats) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon. Big screen on small windows (v22): 44×44 on P1, 56×56 on P2, 36×36 (radius 10, 18px icon) on L1
>   - Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height
>   - Where it sits on each screen: Screens below. Since v18 the account links sit beside it on every page that carries them (Components > Account links); it never moves for them

### Settings menu (Components)

> - Settings menu (v6): a popover, 304×278 (290px tall as `SettingsMenu` draws it since v17; 355px with the v20 Name and colors link), radius 16, panel fill, strong border, menu shadow, 16px padding, 14px gaps, `role="dialog"`, `aria-label="Settings"`. No overlay and no dimming. With its button in the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Top to bottom:

> - Each option is a radio. The current choice is the selected segment (dark `gray-700`, light `gray-800`, white text), its radio checked. Keyboard focus: a 2px `blue-500` outline, offset 2px, on the focused segment (boards `s-play-p-picked-light`, `me-settings-theme`)

> - Board `SettingsMenu`, the component every menu board imports (v17: its `focus` prop takes `device`, `light` or `dark`); `me-settings-theme` (each Theme option selected and Match device focused in both themes, and the menu at 375 and 320 wide)

> - Placement: it opens away from its button, right-aligned to it, 8px from it, 12px on the big screen (`mb-3`, 108px from the bottom over the 96px-high corner button, as Screens > Settings button placement gives): below a top-right button (landing, join page, How to play), above a footer or corner button (Screens below). It covers SET! and part of the board while open on the player screen

> - Width (v17): `width: 304px; max-width: 100%`, so under the button's `max-w-[calc(100vw-2rem)]` cap it narrows on viewports under 336px (288px at 320px); the free space shrinks and is still shared, and no label is squeezed until the menu is under about 259px (a 291px viewport). At 375px the cap is 343px and the menu stays 304px. Height, icons, type, colors, radii and the track's padding and gap are unchanged

Use the `SettingsMenu` board for the open menu; do not redraw the menu itself.

### Settings button placement (Screens)

> - Landing: top-right, phone 20px from the top and 16px from the right, desktop 28px and 32px
> - Join page: top-right, 16px and 16px
> - Player screen, portrait: in the "Room CODE" footer, 8px from the right edge, in every state; the menu opens 8px from the right and 46px from the bottom
> - Player screen, landscape: play, on the Room line at the foot of the scores column (that line becomes a 28px row); Waiting, on the Room line under the invite; Game over, on the Room line under Play again and the Back to the main screen link (v15)
> - Player screen, computer: play, at the right end of the Room footer under the deck line, on the board column's right edge; the menu opens with its right edge there, 46px from the bottom. Waiting and Game over: 40px from the right of the 32px footer; the menu opens 40px from the right and 48px from the bottom

The three player screen lines are what this brief replaces; the landing and join page lines are the top-right placements the player screen now matches in spirit.

### Shared rules

> - The settings button never moves SET!, the pill slot or the board, and adds no page scroll. On the player screen it lives in the "Room CODE" footer row

> - The player screen settings button icon follows muted in both themes (dark `#7C8390`, 5.28:1; its bar is 3:1 as a graphic), so the "Room CODE" footer row stays one shade

> - New dark boards (v8 on) draw muted as `muted` `#7C8390` (the "Room CODE" footer, the player screen settings icon)

> - Player screen, landscape: the deck line is one 16px line in the scores column, after the Hide scores note and above the footer. Computer: the deck line and the "Room CODE" footer share one centre, the board column's

> - The muted text on the dark player footer ("Room CODE", the settings icon) is the v7 `muted` `#7C8390`, as the v7 rule says; the older game over boards still draw `#6B7280` (4.17:1 on `gray-950`), and this file wins

### Deck level line (Components)

> | Player portrait | 13px, secondary | 13px, weight 600, primary (dark `gray-50` 19.27:1, light `gray-900` 16.98:1) | 5px bars, 12px tall | the 24px slot under the board, centred |
> | Player landscape | 12px, secondary | 12px, weight 600, primary | 5px bars, 12px tall | one 16px line in the scores column, above the footer |
> | Player computer | 14px, secondary | 14px, weight 600, primary | 6px bars, 15px tall | the 28px line under the board, centred, the "Room CODE" footer directly under it |

### Player screen, during play (Screens)

> - Deck levels (v14, ticket 110): ... Portrait: the 24px deck slot holds a 16px line, the Hide scores note stays in the board's free band above the cards, nothing moves. Landscape: the scores column is 353px; eight rows 245px, an 8px gap, the note 14px make 267px, the deck line 16px, 4px and the footer 28px make 48px, so 38px spare (30px with the count's two lines); nothing, SET!, the pill slot or the board moves. Computer: the deck line is the 28px slot the count had, the "Room CODE" footer 28px directly under it, both centred in the board column so they share one centre; the note stays on the panel's top border and the panel keeps its size. Each layout keeps its no-scroll rule with 8 players and 18 cards

### Player screen, Waiting (Screens)

> - Waiting in one numbered column (v23, tickets 212, 213, 216, 217, 218; Shared: Rules added in v23): the roster is one numbered row per player in every layout, scrolling inside itself where the rows do not fit, so no Waiting screen scrolls and no part leaves the screen; ... The fit budgets above (v13, v14, v21) no longer bind the roster: the list takes what the fixed parts leave, about 5 rows in portrait 375×667 with one option line, 4.5 in landscape 667×375, 5 at 1024×640, 7 at 1024×720 and all 8 at 1280×800.

> - Boards `roster-wait-p8-dark`, `roster-wait-l7-light`, `roster-wait-c8-dark`, `roster-wait-c8-tall-light`, `roster-wait-p4-guest-light`, self-contained, imported by none. They win over the `name-wait-*`, `lvl-wait-*`, `bot-remove-*`, `bot-waiting-*`, `hide-waiting-p8-dark` and `deck-waiting-p8-light` boards for the roster, the header, the add-bot row and the invite, except for the part gap on other players' rows, where `roster-wait-p4-guest-light` draws the built 4px and ticket 203 decides. The footer ("Room CODE" and the settings button) is drawn as built; ticket 214 moves it next

### Player screen, Game over (Screens)

> - Game over fit with the link, 8 players (v15, arithmetic on the boards' line heights; the voted and not-voted boxes have the same height). Portrait 375×667: body content 553px (581 less 28 padding); the top block is 136px (16 label, 64 rank, 18, 20, three 6px gaps), two 12px gaps, Play again and the link 100px (56 + 44), so 553 − 136 − 24 − 100 = 293px for a list that needs 8 × 32 + 7 × 4 = 284px: all 8 rows show with no inner scroll, 9px spare on this arithmetic. As built it is 289px, so 5px spare (the arithmetic ran 4px long; measured in ticket 126), and the 12px gap above the Play again block shrinks to nothing before the list scrolls inside itself, which it then does under about 650px of screen height (about 662px without the shrinking gap). Landscape 667×375: content 345px (375 − 6 − 24); the left column is header 32 + 6 + label 16 + 6 + rank 70 + 6 + 18 + 6 + 20 = 180px, a 6px gap, then the voted line 50 + the link 44 + 2px + the Room line 28 = 124px, 310px, 35px spare (79px before); the standings column is untouched, 8 × 34 + 7 × 4 = 300px. Computer 1024×640: the left column's content is 474px; the centred group was 312px (14 label, rank 114, 22, 28, the 28px gap, button 60, plus 10px gaps) and is 356px with the link, 118px spare; the standings panel is unchanged (428px of 474px); the group is centred, so the rank, winner line and Play again rise 22px, and the settings button stays in the footer

Portrait Game over has 5px spare as built with all 8 standings rows: the top row must cost no more than the footer did there.

## Boundaries

- Change no existing board. Draw the 9 new boards above as copies; the boards they come from stay as they are
- Every part of a board this brief does not name (the roster, the invite, the scoreboard, the board, the status panel, SET!, the pill, the standings, Play again, the link) stays exactly as the board you copy draws it; where that board and the built app differ in those parts, the code is the truth, and this brief does not change them
- The `roster-wait-*` boards are design work not yet built (tickets 212, 213, 216, 217, 218): copy them for the Waiting bodies, never edit them
- The big screen is out of scope: do not touch any big screen board
- New boards go in a new row on the canvas, labelled with ticket 214

## The return

When the design is done, write the return in exactly this format:

```
Design return for tickets 214.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Write `None` under a heading with nothing in it. Begin the return with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

Under New or changed rules, give the replacement text for the three player screen lines of Settings button placement, the player screen size of the Settings button component, the menu Placement line, and the Shared rules that name the "Room CODE" footer, so each can be swapped in whole. Under Artboards added or changed, list each board with its size, theme and state, and the fit arithmetic per layout.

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
