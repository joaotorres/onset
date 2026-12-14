# 214: Settings cog and room code move from the footer to the top

Status: deployed
Kind: visual
Blocked by: 212, 213, 216, 217, 218
Priority: normal
Feature: Settings button placement
Model:
Effort:
Changelog: On the player screen the room code and the settings button now sit together at the top right instead of in a footer, and the settings menu opens below the button.

## Request

The settings cog and the room code move from the footer to the top of the screen, the cog at top right as convention has it.

Triage decides whether the room code goes top middle or top right beside the cog, and whether the same placement applies to the app's other screens (the user expects it could: big screen, landing and content pages each carry the cog today).

## Spec references

- SPEC §8 Player screen (the opening paragraph, Top row, the Deck bullet of "Shared by all three during play", state 8 Game over)
- SPEC §8 Settings menu (Opening it, Closing it, The game carries on under it, Outside every broadcast target)
- SPEC Leaving after the game (What it is)
- `docs/design-system.md`: Shared: Rules added in v24; Components > players/controller/_header, Settings button, Settings menu (Placement), Deck level line; Screens > Settings button placement and Player screen (Waiting, during play, Game over); boards `top-wait-p8-dark`, `top-wait-l7-light`, `top-wait-c8-dark`, `top-play-p8-dark`, `top-play-l-light`, `top-play-c-dark`, `top-over-p-dark`, `top-over-l-light`, `top-over-c-dark`

## Scope

The player screen only (`/games/:code/controller`): its page view, the waiting, play and game over bodies it renders (the header partial, the game over columns) and the settings partial's player screen variant.

- Remove the "Room CODE" footer, and in landscape Game over the left column's Room line, in every state and layout
- Put "Room CODE" and the settings button together at the top right, "Room CODE" just before the button, as Shared: Rules added in v24 sizes them:
  - Portrait, Waiting and Game over: at the right end of the name header; the header's score (where it shows) moves to right after the name, the name truncating before it
  - Portrait, play: a 28px row under the color strip, above the scoreboard
  - Landscape: at the top of the right-hand column (the invite column on Waiting, the scores column during play, the standings column on Game over), so the board and the action column keep their height; the deck line sits at the foot of the scores column
  - Computer, Waiting and Game over: at the right end of the 64px header, score after the name
  - Computer, play: a 32px row across the top of the screen, `main`'s top padding trimmed as v24 says; the deck line stays centred under the board with nothing under it
- The settings button: 40×28 with a 16px icon in portrait and landscape, 40×32 with an 18px icon on computer in every state; "Room CODE" in the muted text at the v24 sizes
- The settings button and its menu stay outside every broadcast target (`#controller_status` included), as today: where the header is inside a replaced region, the button is placed at its right end without being rendered inside it, so a room update never closes or resets the menu
- The menu opens below the button, 8px under it and right-aligned to it, in every state and layout
- What v24 adds beyond the move (the header's score after the name, the 40×32 computer button in every state, `main`'s 12px top padding in computer play) goes in as drawn

Must not touch: the big screen (ticket 215), the pressed and pending looks (219), the roster, invite, QR, header score rules and add-bot controls (212, 213, 216, 217, 218) beyond moving the header's score next to the name, the menu's contents, the Closing it behaviour (already built), the board, SET!, the pill slot and their sizes.

## Acceptance criteria

- On every player screen, in portrait (375×667), landscape (667×375) and computer (1024×640 and 1280×800), Waiting, during play and Game over: no footer; "Room CODE" with the room's code and the settings button ("Settings") show at the top of the screen, under the color strip, the button's right edge at the right of the screen or of its column (portrait 8px from the screen's right edge) and "Room CODE" immediately before it on the same line
- Portrait during play: the row sits above the scoreboard; nothing renders below SET!'s pill slot
- Landscape during play: the board's top is at the top of the screen under the strip, as before, and the row sits at the top of the scores column; the deck line is the last thing in that column
- Computer during play: the deck line is the last thing under the board, with nothing under it
- Portrait and computer Waiting (in a room without Hide scores) and Game over: the header's score follows the name directly, and "Room CODE" and the button sit at the header's right end; a 20-character name truncates with an ellipsis and never pushes the code or button out
- Landscape Game over: no Room line in the left column
- With 8 players and 18 cards there is no page scroll at 375×667, 667×375 and 1024×640 in every state, the host's Waiting screen with the add-bot control and bot controls included; on Game over at 375×667 all 8 standings rows and the Back to the main screen link show
- The settings button opens the menu below it, right-aligned, in each layout and state; in portrait during play the open menu's bottom is above SET!'s top
- With the menu open, a room update (a ready vote, a claim) leaves it open; a tap on SET! while it is open only closes it, no claim starts (existing behaviour, kept)
- The button is 40×28 in portrait and landscape and 40×32 on computer in every state
- Light and dark themes: "Room CODE" holds 4.5:1 on its ground (`muted` dark, `gray-500` light)

## Verification

`bin/test-all && bundle exec standardrb`

Write first: system specs, one file per layout, for the top row in Waiting, play and Game over (the positions and the no-footer checks above, the 8-player and 18-card no-scroll windows, the menu's place and that it ends above SET! in portrait play), replacing the computer `footer*` specs that assert the old footer; update the existing specs that find "Room CODE" or the button by the footer (the player screen theme and dark contrast specs among them), and the settings menu spec that a room update keeps the menu open, on the player screen with the button at the top.

## Out of scope

- The big screen's settings button and room tile (ticket 215)
- The pressed and pending looks on the settings button and the menu (219)
- Any change to the menu's contents, width or close behaviour
- Moving "Room CODE" or the button on the landing, join page, How to play, stats or form pages, which already have the button at the top right
- The roster, invite, on-screen QR, Hide scores header slot, bot rows and add-bot buttons (212, 213, 216, 217, 218)

## Comments

Design gap: SPEC §8 Player screen says "A strip of the player's color across the top, "Room CODE" footer", and its Deck bullet puts that footer directly under the deck line in the computer layout during play, centred on the board, so SPEC places the room code where the request moves it from. Where the settings button sits is the design pass's (SPEC §8 Settings menu, Opening it), and the landing, join page, How to play, stats and form pages already carry it at the top right (design system, Settings button placement): only the player screen and the big screen have it at the bottom.

**The room code at the top of the player screen.** The footer holds only the code and the settings button, so moving both removes it and gives its height to the body; in portrait during play the new top row sits above the scoreboard, with 8 players and 18 cards still fitting 375×667.

**1.** One top row in every state and layout, under the color strip, the settings button at its right end and the room code in it, the footer gone; whether the code is centred or sits beside the button left to the design pass (recommended: where it sits in the row is how it looks, and the footer's height pays for the row)

**2.** As 1, the room code centred in the row

**3.** As 1, the room code at the right beside the settings button

**Other screens.**

**4.** The player screen only; the big screen keeps its settings button bottom right and its room tile in the rail (recommended: the big screen's top right holds the deck line and the rail's room tile, and its small-window layouts from ticket 205 are still marked exploring on the canvas)

**5.** The player screen and the big screen, the big screen's settings button moving to the top right too

Gap settled in SPEC §8 Player screen (the new Top row paragraph, the Deck bullet), §8 Settings menu (Opening it) and §10 Visual system (the muted text list); checked against the spec changes since deploy-20261212-1515 (212's roster and 213's on-screen QR, same screen: both sit in the waiting body, and 213's QR sits above the invite's own room code, not the footer's, so the top row takes neither's room) and the open tickets' requests (none moves the footer, the settings button or the room code). Next: the design pass draws the top row in every state and layout.

Decided: on the player screen "Room CODE" and the settings button move to one top row under the color strip in every state and layout, the button at the top right, and the footer goes; whether the code is centred or beside the button, and whether in landscape and computer during play the row spans the screen or only the right-hand column's top, are left to the design pass, because the request left the code's place to triage and where something sits in a row is how it looks, while a full-width row in landscape would cost the board height the footer never took. Instead of: the code fixed centred, or fixed beside the button.

Decided: the big screen keeps its settings button bottom right, under the rail, and its room tile in the rail; the landing, join page, How to play, stats and form pages already have it top right, so the move applies to the player screen alone, because the big screen's top right holds the deck line and the rail's room tile, and its 8-player rail fit (tickets 67, 71) and small-window layouts (ticket 205) were built around the bottom-right corner, a refit of every big screen layout that is a ticket of its own. Instead of: moving the big screen's button to the top right in this ticket.

Decided: the big screen's move is filed as a follow-up of its own (Deferred below), because the request expected the placement could apply there too and filing is undone with wontfix. Instead of: dropping it.

Decided: held for the next round, its brief folder 20261212-212-213-216-217-218, because the top row in every state and layout needs 9 boards (Waiting, play and game over in portrait, landscape and computer), over the 6-board round once 212 and 213 take 4. That round's Waiting boards keep the "Room CODE" footer as built, for this ticket to move. Instead of: briefing it in this round, over the cap.

Decided: the built player screen boards `deck-play-p8-dark`, `deck-play-l-light`, `deck-play-c-dark`, `back-over-p-dark`, `back-over-l-light` and `back-over-c-dark` are left as they are and copied into new `top-*` boards, the code being the truth for the parts the brief does not touch, because the footer they draw has not changed since build 46 (2026-11-19, before v14 and v15 drew them) and no ticket since changed the parts this brief moves. Instead of: redrawing them from the code first.

Decided: the Waiting boards are copied from the unbuilt `roster-wait-p8-dark`, `roster-wait-l7-light` and `roster-wait-c8-dark` (tickets 212, 213, 216, 217, 218, exploring) into new boards, never edited, because their bodies are the design those tickets build and this ticket only moves the footer they draw as built. Instead of: drawing Waiting from the built `bot-waiting-*` boards, which v23 replaces.

Deferred: Big screen: the settings button moves from the bottom right to the top right, as on the player screen and every other page, in every layout (two columns and the small windows), keeping the 8-player rail fit and no page scroll. Filed as 215.

Design question: with the settings button at the top right the portrait menu runs 42px to 332px during play and SET! sits at 503px to 607px, so SPEC §8 Settings menu, "The game carries on under it", saying "on the portrait player screen it covers SET! until it is closed", no longer holds. A tap on SET! while the menu is open is already settled by "Closing it" (a tap outside only closes the menu and never reaches what it lands on); the design tool recommends keeping that, so the SPEC sentence needs rewording only. SPEC §8 Leaving after the game's "the link sits under the last thing above the footer" is stale the same way.

Decided: design-entry v24 takes the return as drawn: "Room CODE" and the settings button sit beside each other at the top right, at the right end of the name header on portrait and computer Waiting and Game over (no row of their own, so the body gains the footer's height instead of the row taking it), in a 28px row under the strip during play in portrait, in a 32px row across the whole top during play on computer, and at the top of the right-hand column in landscape; the header's score moves from the header's right end to right after the name; the computer play button grows from 40×28 to 40×32; the rules changed are v6, v7, v8, v14, v15 and v23's footer lines, Components > Settings button, Settings menu (Placement), Deck level line and Screens > Settings button placement, because the Request and the settled gap moved the footer to the top and left the code's place and the row's width to the design pass, the canvas's 9 boards match the return, and the computer play row spans the screen since over the side column only it would leave 546px for the column's 562px. Instead of: a centred code, or a row over the right-hand column only on computer during play. Triage checks SPEC's "the row takes the height the footer had": on Waiting and Game over in portrait and computer the row takes none.

Triage: design pass v24 (8b379a9) covers this ticket; v25 (7fc2a55) leaves the player screen's top row as it stands. The Design question and the stale lines are settled in SPEC §8 Player screen (Top row), §8 Settings menu (The game carries on under it) and Leaving after the game (What it is), and the design system's Open questions item marked answered; checked against the spec changes since deploy-20261212-1515 (212, 213, 215, 216, 217, 219: none says where the player screen's menu opens or what it covers, 219's pressed look on the settings button and the menu is independent of their place) and the open tickets' requests (none moves the player screen's top row).

Decided: SPEC §8 Settings menu, The game carries on under it, now says the player screen's menu opens below its top-right button, covers part of the board or the Waiting and game over body, ends above SET! in portrait during play, and that a tap on SET! or anything else outside it only closes it, with a history line, because "Closing it" already settles the tap and the design tool recommends keeping it. Instead of: a new rule letting a tap on SET! through while the menu is open.

Decided: SPEC §8 Player screen, Top row, now states what v24 drew (the code just before the button, at the header's right end on Waiting and game over in portrait and computer with the score after the name, its own row in portrait play and across the top in computer play, the right-hand column's top in landscape) and "never takes more height than the footer had" in place of "takes the height the footer had", because on portrait and computer Waiting and Game over it takes none. Instead of: leaving the "come from the design pass" sentence, now settled.

Decided: SPEC Leaving after the game says the player screens' link sits last, at the foot of the screen in portrait and of its column in landscape and computer, in place of "under the last thing above the footer", because the footer is gone. Instead of: keeping the stale line.

Decided: blocked by 212, 213, 216, 217 and 218, because the `top-wait-*` boards are drawn on those tickets' Waiting bodies and header, and the landscape Waiting fit (32 + 10 + 303 = 345 of 345px) is measured against them, so building the top row after them keeps the fit honest and the header partial changed once at a time. Instead of: building it now against the built Waiting body.

Decided: Priority normal, Feature "Settings button placement" (215 is the same feature on the big screen), Model empty (a visual layout change), no Security, because it is the user's own layout request, not polish of a follow-up, and touches no auth or privacy. Instead of: low priority.

Decided: the computer Waiting and Game over get the 64px name header (name, score, then "Room CODE" and the button at its right end), and the in-panel name rows show in landscape only, because v24 draws the code at the computer header's right end and the old computer layout had no header to hold it. Instead of: a separate top row over the computer panels.

Decided: in landscape during play the deck line moves to the foot of the scores column and the board's own copy is hidden there, so the board gains its 24px, because the ticket puts the deck line last in that column and the board keeps its top under the strip. Instead of: two deck lines, or the board's line kept with the column's.

Decided: the settings button is placed absolutely in `main`, outside `#controller_status`, at tops measured to line up with each header or row (the menu tops land at portrait play 42, Waiting and over 56, landscape 56 and 58, computer play 56, computer Waiting and over 60, a few pixels off the v24 figures of 50, 56, 46 and 62), because the button must stay outside every broadcast target and the geometry follows the rows' stated heights and padding. Instead of: rendering the button inside the replaced header.

Decided: the portrait header is 52px with a -12px top margin and keeps its "Score" label, so the row adds no height over the footer's, the Game over standings fit windows moving 32px down (375×618 spends the gap, 375×608 scrolls). Instead of: dropping the label to save width.

Decided: the slow new specs are split by state (portrait play, its menu, Waiting, Game over) to stay near the 8 s limit, and the settings menu spec's tap test runs at 375×667 with the menu over the board's top, since on computer the menu now covers the first card. Instead of: one file per layout.
