# 123: A way back to the main screen once the game ends

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Game lifecycle
Model:
Effort:
Changelog: Once a game ends, a "Back to the main screen" link takes you to the main screen from the big screen and from every player's phone, under Play again (under the "Ready" line once a player has voted). Long names on the winners' podium are cut with an ellipsis, and the big screen's ended spacing is a little tighter on wide windows.

## Request

Once the game ends, present an option to go to the main screen after the game, besides just "Play again".

## Spec references

- SPEC.md, Leaving after the game (the link, where, what it does, how it opens, telemetry)
- SPEC.md, §8 Big screen, Ended and Fit (the link inside the ended fit; the podium names on one line, cut with an ellipsis)
- SPEC.md, §8 Player screen, state 8 Game over (the link under Play again or under the voted line; the 44px link, the gap that gives first)
- SPEC.md, §17 Custom events (`main_screen_opened`)
- docs/design-system.md v15: Shared: Rules added in v15; Components > Back to the main screen link; Screens > Big screen (Ended, Back to the main screen; Fit with the link; a long podium name) and Screens > Player screen, Game over (Back to the main screen; Game over fit with the link); Open questions (the three ticket 123 entries)

## Scope

- Big screen Ended state (`app/views/games/_board.html.erb`, the `game.ended?` branch): a **Back to the main screen** link under Play again, on every big screen (host or not; Play again itself is shown to all as built). Sizes, gaps, colors, underline, hover and focus as Components > Back to the main screen link draws them, stepping with the window's height (24px text from 1010px tall up; 20px text on a 24px box under 1010px; the gap above 24, 16 or 8px)
- Player screen Game over (`app/views/players/_controller_status.html.erb`, the `game.ended?` branch): the link under Play again, or under the "Ready ✓ · waiting for n more" line once voted, in portrait, landscape and computer: the 44px block, centred text, no gap above it, 16, 15 and 18px text, the colors and hover rule of the component. It sits on the page ground, never inside the standings panel
- The link is a plain `<a href="/">` (`root_path`), same tab, no `target`, no confirmation, no request to the server, no route, no model change
- Telemetry: `main_screen_opened` with `screen` `big_screen` or `player`, fired on the tap through `window.jtTrack?.("main_screen_opened", { screen }, { beacon: true })` (a small Stimulus controller in `app/javascript/controllers/`, in the style of `add_bot_controller.js`, so the link itself stays a plain link). The event is already in SPEC §17
- Big screen ended podium: each of the three names takes one line and is cut with an ellipsis where it is wider than its 224px column (the same flaw lives in all three, 1st at 30px bold, 2nd and 3rd at 24px semibold, and in the 900px-and-under sizes); the bot mark and the "pts" line always show in full; the headline above keeps the whole name and still wraps to two lines (SPEC, Fit)
- The fit: nothing already on either screen steps down for the link except where the design system says (the 20px link takes the step-down size). Play again keeps its size, colors, order and primacy but may rise (the owner chose this; SPEC reworded). The player game over keeps no page scroll with 8 players at 375×667, 667×375 and 1024×640. If the built lines run taller than the boards at 375×667, the 12px gap above the Play again block gives first, then the standings list scrolls inside itself, never the link or the page
- Before writing the fit tests for the wrapped headline, measure in the browser which 20-character names wrap the headline at 1280px wide (the design system's Open questions): pick a capitals name that does wrap for the wrapped case and a mixed-case one for the one-line case, and note the measured widths in the spec comment. No spec change comes of it
- Update the existing ended fit and game over fit specs (`spec/system/big_screen_fit/ended*`, `spec/system/game_over_standings/*`, `spec/system/keyboard_focus/*`) where the link changes what they assert
- Must not touch: the restart and ready routes and controllers, `host_game`, the room's players, Play again's vote logic, the settings button and footers, any other screen

## Acceptance criteria

- The big screen's Ended state shows a link "Back to the main screen" under Play again, on a big screen with the `host_game` cookie and on one without it; it points to `/` and opens in the same tab
- Every player screen's Game over shows the same link: directly under Play again before the player voted, directly under the "Ready ✓ · waiting for n more" line after, in portrait, landscape and computer layouts
- Pressing the link sends no request to the game (no `POST`, the room's players, scores and status unchanged afterwards), and the player stays a member: the host browser keeps its `host_game` cookie, the player stays in the standings
- The link is a text link in the link role: underlined, no fill, no border, no icon, never gray; Play again stays the one filled primary action. On the big screen its box is 40px tall at 24px text from 1010px window height up and 24px tall at 20px text under it; on every player layout it is at least 44px tall
- The link has a visible keyboard focus outline on both screens, and its hover look applies only where the device hovers
- Tapping it fires `main_screen_opened` once with `screen: "big_screen"` on the big screen and `screen: "player"` on a player screen, sent as a beacon
- The ended big screen fits (podium, headline, Play again and link inside the play area, nothing under the top padding or over the announcement band) at 1920×1080 and 1280×720 with 8 players and a 20-character winner whose headline wraps, and at 1366×768, 1280×800, 1440×900 and 1280×1024 (the existing sweep sizes)
- On the ended podium a name wider than its 224px column shows on one line with an ellipsis, for 1st, 2nd and 3rd; the headline still carries the whole name; a short name and a bot's mark are unchanged
- The player Game over keeps no page scroll with 8 players at 375×667 portrait, 667×375 landscape and 1024×640 computer, voted and not voted; the link is never clipped
- Play again still works on both screens as before (the big screen's restarts at once, the player's is the ready vote)
- The link has the colors and contrast the component gives in both themes (dark `blue-400` on the big screen, `blue-300` on the player screen; light `blue-700`)

## Verification

`bin/test-all && bundle exec standardrb`

Write first, and see fail: a request spec for the Ended big screen and the player Game over markup (the link, its href, no `target`, present for a big screen without the host cookie, placed after Play again or the voted line); system specs for the fit at the sizes above (extend the ended fit and game over standings shared contexts, not a second copy of the helpers) with the link and a long winner name, for the podium name's ellipsis, for the keyboard focus, and for `main_screen_opened` (in `spec/system/telemetry_spec.rb`'s style, recording what `jtTrack` forwards); a system spec that pressing the link goes to the landing and leaves the room as it was.

## Out of scope

- A "Leave room" action that removes the player, new routes, rate limits or host rules (SPEC, Leaving after the game)
- Showing the link anywhere but the two game over screens (waiting, playing, the settings menu, the join page)
- A confirmation, a new tab, an icon or arrow, a second link
- Redrawing the older ended and game over boards
- Wrapping the podium names to two lines
- Changing what Play again does or the 30-second active-player rule

## Comments

Design gap (settled): SPEC said nothing about leaving a room once the game has ended. Now settled in SPEC (Leaving after the game; §8 Big screen Ended; §8 Player screen state 8; §17 Custom events). No route change: it is a link.

Decided: the link shows on both the big screen's Ended state and every player screen's Game over, to anyone, because whoever finishes a game on a phone or at the TV has the same need and leaving needs no host check. Instead of: the player screen only, or the big screen only.

Decided: it is a link to the landing `/` with no request to the server and nothing changed in the room, so the player stays in the standings and the host keeps the `host_game` cookie, because it is the smallest change and the 30-second rule already lets the others restart without a player who has gone. Instead of: a "Leave room" action that removes the player, which needs a new route, rate limit and rules for the host leaving.

Decided: it opens in the same tab with no confirmation, because the game is over so nothing is lost and the host's "Use this screen as the big screen instead" link does the same. Instead of: a new tab, as "Join from this computer" does.

Decided: the label is "Back to the main screen", the request's own words, and the main screen is the landing; a text link quieter than Play again, its look and place left to the design pass. Instead of: "Leave room", which would suggest the player is removed.

Decided: the new action gets a `main_screen_opened` event with `screen` (`big_screen` or `player`), sent with `{ beacon: true }` since the page navigates away, because CLAUDE.md gives every new user-facing action a `jtTrack` event. Instead of: no event.

Decided: brief 20261203-123 draws five new boards (big screen Ended at 1920×1080 dark and at 1280×720 light with 8 players and a wrapped headline, and the player screen's Game over in portrait dark, landscape light and computer dark) and leaves the existing ended and game over boards (`d-big-ended`, `l-big-ended`, `bot-big-ended-dark`, `GameOver`, `s-gameover-p-dark`, `gameover-*`, `l-gameover-*`, `bot-gameover-p-light`) as they are, because the changes since they were drawn (tickets 72, 73 fit sizes, 108, 109, 110) sit in parts the link does not touch and the new boards are drawn from the code's sizes, which the brief states. Instead of: redrawing those boards, two of which are `exploring`.

Decided: one big screen Ended board stands for every big screen, host or not, because the built Ended state draws Play again on every big screen and the server refuses a non-host's press (SPEC §5, 403), so the link's place does not depend on the host. Instead of: a second board for a big screen without Play again.

Decided: Play again may rise as the link is added: it keeps its size, colors, place in the order and primacy, but not its pixel offset, because on the three player layouts it is the last thing above the footer, so a link under it lifts it by 44px, and on the big screen and the computer the centred column raises it by half of what the link adds. The owner chose this over holding Play again's position on the big screen and computer (the link hanging below the centred group), which fits portrait and landscape and the 1280×720 wrapped-headline case no better and needs another design round. Instead of: reading SPEC's "it never moves Play again" literally. The design entry v15 draws it so.

Design proposes: reword the SPEC line "it never moves Play again" (Leaving after the game, What it is) to "it never changes Play again's size, look or order, or makes it less prominent", because Play again must rise when the link is added (see the Decided line above). Instead of: leaving the literal wording, which no board can satisfy.

Design proposes: on the big screen's Ended podium a name wider than the 224px column (a 20-character winner at 30px bold) is shown on one line with an ellipsis, the headline above carrying the full name, because wrapping it would add 36px to the podium and take the 1280×720 wrapped case's fit with it. SPEC says only that the headline's name is never cut. Instead of: wrapping the podium name to two lines.

Design question: which 20-character names wrap the big screen headline at 1280px wide? The design tool could not measure it. By estimate a name of capitals such as "MAXIMILIANO WOLFGANG" wraps (about 660px plus " wins" about 110px against 744px), and a mixed-case name of the same length (about 490px) does not. The build should check this before the fit tests for the wrapped case are written (design-system Open questions).

Design question: if the build's lines run taller than the board's, the portrait game over screen at 375×667 with 8 players (9px of slack on the board) scrolls its standings list inside itself, which the spec allows (never the page) but loses the 8-rows-visible look. The design tool says the first thing to give up is the 12px gap above the Play again block, not the 44px link (design-system Open questions).

Design question: should SPEC say what a podium name wider than 224px does (cut with an ellipsis, as the board draws it, or wrapped)? If the build wraps it, the 1280×720 wrapped case no longer fits with the 20px link without a further step-down (design-system Open questions).

Decided: SPEC's "it never moves Play again" is reworded (Leaving after the game, What it is) to say the link never changes Play again's size, look or order or makes it less prominent, and may lift it, because the owner chose that on the design entry and no board can satisfy the literal line. Instead of: keeping the literal wording.

Decided: SPEC §8 Big screen, Fit now says each ended podium name takes one line and is cut with an ellipsis past its 224px column, the bot mark and points always showing, the headline carrying the whole name, because wrapping a podium name adds 36px and the 1280×720 wrapped case would no longer fit with the link. The build applies it to all three podium names, since the same overflow lives in each (1st at 30px bold, 2nd and 3rd at 24px). Instead of: wrapping the podium name, or the 1st-place name only.

Decided: no spec change for which 20-character names wrap the headline at 1280px; the build measures it in the browser before writing the wrapped-case fit tests (Scope), because it is a test input and not behaviour. Instead of: settling a width in the spec from an estimate.

Decided: SPEC state 8 now says the link keeps its 44px and, if the lines run taller than the boards at 375×667, the 12px gap above Play again gives first, then the list scrolls inside itself (which the spec already allowed), because the link is the new, required element and the gap is the smallest loss. Instead of: shrinking the link, or letting the page scroll.

Decided: priority normal, feature "Game lifecycle", no Security (the link sends nothing and touches no cookie), no Model line, because it is a new way out of a finished room built from existing parts and none of it is logic other code depends on. Instead of: high, or a new feature name.

Decided: the wrapped-headline test name is "WILLIAM WOODWARD MMM" (measured at 1280x720: 744px of room, the headline 96px tall, two lines; "Maximilian Fairweath" is 608px, 48px, one line; all-capitals names such as "MAXIMILIANO WOLFGANG" measure 712px and stay on one line), because the design system's estimate was off. Instead of: the design's example name.

Decided: on the ended big screen the gaps above the podium (40px) and above Play again (44px) tighten from 48 and 56px when the play area is under 90rem wide (a 1920x1080 window's is 1384px, 1280x1080's narrower), because a wrapped headline at 1920x1080 and at 1280x1080 overflowed the play area by 20px and 12px with the link; sizes and order are unchanged and the height steps still win under 1080px. Instead of: stepping a size down, or a smaller link gap.

Deferred: SPEC §8 Big screen (Fit and Ended) and docs/design-system.md say the ended screen's spacing as built: the gaps above the podium and above Play again are 40px and 44px, not 48px and 56px, whenever the play area is under 90rem wide, which includes every 1920x1080 window (its play area is 1384px), and SPEC's "at 1920x1080 every size is as built" and the design system's 1920 height arithmetic (it assumes 48px and 56px) are corrected to match. Check every other place the two files give these gaps. Filed as 125.

Decided: the SPEC and design-system correction is left out of 123 and filed as a follow-up, because the build's change is already settled by its Decided line and only the records drifted. Instead of: reopening 123.

Deferred: the player Game over at 375x667 with 8 players: measure whether all 8 standings rows stay visible with the link built in; where the list scrolls inside itself, take the slack from the 12px gap above the Play again block first, as SPEC state 8 says (the code has no rule that shrinks the gap, so the list scrolls straight away), and add specs for the visible rows, for the link's colors in both themes and for its hover look applying only on hover devices (big screen `hover:`, player screen `lg:hover:`), which no spec asserts today. Filed as 126.

Decided: the fit check and the missing assertions are left out of 123 and filed as a follow-up, because the link's size, underline, focus and no-page-scroll are built and asserted, and what is missing is a measurement and three assertions. Instead of: reopening 123.
