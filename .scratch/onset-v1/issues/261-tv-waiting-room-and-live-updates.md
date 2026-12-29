# 261: TV screen: the waiting room and live updates

Status: deployed
Kind: visual
Blocked by: 260
Priority: high
Feature: TV screen
Model:
Effort:
Changelog: The TV screen shows the QR code, the room code and who is ready while a room waits, and updates by itself.

## Request

Split from 257, part 2 of 5. The TV screen shows the waiting room (QR, code, option lines, who is ready) and follows the room by itself: an ES5 script asks for the room's state every second and swaps the screen only when it changed.

## Spec references

- SPEC.md, TV screen (`/tv`) > What it shows (Waiting; Starting without a control); How it updates; Getting there (A room that is not there; Card colors, the polled state never renews the cookie); How it is built and drawn
- SPEC.md, §5: the `/tv/:code/state` row, Rate limits (The TV screen's polling)
- SPEC.md, §6 Server-side timers (the `/clock` correction); §8 Big screen (waiting)
- DESIGN (`docs/design-system.md`, v30, ticket 257): Shared: Rules added in v30; Components > TV status row, TV vote line; Screens > TV screen (rows Room, every state; Waiting). Board `tv-wait-720-dark`, and the "Reconnecting…" and no-JavaScript callouts of `tv-play-720-dark`

## Scope

**The state route.**

- `get "tv/:code/state" => "tvs#state"` (`:tv_state`), skipping the browser gate: the room partial of ticket 260 with no layout, `Cache-Control: no-store`. An unknown code answers `404` with no body
- 300 requests a minute per IP through `rate_limit` with a `name:` of its own, answering `429` with no body
- It writes nothing: no session renewal (`skip_before_action :resume_session`, which would touch the session row and cookies every second), no display cookie, no session created
- **The same body while nothing changes.** No random id, no time gone by and no per-request value in it: a countdown or a fade is carried as its starting moment and its length. The body may change once by itself when a showing the server times ends (for example the forfeit notice), since what shows has changed

**The script.** One ES5 file served by Propshaft, for example `app/assets/javascripts/tv.js`, loaded by the TV layout on `/tv/:code` only; tickets 262 to 264 add to it.

- `XMLHttpRequest` to the state 1 s after the last one finished, a 5 s timeout, carrying on after any error. A swap replaces the room only when the body differs from the last one received; the first comparison is with what the page loaded, so an unchanged room is not swapped
- `404` loads `/tv/:code`, which goes to `/tv` with "Room not found"
- After 3 failures in a row (no connection, timeout, any answer but `200` and `404`), "Reconnecting…" shows in the status row, outside what a swap replaces, until a `200`
- The clock offset from `/clock`, as `app/javascript/server_clock.js` works it out (3 samples, the shortest round trip's), kept where 262 to 264 can use it. A failed sample leaves the offset at 0 and is not a poll failure

**Scripts off.** "This screen needs JavaScript to update." in the status row, through `noscript`.

**Waiting**, in the left column: the QR with `join_qr_svg`, "Scan to join, or open HOST and enter" with the room code, the rules and option lines `games/_board` shows, the player pills with ✓ and bot mark, and the vote line: "n of m ready" with "Tap I'm ready on your screen to start", or alone "Need at least 2 players" or "Need a person to play". Counts and reasons come from the same model methods as the big screen, never a second rule. A room with no players shows the hero as the board's callout draws it.

Must not touch: the big screen's views and broadcasts, `server_clock.js`, `/clock`'s answer.

## Acceptance criteria

- `GET /tv/:code/state` answers `200` with the fragment alone to a Samsung TV user agent (Tizen 5.5, Chrome 69), an old desktop Chrome and a current Chrome, `404` with an empty body for an unknown code, and `429` with an empty body to the 301st request of a minute from one IP. That count does not use up any other limit, nor the reverse
- Two state requests with no change between them return identical bodies, some seconds apart (time travelled), waiting, playing and ended, with Hide scores, Deck levels and Win by 2 on. After a player joins or taps ready the body differs
- A state request sends no `Set-Cookie` and leaves the session row's timestamps alone, for a logged in browser, one with display cookies and one with neither
- In a real page: a player joining, tapping ready and the room starting each show on the TV with no reload, within 3 s; an unchanged room keeps the same DOM nodes over 3 polls
- With the state route failing (`500`, `429` or no answer), the room stays, "Reconnecting…" is absent after 2 failures, shows after 3 and goes at the next `200`, and nothing else on the screen moves
- A deleted room's screen ends at `/tv` with "Room not found"
- With scripts off, `/tv/:code` shows the room and "This screen needs JavaScript to update."
- With 1 player, only bots, and 8 players of whom 6 are ready, the vote line reads "Need at least 2 players", "Need a person to play", and "6 of 8 ready" with "Tap I'm ready on your screen to start"
- Everyone tapping ready starts the room with no control on the TV
- At 1920×1080, 1920×980, 1536×780 and 1280×720, measured in a real page with 8 players of 20-character names, 3 of them bots, and all three option lines: no page scroll, all inside the 5% margin, nothing overlapping, the bot mark and ✓ whole, the QR at least 160px
- The banned-features spec covers the script and passes

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: request specs for the state's answers to the three user agents, the identical body, the cookies and session, and the rate limit (`spec/requests/in_game_rate_limits_spec.rb` has the pattern); system specs for the live updates, the lost connection, the deleted room and scripts off; the fit at the four sizes. Drive waits by what shows, not by sleeping, and split any spec file `bin/test-all` names as over 8 s.

## Out of scope

- The board (262), the band (263), the ended state, the redirects and the 406 message (264)
- A way to start from the TV, and naming the person who left without tapping ready (257's Decided for you line)

## Comments

Decided: the Deck levels line draws its scale in the TV's own markup, because `games/_deck_marker` sizes itself with Tailwind, which the TV does not load. Instead of: changing the big screen's partial.

Decided: `bin/next-ticket --check` flags gem advisories only (bootsnap, kamal, rdoc, rubyzip), so they are left to fix-check. Instead of: updating gems here.

Deferred (batch tv-specs): In spec/system/tv_screen/server_clock_spec.rb, make the clock examples able to fail: answer `/clock` three times with different delays and offsets (a stubbed `ClocksController#show`) and expect `window.tvNow() - Date.now()` to be the offset of the fastest answer, and expect exactly three `/clock` requests; in the failing-`/clock` example wait for the `/clock` request to have ended before reading the offset, and drop or replace the "Reconnecting…" check, which one failed sample can never trip.

Deferred (park): Give the waiting room's option lines and its start line one source the three screens read: a helper (in `app/helpers/games_helper.rb`) returning, in display order, the options a room has on with each one's sentence ("Scores are hidden until the game ends", "The deck shows as beginning, middle or end", "First to 5, and a win needs a 2-point lead"), looped over by `app/views/games/_board.html.erb`, `app/views/players/_controller_status.html.erb` and `app/views/tvs/_waiting.html.erb`, each drawing its own mark and classes per option and taking its line count from the list's size in place of `option_lines`, `option_count` and the `shown` counter; and one method on `Game` (`app/models/game.rb`, beside `startable?`) or helper for why the room cannot start ("Need a person to play" or "Need at least 2 players") used by `app/views/games/_start_button.html.erb` and `tvs/_waiting.html.erb`. What each screen shows stays as it is. Parked in docs/tidy-backlog.md.
