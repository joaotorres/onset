# 264: TV screen: the ended state, and old TVs sent there

Status: ready-for-agent
Kind: visual
Blocked by: 263
Priority: high
Feature: TV screen
Model:
Effort:
Changelog:

## Request

Split from 257, part 5 of 5. The TV screen shows the winner and the podium when a game ends. With every state in place, old TV browsers are sent to it instead of the "Your browser is not supported" page, and that page tells everyone else on a TV where to go. It ends with a check in a real old Chromium.

## Spec references

- SPEC.md, TV screen (`/tv`) > Getting there (The redirect); What it shows (Ended; Starting without a control)
- SPEC.md, §5 `406`; §8 Big screen (ended); §10 Themes (The static error pages, the 406 message)
- DESIGN (`docs/design-system.md`, v30, ticket 257): Shared: Rules added in v30 (the ended headline's two sizes); Components > TV vote line; Screens > TV screen (Ended); Screens > Static error pages. Board `tv-ended-1080-dark`

## Scope

**Ended**, in the left column: "Game over", the headline ("NAME wins" or the tie's words) at the size the server picks from the name's length, the podium 2-1-3 with the big screen's ranks, ties, bot marks and points, and the vote line: "Tap Play again on your screen", followed once someone has voted by "waiting for n more", left out at 0. The rail shows the room tile and the final scoreboard (ticket 260). Winner, ranks and counts come from the methods `games/_board` uses.

**The redirect.** In `ApplicationController`, the browser gate's `block:` names one method. For a GET page request (HTML, as `Authentication#page_load?` tells it) whose user agent contains `SMART-TV`, `SmartTV`, `Tizen` or `Web0S`, it redirects: `/games/:code` to `/tv/:code`, any other page to `/tv`. For everything else it renders the 406 file as Rails does today, status and no layout included. A supported browser never reaches it. The redirect is temporary (`302`), so a TV that updates is not kept there.

**The 406 page.** `public/406-unsupported-browser.html` says: "Your browser is not supported. On a phone or computer, update your browser. On a TV, open onset.joaotorr.es/tv." The first sentence stays its bold line. In `spec/support/system/static_error_pages.rb` the pinned message and the comment above `PAGES`, and in `spec/system/static_error_pages/markup_spec.rb` the example on the scaffold's title and message, change to stay true.

**The old Chromium check**, by hand once the suite is green, not part of it: `chrome-aws-lambda@1.7.0` holds a Linux x64 Chromium 70 (brotli compressed, in `bin/`). Run it with `puppeteer-core@1.11.0` in Docker with `--platform linux/amd64`, in a scratch folder outside the repo, against a local server with made-up rooms. Neither is added as a dependency. Photograph `/tv` (at rest and after "Room not found"), waiting, playing with 12 and 18 cards and each band panel, and ended, at 1920×1080, 1920×980, 1536×780 and 1280×720, and fix what breaks in the TV files. Record in this ticket's Comments what was seen at each size, and that polling, a countdown, a fade and the redirect work there. If the container cannot be run, say so there plainly instead of claiming the check.

Must not touch: the other static error pages, the versions `allow_browser` accepts, the big screen's ended state.

## Acceptance criteria

- With a Samsung TV user agent (Tizen 5.5, Chrome 69) and an old LG one (`Web0S`): `GET /games/CODE` redirects to `/tv/CODE`; `/`, `/games/CODE/players/join` and any other page to `/tv`; a `POST` and a JSON request get the 406 and change nothing
- An old desktop Chrome gets the 406 page everywhere but the `/tv` routes and `/clock`; a current Chrome, and a TV user agent with a supported version, are never redirected
- An unknown room from an old TV ends at `/tv` with "Room not found", with no redirect loop
- The 406 page reads the new message, in both themes, fitting where the static error pages' specs check it
- When a game ends the TV shows the winner, the podium and the scores with no reload, Hide scores rooms included; a tie shows the big screen's words; a bot on the podium has its mark
- The vote line reads "Tap Play again on your screen" with no vote, adds "waiting for n more" after one, and everyone voting starts the next game on the TV
- Two state requests of an ended room return identical bodies
- At 1920×1080, 1920×980, 1536×780 and 1280×720, measured in a real page with 8 players and a 20-character winner: no page scroll, nothing overlapping, the whole winner's name showing, all inside the 5% margin
- The Chromium 70 check is recorded in Comments, state by state
- The banned-features spec passes

## Verification

`bin/test-all && bundle exec standardrb`

Then the old Chromium check above.

Tests first: request specs with the four user agents over the redirects and the 406 (`spec/requests/known_browsers_spec.rb` is near); the static error page's pinned message; view or request specs for the headline's size, the podium and the vote line; system specs for a game ending, the replay vote and the fit.

## Out of scope

- A link to `/tv` from the landing or the player screen
- Making the big screen itself work in old browsers
- Changing which browsers `allow_browser versions: :modern` accepts

## Comments
