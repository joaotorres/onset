# 269: A game screen that missed a live update catches up by itself

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Live sync
Model:
Effort:
Changelog: A phone or computer that loses its connection for a moment, or is still connecting when the game starts, now catches up by itself, so you no longer get stuck on the waiting screen once the game is on.

## Request

A game screen that missed a live update catches up by itself, so the creator's computer never stays on the waiting room without SET! while the game plays.

Reported by the owner: "when starting a game on the computer the player that created the game couldn't control the game (no controls were appearing)".

Found by investigation, reproduced in a browser at 1440x900:

- The player screen changes only through live updates (every action answers 204), and nothing brings back an update sent while its connection was down or not yet up. The server has the game playing; the screen stays on "You're in" with no SET!, No Set or board, until a reload or the next update.
- Case 1: a room with a bot, I'm ready tapped before the page's stream subscriptions are confirmed. The game starts, I'm ready stays on the screen, and it stays so after the streams connect. A reload shows SET!.
- Case 2: the creator is ready, the connection drops, the other player taps I'm ready, the connection comes back. The creator's screen still reads "Ready, waiting for 1 more".
- The big screen (`/games/:code`) uses the same live updates, so the same flaw is expected there, not tried. The TV screen (`/tv/:code`) polls and is not affected.
- Not proven that this is the exact path the owner met: the ordinary flow with the streams connected (guest or logged-in creator, with a bot or a second person, started by the ready vote or by the big screen's Start game) shows the controls, the guest with a bot at five window sizes from 900x700 to 1440x900.

Wanted: whenever a game screen's stream connects or reconnects, it shows the room's current state with no tap and no reload, in every state of the room (waiting, playing, a claim, a found Set, game over).

## Spec references

- Shared: 7. Realtime: Action Cable + Turbo Streams: A screen that missed a broadcast catches up (new), Actions answer 204, Screens ignore broadcasts older than what they show, Hooks that must survive any markup change
- Shared: 5. Routes: the rows of `GET /games/:code` and `GET /games/:code/controller`

## Scope

- The two pages with a `turbo_stream_from`: the player screen (`controllers/show`, streams `game:CODE` and `player:ID`) and the big screen (`games/show`, stream `game:CODE`). No other page subscribes to anything
- Server: both `show` actions also answer Turbo Streams, `replace` streams of the same partials the broadcasts render (`#controller_status` for the player; `#board`, which holds `#start_button`, `#scoreboard`, `#announcement` and `#room_tile` for the big screen), with the page's own lookups and checks, `no-store` and `Vary: Accept`. The HTML answers do not change
- Browser: one piece of shared code for both screens, told of a connection by the `connected` attribute turbo-rails sets on each `turbo-cable-stream-source` once the server confirms the subscription and removes when the connection drops. The page Back restores comes from Turbo's cache and may carry the attribute already. The confirmation comes after the server subscribed, so a state read after it misses nothing
- The answer goes through Turbo's stream rendering, so `stream_versions.js`, the announcer, the focus and the Stimulus controllers see it as a broadcast
- Telling "nothing changed" at equal versions: the card partial's pattern ids are random, so the markup cannot be compared. One way: the hook root also carries which of its timed parts show (locked, No Set blocked, forfeit notice), beside `data-version`. The version rule for broadcasts stays: an equal broadcast still renders
- Must not touch: the TV screen and `tv.js`, what broadcasts are sent and when, the `204` answers, any layout or wording

## Acceptance criteria

Player screen:

- [x] Room with a bot, I'm ready tapped before the streams are confirmed: once they are, the screen shows SET!, No Set and the board, with no tap and no reload
- [x] The creator is ready, the connection drops, the other player taps I'm ready, the connection comes back: the creator's screen shows SET!, No Set and the board
- [x] After a drop during which it happened, the screen shows: a join or a vote while waiting; another player's claim with its picks; the Set found panel; this player's own claim judged after Submit (no longer frozen on "Judging…"); the end of this player's lockout, SET! back; game over; Play again's new board
- [x] Mid-claim, the claimer's picks on the page stay picked through a catch-up
- [x] The Game options sheet, open when the connection drops, stays open if the room still waits, with the options the room has, and goes if play started

Big screen:

- [x] After a drop, or before its stream is confirmed, a join, the game's start, a claim, a found Set and game over each show with no reload

Both:

- [x] The player screen sends one request per connection, not one per stream
- [x] A page load with nothing missed redraws no region (its elements are the same nodes after the catch-up), and the focused control keeps the focus when a region is redrawn
- [x] An answer older than the region shown changes nothing, and one of equal version does not undo a broadcast that landed while it was out
- [x] A failed or 5-second-late request is sent again 1 second later until one succeeds; a dropped connection stops it
- [x] A `404` leaves the screen as it is and stops. So does an answer for another player: the browser joined the room again in a second tab
- [x] Back from How to play to a player screen shows the room as it is now, never raw stream markup
- [x] A browser that is no player of the room gets `404` for the player screen's streams, as for the page
- [x] The game's start seen by a catch-up reads "The game has started" once, and the reporter's screen sends `game_started` once

## Verification

`bin/test-all && bundle exec standardrb`

Tests first, the first two red before any code. Both were run red during the investigation, from files that are gone:

1. "I'm ready tapped before the stream is confirmed, with a bot", a system spec at 1440x900. Hold the subscription back with the driver's CDP command `Page.addScriptToEvaluateOnNewDocument`, whose script replaces `window.WebSocket` with a subclass whose `send(data)` calls `super.send(data)` after 1500 ms. Then on the landing pick Easy, Start a game, join as Alice, wait for "You're in", check that no `turbo-cable-stream-source[connected]` is on the page (`visible: :all`), and tap I'm ready. Expect `#set_button` on the page and `#ready_button` gone, with no reload. Red today: the game is playing, both streams connect, `#ready_button` stays, and only a reload brings `#set_button`
2. "A connection dropped while the game starts", a system spec at 1440x900. The host joins, Bob joins in a second session, the host taps I'm ready and its vote shows. In the host's page call `subscription.consumer.disconnect()` on every `turbo-cable-stream-source`, let Bob tap I'm ready and see SET!, then call `subscription.consumer.connect()` on them in the host's page. Expect `#set_button` in the host's page. Red today: it still reads "Ready, waiting for 1 more"
3. The same drop on the big screen, and the other states of the criteria
4. Request specs for both addresses asked for Turbo Streams: the targets, the headers, `404`, and the HTML answer unchanged

Put the drop and reconnect steps, and the held socket, in `spec/support/system/`, waiting on the `connected` attribute rather than on a sleep. Specs near this: `spec/system/stale_broadcasts_spec.rb`, `spec/system/realtime_sync/`, `spec/system/picks_across_redraw_spec.rb`, `spec/system/keyboard_focus/`, `spec/system/announcements_start_end_spec.rb`, `spec/support/system/{host_room,window,page_version}.rb`.

## Out of scope

- A "Reconnecting…" line or any other sign of a lost connection on these two screens
- Polling, or an update path for a network that blocks WebSockets altogether
- Replaying the missed broadcasts one by one, a custom Action Cable channel, a new route or a stored event log
- Sending again a pick tapped while the connection was down (§11 keeps its rules)
- Finding another cause for the owner's report: the investigation tried the ordinary flow and it works

## Comments

> *This was generated by AI during triage.*

Bug, confirmed by the investigation's two reproductions and by the code: every action answers `204`, the redraw comes only from `broadcast_game_state` and its siblings, and no script does anything when a stream connects. The flaw lives on exactly two pages, the player screen and the big screen, and the scope covers both. That it is the path the owner met is likely, not proven.

Decided for you: a screen that missed an update catches up silently, with no "Reconnecting…" line, because the request asks for the right state, not a new sign, and a line would need a design pass. Instead of: the TV screen's line on the player screen and the big screen too.

Decided: the catch-up asks the page's own address for Turbo Streams, because it keeps the page's cookies and checks and gives nobody a new way in. Instead of: a new route like the TV screen's `/state`, or a reload, which would drop the streams again and close the settings menu and the Game options sheet.

Decided: it runs on the first connection of every page load too, because the owner's likeliest case is a tap before the streams are up. Instead of: on reconnections only.

Decided: a region is redrawn only when something changed, because a redraw on every page load could take a button away under a finger. Instead of: rendering every answer as an equal broadcast is.

Decided: a failed request is tried again every second while the streams are up, each given 5 seconds, because the TV screen does the same. Instead of: one try, which would leave the screen stale after a second hiccup.

Decided: a screen whose browser has since joined as another player stays as it is, because its streams are still the first player's. Instead of: showing the new player's state on the old page.

> *Added by the build.*

Decided: the two pages answer streams only to a request that takes nothing else, because Turbo's join form lists streams first and keeps that through its redirect to the player screen, which must answer the page. Instead of: `respond_to`, which would have broken joining.

Decided: the hook roots carry `data-timed` (which lockouts, No Set block and forfeit notice show) and `data-player` (whose status it is), added to SPEC §7's hooks, because equal versions and a second tab's player cannot be told apart otherwise.

Decided: CHECK fails on gem advisories only (bootsnap, kamal, rdoc, rubyzip), which this build did not touch, so it is committed as it is. The importmap audit and Brakeman, run on their own, find nothing.

Deferred (batch spec-helpers): Move `on_new_pages(source)` and the `after` hook that removes its scripts from the "catch up" context (`spec/support/system/catch_up.rb`) into a module every system spec gets (beside `SystemPageHelpers` in `spec/support/system/page_helpers.rb`), and use it in the "tv polls" context (`spec/support/system/tv_polls.rb`) and in `spec/system/tv_screen/band_clock_spec.rb`, which each call `Page.addScriptToEvaluateOnNewDocument` and `Page.removeScriptToEvaluateOnNewDocument` by hand. Specs only. Also in: `spec/system/waiting_invite/web_share_spec.rb:11,23`, and `spec/support/system/telemetry.rb:7,15`, which never removes its scripts.

Deferred (batch spec-helpers): Add one `wait_until(seconds = 5) { ... }` to `SystemPageHelpers` (`spec/support/system/page_helpers.rb`) that polls its block every 50 ms against a monotonic deadline and fails with a message when the block never turns true, and call it in place of the hand-written waits the range added: the two `Timeout.timeout(5) { sleep 0.05 until ... }` lines in `spec/system/catch_up/player_playing_spec.rb`, the one in `spec/system/game_options/sheet_spec.rb` and the deadline loop in `expect_no_running_fakes` (`spec/support/system/failed_browser_start.rb`), which keeps its `expect(running_fakes).to be_empty`. Specs only. Also in: the four older waits with a `Time.current` deadline, `spec/support/system/display_preference_requests.rb:40`, `spec/support/system/tap_card_claim.rb:35`, `spec/system/picks_across_redraw_spec.rb:44` and `spec/system/stimulus_polish/picks_spec.rb:41`.

Deferred (park): Give each screen's regions one list that its broadcasts and its catch-up answer both read: a method on `Game` (`app/models/game.rb`) returning the big screen's hook roots with their partials and locals (`board`, `scoreboard`, `announcement`, `start_button`, `room_tile`), used by `broadcast_game_state` and by `GamesController#show`'s `answer_catch_up`, and one on `Player` (`app/models/player.rb`) for `controller_status`, used by `broadcast_controller_status` and `ControllersController#show`, so a region added to a broadcast is in the catch-up too. The streams sent and the answers stay as they are (the catch-up leaving `start_button` to `board`, which holds it). Parked in docs/tidy-backlog.md.
