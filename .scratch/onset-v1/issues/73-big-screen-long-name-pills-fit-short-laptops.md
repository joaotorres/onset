# 73: Big screen waiting pills with long names fit laptops 800px tall and shorter

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Page layout
Model:
Effort:
Changelog: On the big screen, a full room of long names now fits on laptop screens 720px tall and up, with smaller player pills on short screens and a name too long for its pill ending in "…".

## Request

Deferred from 72. On the big screen at 1280×800 and shorter, keep the waiting play area inside the window with 8 players whose names run to 20 characters, whose pills wrap to four rows at 1280 wide, without the QR going under 160px.

## Spec references

- SPEC.md, 8. Big screen (`/games/:code`): the Fit bullet (up to 8 players with names of up to 20 characters, every window from 1280×720 up and every height between, the pill width cap, the small pill and the 44px pill for 7 or 8 players, truncation, the 160px QR floor), and the Waiting bullet (pills, ✓, bot mark, remove control)
- SPEC.md, 4. Data Model, `Player`: names of up to 20 characters
- docs/design-system.md v10: Screens > Big screen (tickets 21, 40, 47, 48, 73), Waiting pills, the long-name layout (the cap, the small pill's sizes, the per-window table, where a name truncates); Shared: Rules added in v10 (only the name gives); Components > Bot mark (18px on the small pill); Components > Remove control (its 28×28 small-pill size, for ticket 48); boards `bot-big-long800-light` and `bot-big-long720-dark` through the canvas link in docs/design-handoff.md

## Scope

The big screen's waiting play area only: the player pills list in the waiting board partial, the height variants in the Tailwind stylesheet when a step needs one, and the hero's and `#start_button`'s height steps where they must move so the pills fit between the named windows.

- **Width cap** on every pill at every height: half the row under 1080px tall (`calc((100% - <the list's gap>) / 2)`), a third from 1080px (`calc((100% - 2 × <gap>) / 3)`). The name is the only part that gives: one line, `min-width: 0`, ellipsis; the dot, the bot mark and the ✓ `flex: none`, always in full. Leave the bot pill's structure ready for ticket 48's remove control last after the ✓ (`flex: none` too), without adding the control
- **Small pill** with 7 or 8 players under 820px tall, whatever the names: DESIGN's sizes (34px tall, 20px semibold on a 28px line, padding 3px 16px, radius 12, 10px between parts, 14px dot, 18px bot mark, 18px ✓, 6px between pills across and down). Keyed on the number of pills (a CSS `:has()` on the list, or a class from the view) and the window's height, never on measuring names
- **44px pill** with 7 or 8 players from 820px to 919px tall: 24px text, 6px top and bottom padding, 12px gaps, as DESIGN's 1440×900 row
- Rooms of up to 6 keep the built pill sizes, under the cap
- **Every height**: with 5 to 8 players of 20-character names, the waiting play area fits at every height from 720px to 1080px, not only at the named windows. Where today's steps leave the pills too little room (DESIGN's open questions answered by triage 73 name 740 to 761px, 820 to 887px, 920 to 999px, and 1366×768 with 5 or 6 long names), move the hero's or the pills' steps, or tighten the list's row gap (8px under 820px tall is the design tool's suggestion), the builder choosing. The sizes at the named windows stay as SPEC and DESIGN give them. For orientation, one set of moves that fits by DESIGN's arithmetic with 7 or 8 players: the under-740 hero up to 761px, the under-820 hero up to 887px, the under-920 hero and the 44px pill up to 999px
- The ended screen shares the promise: if the height sweep finds it running outside `#board` between the named windows, move its steps the same way
- Keep every hook and its `data-version` (`#board`, `#start_button`, `[data-qr-tile]`, `[data-join-here]`, `[data-hero-text]`, SPEC §7 Hooks), the 9rem band, the QR floor of 160px and the one-line join link under its tile
- Must not touch: the rail (`#scoreboard`, `#room_tile`, the add-bot tile; tickets 67, 71), the card grid, `#announcement` and its headlines, the player screen, the settings button

## Acceptance criteria

- With 8 players whose names are 17 to 20 characters (3 of them bots), at 1280×800, 1366×768 and 1280×720, every pill, the QR tile, the join link, the hero text and `#start_button` are inside `#board`, `#board` ends above `#announcement`, the QR is at least 160px and the join link is one line under its tile
- In the same room at those three windows a pill is at most 34px tall and its name's font size is 20px; at 1440×900 a pill is at most 44px tall with 24px text
- With 8 players of short names (up to 10 characters) at 1280×800 the pills also take 20px text; with 6 players of short names at 1280×800 they keep 24px text
- At 1920×1080 with 8 players of names up to 10 characters every existing big screen size spec passes unchanged (the pill, the QR, the code, Start game)
- At 1920×1080 with 8 players of 20-character names the pills take at most three rows and stay inside `#board`
- No pill is wider than half the list's row under 1080px tall, nor a third of it from 1080px
- A name too wide for its capped pill (twenty "W"s, at 1280×800 with 8 players) ends in an ellipsis inside the pill (`scrollWidth` greater than `clientWidth` on the name, `text-overflow: ellipsis`), while the pill's dot, ✓ and, on a bot's pill, its bot mark are fully inside the pill
- "Bartholomew Nakamura" at 1280×800 with 8 players shows whole (no overflow on its name)
- Sweep: with 5, 6, 7 and 8 players of 20-character names, at 1280px wide, every height from 720px to 1080px in steps of at most 10px, plus 1px either side of every height step the waiting board uses, the waiting play area fits as in the first criterion. The same sweep with 8 players on the ended screen keeps "Game over", the headline, the podium and Play again inside `#board`
- The same fit holds in the light theme at 1280×800 and 1280×720 (sizes only)
- Every existing spec under `spec/system/big_screen_fit/` and the big screen layout and theme specs pass, editing none of their expectations

## Verification

`bin/test-all && bundle exec standardrb`

Tests first, extending the "waiting fit" shared context (spec/support/system/play_area_fit.rb) with a long-name room and a player count, red before the change:

- long names at 1280×800, 1366×768, 1280×720: inside `#board` (red today: the hero runs off the window)
- the small pill's size and font with 7 or 8 players under 820px, short names included; 24px kept with 6
- the cap and the ellipsis (twenty "W"s), the dot, ✓ and bot mark in full
- the height sweep, resizing one loaded page per player count, split into files so each stays under 8 s (CLAUDE.md, Testing)

## Out of scope

- The remove control itself (ticket 48), and its focus handling
- The No Set and claiming headlines' long names, the rail's rows (already truncated)
- Windows narrower than 1280px or shorter than 720px
- Measuring text with JavaScript, or any rule keyed on a name's length
- Renaming the height variants (ticket 83), new tokens, the player screen

## Comments

Decided: Kind visual, because fitting the pills needs a pill layout the design system does not draw (columns, truncation or smaller text), and the choice between them is one a user would notice. Instead of: behavioural, as 72 was.

Decided: SPEC §8 Big screen, Fit covers 8 names of up to 20 characters (the §4 limit) instead of 10, with a History line, because the request is a change a user would notice and the bullet said long names were not fitted yet. Instead of: no spec change.

Decided: the fit for long names holds on every window from 1280×720 up, as the Fit bullet already promises (tested at 1280×720, 1366×768, 1280×800, 1440×900 and 1280×1024), not only at 1280×800 and shorter, because the same four rows of pills take height at every window the bullet names and a fix covers the whole flaw. Instead of: only the heights the request names.

Decided: a pill shows the whole name where the design's long-name layout fits it, and a name that still does not fit truncates with an ellipsis, the dot, ✓, bot mark and remove control always in full, because the rail's rows and the player screen's lists already truncate names, and only the winner's announced name is never cut (SPEC §8 Big screen, Fit); the design pass chooses the layout (columns, smaller text or both). Instead of: never truncating, which with the 160px QR floor leaves no fit at 1280×720.

Decided: the No Set and claiming headlines' long names (DESIGN Open questions) and the rail's rows stay out, because the rail already truncates and the headlines are the band, not the play area, and wait for a request of their own as DESIGN says. Instead of: folding them in.

Waiting for the design pass: docs/design-system.md has no changelog entry for this ticket (its entries since the filing, v8's ticket 65 records correction and v9's ticket 76 locked-entry fix on the player screen, design nothing for the big screen's pills; rechecked 2026-11-24, no spec change since the last deploy and no open ticket's request conflicts). Spec settled in SPEC.md §8 Big screen, Fit. Missing: the waiting pills' long-name layout on the big screen, 8 players with 20-character names (bots among them with the bot mark, and room for ticket 48's remove control on a bot's pill), at 1280×800 and 1280×720 in both themes, the QR at least 160px and nothing under the announcement band: how the pills lay out (columns, smaller text or both), their text size at each height, and where a name truncates. Best drawn in one round with 48, which also changes the waiting pills: `/design-brief 48 73`.

Decided: briefed with 48 in brief 20261124-48-73: boards at 1280×800 (light) and 1280×720 (dark) with 8 players, 5 people with names of 17 to 20 characters and 3 bots with their remove controls, one theme per board because a light screen changes colors only (DESIGN Shared: Rules added in v6), and the return gives what 1366×768, 1440×900 and 1280×1024 take. Instead of: a board per size and theme.

Decided: left every existing board alone, as for 48: the 1920×1080 waiting boards are as built (ticket 72 kept 1920), and `bot-big-waiting8-light` belongs to the unbuilt bots (tickets 68 to 70). Instead of: redrawing the waiting boards from the code.

Decided: design entry v10 (docs/design-system.md) writes the long-name layout's sizes and the width cap into Screens > Big screen, Waiting pills, and leaves where the small pill and the 1440×900 step apply to SPEC §8 Big screen, Fit, because that is behaviour triage settles (the Design proposes below). It changes no existing rule but a note that `bot-big-waiting8-light` draws the hero from before ticket 72. The canvas holds exactly the boards and title note the return lists, so no difference to record. Instead of: writing the count-based trigger into the design system before the spec decides it.

Design proposes: the small pill (34px tall, 20px text, 6px gaps) applies by the number of players and the window's height, not by how long the names are: with 7 or 8 players on a window under 820px tall (1280×800, 1366×768, 1280×720), every pill takes it. So a room of 7 or 8 short names on such a laptop also gets 20px pills, where SPEC §8 Big screen, Fit says 24px pills at 1280×800 "where they fit". Chosen because it holds by construction with CSS alone (a rule by name length cannot be guaranteed without measuring text, and with remove controls even 10-character names can reach four rows at 24px: three "Medium bot" pills and five people). The Fit sentence would need "with 7 or 8 players the pills take the small size". Rooms of up to 6 players keep the built pill.

Design proposes: with 7 or 8 players on a window 820px to 919px tall (1440×900), the pills step down to the built under-740 pill: 44px tall, 12px gaps, text stays 24px. Every other size at every height is as built.

Design proposes: from 1080px tall, every pill is capped at a third of the row (450px at 1920×1080), so 8 pills of 20-character names take at most three rows instead of four (320px in 256px of room). It changes nothing for names of up to 10 characters, which SPEC keeps as built at 1920×1080. Not drawn on a board.

Design question: 1366×768 with 5 or 6 names all over about 13 characters. Three rows of the built pill are 168px, 8px more than the 160px of room, 4px past the play area's box at top and bottom, nothing reaching the band. Left as built; dropping the list's row gap to 8px under 820px tall would close it and move 1280×800 rooms by 4px when their pills wrap.

Design question: between the named windows (740px to 761px tall, and 820px to 887px tall) the hero and Start game leave less room than the pill block needs (under 154px and under 212px). The rule fits every window the spec names; a fit at every height would need the hero's steps changed, which this brief left alone.

Design question: a window 1080px tall or more but narrow (under about 1770px wide) is not one the spec names, and a third of its row is too little for a bot's pill at 30px. Should the cap there be half the row instead?

Decided: gate 2 passes on design entry v10 (committed after the filing, its ticket 73 changelog entry covers the long-name pills); no spec change since the last deploy (deploy-20261125-1633) and no open ticket's request conflicts: 48 adds the remove control on these pills, which Fit already keeps in full, 71 and 83 touch the rail and the variant names only. Instead of: waiting for another design pass.

Decided: the small pill and the 44px pill apply by the number of players (7 or 8) and the window's height, whatever the names, written into SPEC §8 Big screen, Fit, so 8 short names at 1280×800 get 20px pills, because SPEC already lets the code choose sizes "where they fit", a rule by name length cannot be guaranteed without measuring text, and with ticket 48's remove controls even 10-character names reach four rows at 24px. Instead of: measuring names in a Stimulus controller to keep 24px pills where they fit.

Decided: the width cap is a third of the row from 1080px tall on every width, so on a window 1080px tall or more but narrower than about 1770px a bot's name truncates, because half the row there would let 8 pills take four 68px rows, 320px against 256px of room at 1080px tall, and SPEC puts the fit before a whole name. Instead of: half the row on narrow tall windows.

Decided: the fit holds at every height from 720px and for any room of up to 8 players, between the named windows too (740 to 761px, 820 to 887px and 920 to 999px, the last found by triage from DESIGN's own table, and 1366×768 with 5 or 6 long names), written into SPEC Fit, the code moving the hero's and the pills' steps there and keeping the named windows' sizes, because Fit already promised "every window from 1280×720 up" and a fix covers the whole flaw. Instead of: fitting only the named windows, as the design return left it.

Decided: the ended screen is held to the same every-height sweep, because Fit's promise covers waiting and ended alike and 72's ended steps were measured at the named windows only. Instead of: sweeping the waiting state alone.

Decided: DESIGN Open questions mark the three ticket 73 questions answered by triage 73, as earlier triages did, with no other DESIGN change. Instead of: leaving them open.

Decided: no blocker, because the rail tickets (71, 83) touch other markup and 83 renames whatever height variants this adds; ticket 48 builds its remove control into the small pill DESIGN sizes. Instead of: Blocked by 48.

Decided: Priority normal, Feature Page layout (72's, the parent), Model empty and no Security line, because it is CSS layout on one screen with no shared logic and no auth, and 8 long names on a short laptop is real but not common. Instead of: high, as 72 was.

Decided: the hero's height steps move to tight under 1010px, compact under 900px and cramped under 768px (snug stays under 1080px), with a new `low` step under 820px for the 7-or-8 small pill, and the 44px pill for 7 or 8 players runs from 820px to 1009px (the tight step), because each step then starts where the one above leaves the pills too little room, with slack at every boundary, and every named window keeps its step (1280×1024 snug, 1440×900 tight, 1280×800 and 1366×768 compact, 1280×720 cramped). Instead of: the orientation's 761/887/999px edges, which leave zero slack at 820px and 1000px.

Decided: rooms of up to 6 take a 6px row gap under 800px tall, so 3 rows of long names fit at 1366×768 (156px in 160px), keeping 1280×800's 12px gaps. Instead of: 8px rows under 820px, which moves 1280×800.

Decided: the ended podium sits 40px under the headline instead of 48px on a play area under 64rem wide at 1080px tall and up (a container query on `#board`), because at 1280×1080 the winner's long name wraps to two 96px lines and ran 2px out; 1920×1080 is unchanged. Instead of: smaller margins at 1920×1080 too.

Decided: the bots spec's 22px bot mark at 1280×800 with 8 players now expects the small pill's 18px (DESIGN v10, Components > Bot mark), because the spec moved under it; no big_screen_fit, layout or theme expectation changed. Instead of: keeping 22px for that room.

Decided (quick review 20261130-055323): the stale range in SPEC Fit is a follow-up, because the build follows its own Decided line and only the spec's figure lags. Instead of: a pending decision.

Deferred: Behind the scenes: SPEC §8 Big screen, Fit says the 44px pill with 24px text runs "from 820px to 919px" for 7 or 8 players; the build runs it from 820px to 1009px (`app/views/games/_board.html.erb:27`, the `h-under-1010` step), as this ticket's Decided line on the moved steps chose. Correct SPEC Fit to "from 820px to 1009px", and check the rest of the Fit bullet and DESIGN v10's Waiting pills against the steps as built (820, 1010, 900 and 768px, and the up-to-6 rooms' 6px row gap under 800px). Filed as 97.
