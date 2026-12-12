# 204: bin/screens: a screenshot matrix of every screen in every mode

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Screen audit
Model:
Effort:
Changelog: Behind the scenes: bin/screens photographs every screen in every state at phone and desktop sizes into one contact sheet.

## Request

Add bin/screens: a screenshot matrix of every screen in every state (landing, join, waiting with and without bots, playing, claim, voting, ended, settings, How to play, stats, form pages), player screen and big screen, at phone portrait (375x667, 390x844), phone landscape (844x390, 667x375) and desktop (1280x720, 1440x900, 1920x1080), gathered into one scrollable HTML contact sheet, so the owner can audit every screen in every mode.

The owner tested on a phone after deploying and found several screens look off: elements out of proportion, some situations broken. The big screen opened on a phone in portrait overlaps its panels and stacks "Scan or open onset.joaotorr.es" one letter per line. The waiting roster on phone landscape puts bots side by side and the player alone on the next row, with a gap before each check. The app should work well on a computer and on a phone, portrait and landscape.

The matrix comes first: the owner reviews it and notes what is off, and those notes plus the shots become a design brief for the fixes, filed as its own request afterwards. The tool is rerun after each fix.

Kind is behavioural: a developer tool whose contact sheet only the owner sees, with no app screen of its own to design.

## Spec references

No spec change: a developer tool no player sees, which changes no screen. The screens it photographs are those of SPEC `Shared: 8. Views & UX` and its parts (`8. Landing`, `8. Join page`, `8. Big screen`, `8. Player screen`, `8. Settings menu`), `Accounts` > `Screens` and `Stats`, and the How to play route of `Shared: 5. Routes`.

## Scope

A new executable `bin/screens`, run from the repo root with no arguments, that photographs every row of the matrix below at every viewport and writes one contact sheet.

- **How it runs.** In the test environment, against the test database, with the same headless Chrome (Capybara + Selenium) and the same set-up helpers the system specs use (rooms, players, bots, claims, No Set calls, logins), so it never touches the development database and needs no server started by hand. It is not part of `bin/test-all`: the full suite neither runs it nor slows down for it.
- **Viewports**, in this column order, each set exactly with device metrics emulation (as the system specs' `emulate_viewport` does, since a window cannot open under 500px): phone portrait 375x667 and 390x844, phone landscape 844x390 and 667x375, desktop 1280x720, 1440x900 and 1920x1080. The four phone sizes emulate a mobile touch device (coarse pointer, so the invite reads Share link as on a real phone); the three desktop sizes do not.
- **Theme.** Dark, by the `theme` cookie, for every shot.
- **Rows**, in this order, each one state. Game rooms are standard mode with no game option, 4 players with ordinary names unless a row says otherwise:
  - Content pages: landing; join page (the creator's, host browser); How to play; stats (a logged-in user with a few finished games); login email step; login code step; login link page; name and colors page; delete account page
  - Player screen: waiting, host, no bots; waiting, host, with 2 bots (2 people + 2 bots, the add-bot, level and remove controls showing); waiting, another player, with 2 bots; playing, idle; claiming (mine, 1 card picked); someone else claiming; No Set countdown (called by another player, not yet agreed); game over
  - Big screen: waiting, no bots; waiting, with 2 bots; playing, idle; claiming (1 card picked); No Set countdown; ended
  - Settings menu open: on the landing; on the player screen, playing; on the big screen, playing
- **Shots.** Each a PNG of the whole page, beyond the viewport when the page is taller, so a page that scrolls where it should not shows as a taller shot. Device scale factor 1.
- **Output.** `tmp/screens/` (already ignored by git), emptied at the start of each run: one PNG per row and viewport, named by row and size, and `index.html`, the contact sheet. The run prints the sheet's path at the end and exits non-zero when any shot fails, naming it.
- **Contact sheet.** One self-contained HTML page (inline CSS, no JS needed, no asset pipeline): a row per state, labelled with the screen and state, and a column per viewport in the order above, headed with its name and size; each cell the shot scaled to a common width with its label, linking to the full-size PNG by a relative path. The page scrolls in both directions, so the whole matrix fits one sheet.
- **Where the code lives.** Outside `app/`, never loaded in production: the matrix definition and the contact sheet writer as plain Ruby the screens run and a fast spec both load. Usage goes in a header comment in `bin/screens`, as `bin/test-all` carries its own.

Must not touch: any view, stylesheet, controller or model; the system specs' shared helpers beyond moving one into `spec/support/` if the screens run and a spec both need it (CLAUDE.md, Testing); `bin/test-all`'s behaviour.

## Acceptance criteria

- `bin/screens` exits 0 and prints the path of `tmp/screens/index.html`
- The sheet holds 26 rows and 7 columns, 182 shots, each label naming its screen, state and viewport size, each image linking to its PNG, in the row and column order of the Scope
- Each phone shot's PNG is the viewport's width (375, 390, 844 or 667 px) and each desktop shot's 1280, 1440 or 1920 px; its height is at least the viewport's
- Every shot is in the dark theme
- The waiting rows with bots show 2 bots and 2 people; the host's player screen shows the add-bot, level and remove controls, the other player's does not
- The claiming rows show a claim in progress with 1 card picked; the No Set rows show the purple countdown with a ring
- The settings rows show the settings menu open
- The stats row shows a logged-in user's stats with finished games, and the form page rows each show their own page, not a redirect to another
- A second run empties `tmp/screens/` first: no file from the first run that the second did not write remains
- `bin/test-all` does not run the screens run, and its time does not grow by it
- No file under `app/` or `config/` changes

## Verification

`bin/test-all && bundle exec standardrb`, then `bin/screens`, then open the printed `tmp/screens/index.html` and check the 182 shots against the criteria.

Write first: a fast spec of the matrix definition (26 rows and 7 viewports in the Scope's order, unique file names, phone sizes marked as touch devices and desktop sizes not) and of the contact sheet writer (given a list of shots, one row per state and one column per viewport in order, each cell an image with its label and a relative link to its PNG).

## Out of scope

- Fixing any screen the sheet shows off: that is the Deferred request below
- The light theme and the color-blind card colors: the layouts and sizes are the same in both themes (SPEC `Themes`), so one theme audits them
- Game options (first to 5, Hide scores, Deck levels), rooms of 8 players and 20-character names, and the static error pages: the fit specs already hold those; a later run can add rows
- A filter to photograph a subset of rows or viewports, image diffing against a previous run, or any CI job

## Comments

Decided: the screens run reuses the system specs' headless Chrome, test database and set-up helpers, outside `bin/test-all`, because the states (a claim, a No Set call, bots, a logged-in user) are already built there and the dev database stays untouched. Instead of: driving `bin/dev` against the development database.

Decided: one theme, dark, for every shot, because SPEC Themes keeps the layouts and sizes the same in both themes and dark is what a device with no preference gets. Instead of: doubling the matrix to 364 shots with light.

Decided: 26 rows (9 content pages, 8 player screen states, 6 big screen states, the settings menu open on 3 screens), reading the request's "claim" as both the player's own claim and someone else's on the player screen, "voting" as the No Set countdown, and the waiting screen with bots from both the host's player screen and another player's, since the owner's landscape roster report could be either. Instead of: one waiting row per screen.

Decided: rooms of 4 players with ordinary names, the with-bots rooms 2 people and 2 bots, because that is the room the owner reported from and the 8-player, long-name cases already have fit specs. Instead of: the worst-case room in every row.

Decided: whole-page PNGs at device scale factor 1, phone sizes emulated as touch devices, because a page that scrolls where it should not then shows as a taller shot, the files stay small, and a phone shot shows what a phone does (Share link, no hover). Instead of: viewport-only shots at 2x.

Decided: output in `tmp/screens/`, emptied each run, with a self-contained `index.html`, because `tmp/` is ignored by git and the sheet must open straight from disk. Instead of: a committed folder or a served page.

Decided: Priority high, because the owner found broken screens on a phone and the request puts this matrix before their fix. Instead of: normal.

Decided: the fixes the owner found and will note on the sheet go to a request of their own, filed as the Deferred line below, because the request puts the matrix first and the fixes after the owner's review. Instead of: folding any fix into this tool's ticket.

Deferred: Fix the screens the bin/screens contact sheet shows off on phones and computers, portrait and landscape, from the owner's notes on the sheet once reviewed, starting with the two seen on a phone after the 2026-12-11 deploy: the big screen opened on a phone in portrait overlaps its panels and stacks "Scan or open onset.joaotorr.es" one letter per line, and the waiting roster on phone landscape puts bots side by side and the player alone on the next row, with a gap before each check. Filed as 205.

Decided: the code lives in `script/screens/` (matrix.rb, contact_sheet.rb, and screens_run.rb, an RSpec system file `bin/screens` runs by path), because a file outside `spec/` and not named `_spec.rb` is never picked up by `bin/test-all`, and `script/` is not autoloaded. Instead of: `lib/`, which `autoload_lib` loads in production.

Decided: phone viewports also get a stubbed `navigator.share` (only under a coarse pointer), because headless Chrome has no Web Share and the invite reads Share link only with both. Instead of: touch emulation alone, as the web share system spec also stubs it.

Decided: the run refreshes each row's people (`last_seen_at`) and claim or No Set start time before every shot, because the 7 shots of a row outlast the 30 s activity window and the 15 s countdowns. Instead of: building the state once and letting later shots show it expired.

Decided: the big screen waiting rows wait for the room code in the DOM, not visible, because at phone sizes the broken layout can squeeze it out of sight, and that is what the sheet must show. Instead of: failing those shots.
