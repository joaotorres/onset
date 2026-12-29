# 271: Exit the current game from the big screen and go back to the initial screen

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Game lifecycle
Model:
Effort:
Changelog: The big screen and the TV screen have a link out of the room at any point, and the players' game carries on.

## Request

On the "big screen" there should be a way to exit the current game and go back to the "initial screen".

What exists today, checked at filing: the big screen (`/games/:code`) links to the landing only once the game has ended (**Back to the main screen**, SPEC.md, Leaving after the game), with nothing while the room waits or plays. The TV screen (`/tv/:code`) has no link or control in any state (SPEC.md, TV screen, What it shows), so nothing on it leads back to its start page, `/tv`.

Left to triage: the request does not say whether it means the big screen, the TV screen or both, nor what exiting does to the room for the people still in it.

## Spec references

- SPEC.md, Leaving a shared screen (the whole section); Leaving after the game
- SPEC.md, §8 Big screen: The way out, Fit, Small windows, The settings button
- SPEC.md, TV screen: What it shows; How it updates (Swapped only when changed, Lost connection, Scripts off); How it is built and drawn (Not used in its CSS or script, Size)
- SPEC.md, §7, Hooks that must survive any markup change (Keyboard focus survives a redraw)
- SPEC.md, §17 Custom events, `main_screen_opened`
- DESIGN (`docs/design-system.md`, v32): Shared: Rules added in v32; Components > Back to the main screen link, TV status row, Back to the start page link, Settings button placement; Screens > Big screen, TV screen. Boards `leave-big-wait720-dark`, `leave-big-play720-light`, `leave-small-p-dark`, `leave-small-l-light`, `leave-tv-play-720-dark`, `leave-tv-wait-1080-dark`

## Scope

**The big screen's link.** One `<a>` to `/`, "Back to the main screen", on `/games/:code` while the room waits and plays, on every big screen, the host's or not. It stands outside every hook root, so no room update replaces it, with an `id` of its own (`main_screen_link` stays the ended link's). It is gone once the game ends and back after Play again, both with no reload, following the state the page shows. One element in every layout, placed and sized by CSS as Components > Back to the main screen link gives for wide (under and from 1010px tall), P1, P2, L1, L2 and L3.

**What moves for it, landscape small windows only.** While playing, the room tile goes under the settings button at the column's whole width (224px L1, 288px L2, 320px L3); once ended it stays beside the button. L2 windows under 520px tall take L1's scoreboard rows in every state (24px tall, 2px apart, L1's name, score and mark sizes); their heading, tiles, button and link stay L2's.

**The TV screen's link.** One `<a>` to `/tv`, "Back to the start page", at the left end of the status row on `/tv/:code` in every state, outside `#tv_room`, so a poll never replaces it. "Reconnecting…" and the no-JavaScript line follow it, 3.2vh on and on its baseline, the second at 2.2vh. Its look and `tv-focus` ring as Components > Back to the start page link. Nothing is focused when the page opens; in `tv.js` the first arrow key pressed while nothing has the focus puts it on the link.

**Telemetry.** `main_screen_opened` gains `status`: from the new link the state the page shows at the tap (`waiting` or `playing`), `ended` from both game over links. Nothing from the TV screen.

The comments in the TV room's partial and in the `main-screen-link` controller that say there is no link, or two links only, are brought up to date.

Must not touch: the ended link's look and place, the player screen but for `status` on its event, the portrait rows, the wide layout's 40px padding, the TV's board, band and rail, any route or controller action.

## Acceptance criteria

Big screen:

- Waiting and playing, with and without the `host_game` cookie, the page shows exactly one "Back to the main screen" link, to `/`; ended, only the one under Play again
- With the page open and no reload: the link stays from waiting to playing, goes when the game ends and is back after Play again
- Focused by Tab, it keeps the focus through a join, a vote, the start of play, a claim and its result. The page opens with the focus not on it
- Following it opens the landing in the same tab with no confirm, and the room's status, scores, votes and players are the same after. The browser's Back shows the room as it is by then, and in the host's browser Start game still works
- `main_screen_opened` goes out once per tap, as a beacon: `big_screen` with `waiting`, `playing` and `ended`, `player` with `ended`
- Measured at 1280×720, 1280×800, 1366×768 and 1920×1080, waiting with the three option lines and 8 players of 20-character names with 3 bots, and playing with 18 cards: the link has v32's place and size, the same in both states, and its focus outline ends above the play area; the play area, the rail and the settings button have not moved
- The same at 375×667, 360×640, 390×844 and 768×1024, with and without "Scores hidden": the link is in the Players line, overlaps neither the label nor the note, and no row moves
- The same at 667×375, 640×360, 844×390, 1280×600 and 1024×768: the link is at the head of the right column, centred on the settings button and clear of it, in one place waiting and playing. Playing, the room tile is under the button, 224, 288 and 320px wide; ended, beside it, 180, 224 and 256px
- At 932×430, 1280×420, 1280×480 and 1280×519, 8 players with 3 bots, waiting, playing and ended: scoreboard rows are 24px tall and the last ends inside the window. At 1280×520 the rows are 36px
- No page scroll and nothing overlapping at any size above, in both themes; the link's colors, hover and focus are v32's

TV screen:

- `/tv/:code` has one link, "Back to the start page", to `/tv`, waiting, playing and ended, and no other control. `/tv/:code/state` carries no link and is still the same body while nothing changes
- The page opens with nothing focused, and Enter then does nothing. The first arrow key, any of the four, or Tab focuses the link with the `tv-focus` ring; Enter then opens `/tv`. It keeps the focus when a poll swaps the room
- With scripts off, Tab reaches it and it works
- "Reconnecting…" and the no-JavaScript line show after the link and move nothing, clear of the deck line at 1280×720 with "12 cards left in the deck" and with each deck level
- At 1920×1080, 1920×980, 1536×780 and 1280×720, waiting with the three option lines, playing with 18 cards and ended, 8 players of 20-character names: the link is in one place, inside the 5% margins, its ring included; no page scroll, nothing overlapping
- The banned-features spec passes on the changed CSS and script

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: request specs for which link shows in each state on both screens, then system specs for the state changes with no reload, the kept focus, the arrow keys, the event's `status` and the sizes above. Existing specs this changes: `spec/requests/tvs_spec.rb` ("has no link and no control on the room"), `spec/requests/games/main_screen_link_spec.rb`, `spec/system/telemetry_main_screen_spec.rb`, `spec/system/big_screen_small/top_row_spec.rb` (the tile beside the button while playing), `spec/system/tv_screen/lost_connection_spec.rb` (the line's place and the no-JavaScript size). `spec/system/keyboard_focus/`, `spec/system/big_screen_fit/`, `spec/system/big_screen_small/` and `spec/assets/tv_browser_features_spec.rb` must keep passing. Each new spec file stays under 8 s.

## Out of scope

- Ending the game, removing a player or telling anyone from either link
- A way out on the player screen before the game is over
- A confirm step, an icon or a button look
- Any other control on the TV screen
- Triaging or closing ticket 259, whose overflow the L2 rows above also cover

## Comments

Design gap: SPEC gives a way out of a room only once the game has ended (Leaving after the game), and only on the big screen and the player screens. No sentence decides a way out while the room waits or plays, and one forbids any on the TV screen ("There is no control and no link on the room's screen", TV screen, What it shows, which also names **Back to the main screen** among what it lacks). Known from SPEC, so not asked: leaving after the game changes nothing in the room and any browser may do it; a room nobody touches is deleted after 24 hours (§12); the TV reopens a room by its code on `/tv`; the big screen has one address, `/games/:code`, and the player screen links to it only while waiting (**Show on a big screen →**). What is left, for triage:

**Which screen.** The Request says "big screen" and "initial screen", and the app has two shared screens: the big screen (`/games/:code`) and the TV screen (`/tv/:code`).

**1.** Both, each going back to where it starts: the big screen to the landing (`/`), the TV screen to its start page (`/tv`), where a new room is one press away (recommended). Neither has a way out during a game today, and a TV showing a room has none at all.

**2.** Only the TV screen, back to `/tv`. A laptop showing the big screen keeps its link for the game over screen alone.

**3.** Only the big screen, back to the landing. A TV still needs its browser's own controls to leave a room.

**What exiting does to the room.** People may still be playing on their own screens.

**4.** Nothing: only this screen leaves. The players carry on, and the room can be opened on the screen again (recommended). It is what the link after the game does, and it needs no host check, so anyone at the screen can use it, a TV included, which is never the host.

**5.** It ends the game for everyone. Only the host could be allowed to, so the TV could not offer it, and the players would need to be told why their game stopped.

**When it shows.**

**6.** In every state: waiting, playing and ended, always in the same place (recommended). On the big screen's ended state the link under Play again already does this, so that one stays and no second one shows.

**7.** While waiting and ended only. Nothing is added beside a running game, but a game people walked away from keeps the screen until its address is changed by hand.

**A confirm step.** A stray press during a game would take the shared screen away from the table.

**8.** None, given 4: the game is untouched, and the room comes back with the browser's Back, or with its code on the TV (recommended).

**9.** A confirm while playing only, such as "Leave this room?" with Leave and Stay. One more press each time, and on the TV one more thing to work with a remote. With 5, a confirm is needed in any case.

**Its words.**

**10.** The big screen keeps **Back to the main screen**, the words it already uses after the game, and the TV screen says **Back to the start page**, since it leads to `/tv` and not to the landing (recommended).

**11.** The same words on both, **Exit the game**: closer to the Request, but it reads as if the game stops, which 4 does not do.

**The TV remote's focus**, if the TV screen gets it. It would be the only control on that screen.

**12.** The page opens with nothing focused; the first press of an arrow or Tab reaches the link and shows its focus ring, and it keeps the focus when the room updates (recommended). An OK pressed by accident does nothing.

**13.** The link has the focus from the start: one press leaves, by accident too, and its ring shows on the screen for the whole game.

To write into SPEC with the answers, not asked: TV screen, What it shows (no control and no link) and the glossary's TV screen ("the room it then shows has no controls"), if the TV gets it; Leaving after the game ("Once a room has ended"), its Where and its How it opens ("since the game is over and nothing is lost"); §8 Big screen's Fit and Small windows, which must hold with the link in the states it is added to; and §17's `main_screen_opened`, whose `screen` means a game over screen today, the TV screen sending no telemetry.

Gap settled in triage, 2026-12-25: SPEC gains a new section, Leaving a shared screen; §5, §8 Big screen (The way out, Fit, Small windows), TV screen (What it shows, Size), Leaving after the game, §17 and the glossary follow. No brief yet: the ticket waits for its design pass.

Decided for you: both shared screens get a way out, the big screen to the landing and the TV screen to its start page, `/tv`, because neither has one during a game and a new room is one press away from each. Instead of: only one of the two.

Decided for you: leaving changes nothing in the room, only this screen goes and the players carry on, because the link after the game works so and it needs no host check, so the TV can have it too. Instead of: ending the game for everyone, by the host only.

Decided for you: the way out shows while waiting, while playing and once ended, because a game people walked away from would otherwise keep the screen; on the big screen the link under Play again stays the ended state's only one. Instead of: only while waiting and ended.

Decided for you: no confirm step, because nothing is lost and Back, or the room's code on the TV, brings the room back. Instead of: "Leave this room?" while playing.

Decided for you: the big screen says **Back to the main screen**, as after the game, and the TV screen **Back to the start page**, because "exit the game" would read as if the game stops. Instead of: **Exit the game** on both.

Decided for you: the TV's room page opens with nothing focused and the first arrow or Tab reaches the link, because an OK pressed by accident then does nothing. Instead of: the link focused from the start.

Decided: `tv.js` moves the focus to the link on the first arrow press, because a page with nothing focused may give a remote's arrows nowhere to go. Instead of: leaving it to each TV's browser.

Decided: `main_screen_opened` gains `status` (`waiting`, `playing` or `ended`), because `screen` alone no longer says the game was over. Instead of: a new event. The TV screen still sends none.

Decided: the built big screen and TV boards (`win-big-wait720-dark`, `cog-big-*`, `cog-small-*`, `tv-wait-720-dark`, `tv-play-*`, `tv-ended-1080-dark`) stay as they are and six new boards draw the link, because what changed since (258's hero text, 262's TV card corners, 268's TV start page) sits in parts the link does not touch, where the code is the truth. Instead of: redrawing them from the code first.

Design entry, 2026-12-25: v32 (`docs/design-system.md`, Shared: Rules added in v32). The return proposes no behaviour and leaves no question open.

Decided: on the big screen's landscape small windows (L1, L2, L3) the room tile sits under the settings button at the column's whole width while playing, because the link takes the place beside the button and keeps it from waiting to playing. It changes v25's rule; once ended the tile stays beside the button. Instead of: the tile beside the button at 180, 224 and 256px.

Decided: L2 windows under 520px tall take L1's scoreboard rows (24px, 2px apart) in every state, because the tile under the button would push 8 players off the bottom of a window such as 932×430 while playing, by about 66px, as ticket 259 reports for waiting. By the built sizes the column is then 366px of the 380px a 420px window has. It covers 259's waiting room too, so once this is built 259 has only its check left. Instead of: L2's 36px rows, which the drawing checked at 1280×600 only.

Decided: the TV screen's status row holds the link at its left end in every state, the message follows it 3.2vh on, and "This screen needs JavaScript to update." is 2.2vh, because that row is the one place that moves nothing. It changes v30's rule for waiting, playing and ended. Instead of: the message at the left end, 2.7vh.

Decided: the TV room's link takes the `tv-focus` ring, because the 2px outline is too thin from across a room. It changes v30's "on the code form only". Instead of: the 2px `blue-500` outline.

Decided: the room tile keeps the address and the deck line stays right-aligned, because the two `leave-small-*` boards draw a "Host:" line and a left-aligned deck line by mistake, not as a change the return lists. Instead of: following those boards there.

Design conflicts with TV screen, How it updates: SPEC puts "Reconnecting…" "at the top left in a row of its own"; in v32 the link holds the left end of that row and the message follows it. Where it sits only: it still covers nothing and moves nothing. Triage rewords SPEC to "after the link, in the status row".

Triage, 2026-12-25: v32 covers the request, so gate 2 holds, and the conflict above is settled.

Decided: SPEC now puts "Reconnecting…" after the **Back to the start page** link in the status row (TV screen, How it updates), because v32 gives the link that row's left end and the line still covers and moves nothing. Instead of: the line at the left end, with the link elsewhere.

Decided: one ticket for both screens, because it is one link on each and one build holds them. Instead of: a split into the big screen and the TV screen.

Decided: the big screen's link is one element outside the parts room updates replace, because it then keeps the focus from waiting to playing. Instead of: a copy drawn inside the board in each state.

Decided: CHECK fails on gem advisories only (bootsnap, kamal, rdoc, rubyzip), which this build did not touch, so it is committed as it is. The importmap audit and Brakeman, run on their own, find nothing. Instead of: updating gems here.

> *Added by the quick review 20261225-210543.*

Deferred (batch spec-helpers): move the loop that fills a TV room with `LONG_NAMES`, 3 of them bots, written twice in `fill_room` in `spec/system/tv_screen/leave_link_fit_spec.rb` and `spec/system/tv_screen/waiting_fit_spec.rb`, to the "tv screen" context in `spec/support/system/tv_screen.rb`, the three start votes staying in `waiting_fit_spec.rb`. Filed as 251.

Deferred (park): in `spec/system/big_screen_small/short_rows_spec.rb`, also check `small_misfits` in every state and `leave_link_misfits` while waiting and playing, in both themes, at 932×430, 1280×420, 1280×480 and 1280×519, where the review measured no overlap; and add 844×390 to the ended example in `spec/system/big_screen_small/top_row_spec.rb`. Parked in docs/tidy-backlog.md.

Deferred (batch spec-helpers): Add a `with_scripts_off` block helper to the "tv screen" context (`spec/support/system/tv_screen.rb`) that sends `Emulation.setScriptExecutionDisabled` with `value: true`, yields, and sends `value: false` in an `ensure`, and use it in the three examples that write those calls out: `spec/system/tv_screen/leave_link_spec.rb` ("works by Tab and Enter with scripts off"), `spec/system/tv_screen/leave_link_fit_spec.rb` (the deck line example) and `spec/system/tv_screen/lost_connection_spec.rb` ("says the screen needs JavaScript with scripts off"). Specs only.
