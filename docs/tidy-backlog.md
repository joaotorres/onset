# Tidy backlog

Minor follow-ups parked on 2026-12-14 to save build cost; refile one with /request when it matters.

## 139: Account build tidy-ups

In `app/controllers/players_controller.rb` the "SPEC.md, §8 Join page: the host browser's newest player is the host player..." comment is glued onto the end of the `current_user&.update!(last_player_name: ...)` line; move it to its own line above the host line.
GLOSSARY.md's Account and Stats entries say `_Avoid_: Profile` while SPEC Accounts has a `### Claim profile` heading: make glossary and SPEC agree on one word.

## 142: SPEC Claim profile says messages, not refusals

SPEC Accounts, Claim profile, "Joining again from another browser" says Continue "shows none of the refusals that only stop a new join".
GLOSSARY's **Refusal** means only the "There's a Set" answer to a No Set call: reword to "none of the messages that only stop a new join".

## 149: Deleted-account notice's phone gap matches the design

The landing's deleted-account notice sits in the actions section's 24px gap on phones; DESIGN v17 Screens > Landing draws it with the column's 20px gap under the tagline.
Either match the design's 20px or correct the design to the built 24px.

## 150: One home for the system specs' layout helpers

`css(selector, property)` is copied in `spec/system/stats_layout_spec.rb`, `account_deletion_spec.rb` and `login_layout_spec.rb`; `inner_height` in `stats_layout_spec.rb`, `login_layout_spec.rb` and `byline_footer_fit_spec.rb`.
Move them, and any other getComputedStyle or window-measurement copies (`page_rect` and the like), into one module in `spec/support/` included for system specs.

## 151: Save never returns to the name and colors page, whatever the address's form

The name and colors page's Save compares `return_to` with "/account/edit" exactly, so "/account/edit/" (same route) sends Save back to the page.
Compare the routed path, ignoring a trailing slash and the query, so every address that opens the page reads as /stats.

## 169: One pill-parts-whole check in the waiting fit helper

`spec/support/system/play_area_fit.rb` checks pill parts are held whole twice: in Ruby (`expect_pill_parts_whole`) and in the waiting misfits script, each with its own selector list.
Keep one check and one selector list, as ticket 167 did for the inside-the-board check.

## 171: One request-spec join helper

`join_as` in `spec/requests/players/claim_profile_spec.rb`, `join` in `spec/requests/players/add_bot_row_spec.rb` and `spec/requests/in_game_rate_limits_spec.rb`, and `join_host` in `spec/requests/add_bot_buttons_spec.rb` all post the join form with small differences.
Fold them into one helper with keyword options in `spec/support/requests/players.rb`, as 166 did for system specs.

## 172: One live-User check in GameResult and Player

"This User row still exists" is written three ways: `GameResult.write_for`'s `User.where(id: ...).pluck(:id)` (`app/models/game_result.rb`), `Player.claim_for`'s `User.exists?` and `Player#drop_deleted_user_id` (`app/models/player.rb`). Make it one check, each still inside its write's transaction.
Also one `spec/support` helper for the deleted-User set-up inlined twice in `spec/models/game_result_spec.rb` and once in `spec/models/player_spec.rb`.

## 174: Tidy the waiting remove-controls fit spec

In `spec/system/big_screen_fit/waiting_remove_controls_spec.rb`: drop the first example's checks that `expect_waiting_fits` already makes; write box-inside-box checks through one shared helper in `spec/support/system/play_area_fit.rb` with the 0.5px slack.
The add-bot tile fit example should measure `[role=group][aria-label='Add a bot']` (asserting it exists), not the empty `#room_tile` wrapper.

## 175: Remove-bot focus example names match what they assert

`spec/system/bots/remove_bot_focus_spec.rb`: the example "moves nothing when the bot goes within 3 seconds, to confirm the lapse is what held it back" asserts the opposite (focus moves to the next bot's remove control).
Rename it, and check the file's other example names against what each asserts.

## 176: One bounded tab_to helper for system specs

The "press Tab until X has focus" loops in `spec/system/bots/remove_bot_look_spec.rb` (`focus_by_keyboard`), `host_player_screen_spec.rb` and `add_bot_look_spec.rb` loop until the suite timeout when a control never takes focus.
One `tab_to` helper in `spec/support/system/keyboard_focus.rb` that fails after a bounded number of presses.

## 177: Split system spec files over 8 s

Split the system spec files `bin/test-all` names over 8 s by their describe groups (CLAUDE.md, Testing): `spec/system/bots/host_player_screen_spec.rb` was 9.8 to 10 s, plus any others a full run names.
`spec/system/big_screen_fit/waiting_remove_controls_spec.rb` was at 7.8 s; split it too if a full run names it.

## 178: One HostRoom module per spec type

`spec/support/system/host_room.rb` and `spec/support/requests/host_room.rb` both define `module HostRoom`, so each spec type gets the other's helpers and `spec/requests/players/claim_profile_spec.rb`'s local `join_as` shadows the system one.
Give each spec type's module its own name and fix the system file's header comment.

## 179: Use the shared game_result and focused_id helpers

`game_result` is still inlined in `spec/requests/account_deletion_spec.rb` and `spec/system/stats_layout_spec.rb` (include `GameResults` for system specs, with keyword options for extra columns); `focused_id` in `spec/system/settings_menu/closing_spec.rb`.
Grep `spec/` for other inline `GameResult.create!` or `document.activeElement.id` reads of the same shape.

## 180: Add-bot buttons partial takes full: from its callers

`app/views/players/_add_bot_buttons.html.erb` calls `game.full?` again per render; take `full:` from its callers (`app/views/games/_add_bot.html.erb`, `app/views/players/controller/_add_bot.html.erb`) so the "Room full" note and disabled buttons come from one read.
Drop the `min-w-0 flex-1` the player-screen caller passes in `box:`, which the partial already puts on the form.

## 181: SetCookie cookie_pair helper

`SetCookie` in `spec/support/requests/set_cookie.rb` gets `cookie_pair(name)` for a Set-Cookie line's name=value part, used by `expect_year_long_cookie` and by `expect_deleted` in `spec/requests/display_preferences_spec.rb`.
`expect_deleted` also reads `path=/` through `cookie_attrs` instead of its own split.

## 182: One start_with helper for system specs

`join(names:, cards:)` in `spec/support/system/claim_submit.rb` and `start_with(names, cards:)` in `spec/support/system/player_screen.rb` have the same body.
Keep one, `start_with`, beside `join_as` in `spec/support/system/host_room.rb`, and point both contexts' callers at it.

## 200: One shared take(*hexes) spec helper and the glossary's Name and colors link

`take(*hexes)` is copied in `spec/requests/players/straight_in_spec.rb` and `spec/requests/players/preferred_colors_spec.rb`: move it to one shared context in `spec/support/`.
GLOSSARY's Settings menu entry: say the Name and colors link shows on the pages that carry the account links except the name and colors page, as SPEC §8 Settings menu and the code do.

## 203: Other players' waiting roster keeps its part gap; shared bot pill and row spec helpers

Kind: visual. Other players' (not the host's) Waiting roster rows get back the pre-v20 part gap, 8px portrait and 7px landscape (`gap-2 landscape:max-lg:gap-[7px]`, 10px on computer as now); DESIGN v20/v21 changed only the host's roster but 198 tightened every player's to 6px.
Also move `pill(name)` and `row(name)`, copied in `spec/requests/bot_level_spec.rb` and `spec/requests/bot_removal_spec.rb`, into one shared context in `spec/support/`.

## 224: Share the copied style and row spec helpers

`spec/system/waiting_invite/qr_on_screen_spec.rb:34` copies `style(selector, property)` from the "theme" shared context (`spec/support/system/theme.rb:69`): include that context instead.
`spec/system/bots/host_player_screen_spec.rb:9` and `host_player_screen_fit_spec.rb:9` both define `row` (the add-bot group's selector): move it into a shared context in `spec/support/system/`.
- 2026-12-17, from 249: SPEC Win by 2's Telemetry bullet to say a game its rule ends reports `quick_win` only with cards left in its deck, a win at the deal that empties it reporting `deck_exhausted`, as §17 says.
- 2026-12-17, from 249: a helper spec example for a First to 5 room that plays on after one person forfeits, then ends by a quick win with cards left, reporting `quick_win`.
- 2026-12-17, from 253: the forfeit screen request spec's scores-shown check (`spec/requests/players/forfeit_screen_spec.rb:38`) to compare the Forfeited line's own text exactly, "Your score stays at 0", as the Hide scores check does, instead of `include`.
- 2026-12-24, from 254: in `resize` (`spec/support/system/window.rb`), drop the 50 ms sleep or skip it on the first padding pass if the sweep specs (`big_screen_fit/waiting_sweep_*`, `ended_sweep`) run near the 8 s per-file limit, and reword the under-500px comment to say it pads until the height matches, the width staying at Chrome's 500px minimum.
- 2026-12-25, from 267: SPEC §5's route block has `patch :options` among the room's member routes, while `config/routes.rb` has `resource :options, only: [:update]`, answered by `OptionsController`; write the block as the routes file has it.
- 2026-12-25, from 271: in `spec/system/big_screen_small/short_rows_spec.rb`, also check `small_misfits` in every state and `leave_link_misfits` while waiting and playing, in both themes, at 932×430, 1280×420, 1280×480 and 1280×519, where the review measured no overlap; and add 844×390 to the ended example in `spec/system/big_screen_small/top_row_spec.rb`.
- 2026-12-29, from 183: In `bin/test-all` and `bin/screens`, write the "run a preparation step quietly, and on failure print its output, a line naming the step and exit with its status" block once per script as a shell function (e.g. `prep "the tailwind build" bin/rails tailwindcss:build`), called for the database, tailwind and Chrome for Testing steps, with the same messages and exit statuses as now.
- 2026-12-29, from 191: Give a just-dealt card's arrival look one helper for the big screen and the player screen: in `app/helpers/animation_clock_helper.rb`, one method that takes the game, the card and the screen's outline classes (`outline-4 outline-offset-4 rounded-xl [--arrive-extent:8px]` or `outline-3 [--arrive-extent:3px]`) and returns the classes and the clock style together, nil for a card not just dealt, used by `app/views/games/_board.html.erb` in place of its two `game.just_dealt?(card.id)` asks and by `app/views/players/controller/_board_strip.html.erb` in place of its `arrive` and `clock` lambdas, with the same markup as now. And where the parked line from 262 names the arrival's length on `Game`, have `end_arrival` in `spec/support/system/pick_ring.rb` and the last example of `spec/views/tvs/board_spec.rb` compare with that constant instead of a bare 3000, and add one expectation that `ClearLastDealtJob` is enqueued that many seconds out, so the stylesheet's `arrive 3s`, the TV's fade and the job's wait are each held to it.
- 2026-12-29, from 234: Give the segmented controls one home for their segment label look: the selected fill, label colors, focus and pressed classes shared by the landing's Standard and A bot segments (`app/views/lobbies/new.html.erb`) and the settings menu's Theme and Card colors segments (`app/views/layouts/_settings.html.erb`) written once (a component class in `app/assets/tailwind/application.css` or one local string per file), each control keeping its own height and text size, with no change to how any of them looks.
- 2026-12-29, from 237: In `spec/system/keyboard_focus/join_swatches_spec.rb`, also read the focused swatch label's computed `outline-color` and expect blue-500 (as `keyboard_focus/main_screen_link_spec.rb` reads its link's), since the criterion asks for a blue-500 outline and the spec checks only style and width.
- 2026-12-29, from 239: In `spec/system/announcements_start_end_spec.rb`, after the player's own Play again vote reload the player screen and expect the live region empty (the last clause of 239's browser criterion, which no spec checks), and drop the stale line 96 comment "Play again votes leave the sentence; the restart reads the start again".
- 2026-12-29, from 242: Have the places that copy a room's four options read `Game#options` (`app/models/game.rb`) instead of spelling out `mode`, `hide_scores`, `deck_levels` and `win_by_two` one by one: the `game_created` props in `app/controllers/concerns/creates_rooms.rb`, the `player_joined` props in `app/controllers/players_controller.rb`, `game_event_props` in `app/helpers/tracking_helper.rb`, `GameResult`'s row in `app/models/game_result.rb` and `User#remember_game_options!` in `app/models/user.rb`, with the same event properties and stored values as now, so the next option is added in one place.
- 2026-12-29, from 245: Flaw: On the player screen, ask `Game#forfeit_notice` once per render and pass the forfeiter along: `app/views/players/_controller_status.html.erb` already holds it as `notice`, but `app/views/players/controller/_status_panel.html.erb` (the `:forfeit_notice` panel) and `status_announcement` in `app/helpers/announcements_helper.rb` each call `game.forfeit_notice` again and use the result with no nil guard, so a render that straddles the end of the notice's 5 seconds raises on nil. Hand the forfeiter to the panel as a local and to `status_announcement`, as `band_panel` in `app/helpers/band_helper.rb` does for the band, with a spec that renders the panel when the second ask would return nil.
- 2026-12-29, from 246: Give `Game` (`app/models/game.rb`) one method for "these players cannot keep the room going" (fewer than two in play, or no person among them) and use it in `Game#forfeit!`, in `game_forfeited_props` (`ends_game`) and in `end_reason` in `app/helpers/tracking_helper.rb`, which each spell the rule out today, with no change in behaviour.
- 2026-12-29, from 246: Split `app/views/players/_controller_status.html.erb` by the room's status and write the playing frame once: keep the `#controller_status` root, its data attributes and the header rows where they are, move the waiting body and the game over body into partials of their own under `app/views/players/controller/`, and give the playing states one partial that works out the board strip's `mode:` and the status panel's `variant:` for the state, renders the body, scoreboard, board strip, action column and status panel once, and asks `forfeited` once to choose between `players/controller/forfeited` and the state's own SET! slot and pill (found, someone else claiming, No Set, locked, idle), the viewer's own claim keeping its tray, claim block and Submit. The markup sent stays the same in every state.
- 2026-12-29, from 246: In spec/requests/players/forfeit_screen_spec.rb, render the player screen of a player still in play in each playing state (idle, a No Set call, someone else claiming, a found Set, the viewer locked out) and expect `#forfeit_button`; in spec/system/forfeit/forfeit_spec.rb's two-player example open the other player's screen in a second session and expect its Play again button. The forfeiter's own screen in those states is the `Deferred (low)` on this ticket.
- 2026-12-29, from 254: Give the system specs' viewport helper one name: drop `alias_method :emulate_viewport, :resize` from the "resizable window" context (`spec/support/system/window.rb`) and change the 25 `emulate_viewport(` calls (in `spec/support/system/big_screen_small.rb`, `play_area_fit.rb` and nine files under `spec/system/`, `account_links_layout_spec.rb` with 14 of them) to `resize(`, the name the other 208 calls use. Specs only, no behaviour changes. Also in: `spec/system/settings_menu/segment_space_spec.rb:72,80` writes the same `Emulation.setDeviceMetricsOverride` call out by hand, with an `after` (`:10`) that `restore_window` now makes for every example.
- 2026-12-29, from 254: Remove the line dated 2026-12-24, "from 254", from `docs/tidy-backlog.md` (the one about the 50 ms sleep in `resize` and the under-500px comment in `spec/support/system/window.rb`): commit 02358fb replaced `resize` with one viewport emulation call, so there is no sleep or padding comment left to change.
- 2026-12-29, from 258: Gather the big screen's waiting hero text sizes from 1280x720 up into one place: move the block "Big screen waiting hero with option lines" from the end of `app/assets/tailwind/application.css` up beside "Big screen, small windows, waiting", fold into it the option-line sizes `app/views/games/_board.html.erb` now sets by utilities and by its `option_lines > 0 ?` class switch (the rules line and the three `data-hero-option` lines keeping only their base classes), write the trio that `(1280px <= width < 1440px) and (height >= 900px), ...` and `(1440px <= width < 1680px) and (height >= 1080px)` both hold once, and correct the view's comment that points at "application.css, Win by 2 hero". Every size at every window stays as `spec/system/big_screen_fit/waiting_option_lines_*_spec.rb` measure it today.
- 2026-12-29, from 260: Move the facts the TV partials re-derive from the big screen's into one place both read, as 263 did for the band with `BandHelper`: a helper for a scoreboard row's state (claiming, forfeited, greyed, and which tag it wears) used by `app/views/games/_scoreboard.html.erb` and `app/views/tvs/_scoreboard.html.erb`; a `Game` method for the podium's columns in display order with each one's slot (second, first, third, missing places left out) used by `app/views/games/_board.html.erb` and `app/views/tvs/_ended.html.erb`; and the number of bars a deck level lights beside `Game#deck_level` (`app/models/game.rb`), read by `app/views/games/_deck_marker.html.erb` and `app/views/tvs/_deck_line.html.erb`. Each screen keeps its own markup and classes; nothing a viewer sees changes.
- 2026-12-29, from 261: Give the waiting room's option lines and its start line one source the three screens read: a helper (in `app/helpers/games_helper.rb`) returning, in display order, the options a room has on with each one's sentence ("Scores are hidden until the game ends", "The deck shows as beginning, middle or end", "First to 5, and a win needs a 2-point lead"), looped over by `app/views/games/_board.html.erb`, `app/views/players/_controller_status.html.erb` and `app/views/tvs/_waiting.html.erb`, each drawing its own mark and classes per option and taking its line count from the list's size in place of `option_lines`, `option_count` and the `shown` counter; and one method on `Game` (`app/models/game.rb`, beside `startable?`) or helper for why the room cannot start ("Need a person to play" or "Need at least 2 players") used by `app/views/games/_start_button.html.erb` and `tvs/_waiting.html.erb`. What each screen shows stays as it is.
- 2026-12-29, from 262: Name the arrival look's length once: add a constant to `app/models/game.rb` beside `FOUND_SET_TIME` and `RESULT_TIME` (3 seconds), use it for the two `ClearLastDealtJob.set(wait: 3.seconds)` calls there and for `fade_for: 3000` in `app/views/tvs/_board.html.erb`, and have that partial and `app/views/tvs/_band.html.erb` turn a time into the ms `tv.js` reads through one helper instead of `(dealt_at.to_r * 1000).to_i` in one and an `ms` lambda in the other. Nothing a user sees changes.
- 2026-12-29, from 263: Build the big screen's result sentence from what its band shows: in `app/helpers/announcements_helper.rb`, have `result_announcement` take the headline's words from `BandHelper::BAND_WORDS`, the point from `band_points` and the reason and lockout from the parts `band_subline` joins (`app/helpers/band_helper.rb`), as the four other panels of `app/views/games/_announcement.html.erb` already do, and give the player screen's locked panel one helper for its "Time's up!" or "Wrong!" with the " −1" that both `status_announcement` and `app/views/players/controller/_status_panel.html.erb` call, so the rule that hides a point in a Hide scores room is written once per screen. The sentences read out stay word for word as now.
- 2026-12-29, from 267: Write the check box's look and the main screen link's look once each, as the parked line from 234 asks for the segment: the border, fills, checked colors and focus outline shared by the three `check_box_tag` calls in `app/views/lobbies/new.html.erb` and the `box` string in `app/views/players/controller/_options_sheet.html.erb` (a component class in `app/assets/tailwind/application.css` that takes `checked` and `aria-checked` alike, or at least one local string in `lobbies/new.html.erb` for its three), and the blue, hover, underline and focus classes shared by the Back to the main screen links in `app/views/games/show.html.erb`, `app/views/games/_board.html.erb` and `app/views/players/_controller_status.html.erb`, each place keeping its own size and position; and when the segment's look gets its home, have the sheet's `segment` string read it too. Nothing changes in how any of them looks.
- 2026-12-29, from 268: Name the host player once: rename `Player#shows_bot_controls?` (`app/models/player.rb`) to `host?`, with a comment saying it draws the host's controls (the bot rows, Game options) and that requests are still answered by the `host_game` cookie (`ApplicationController#host?`), update its callers (`app/views/controllers/show.html.erb`, `app/views/players/_controller_status.html.erb`, `app/views/players/controller/_roster.html.erb`, the comments in `_add_bot.html.erb` and SPEC §4 `Player`), and have `join_room` in `app/controllers/players_controller.rb` ask `@player.host?` where it writes `@game.host_player_id == @player.id`. No behaviour changes.
- 2026-12-29, from 269: Give each screen's regions one list that its broadcasts and its catch-up answer both read: a method on `Game` (`app/models/game.rb`) returning the big screen's hook roots with their partials and locals (`board`, `scoreboard`, `announcement`, `start_button`, `room_tile`), used by `broadcast_game_state` and by `GamesController#show`'s `answer_catch_up`, and one on `Player` (`app/models/player.rb`) for `controller_status`, used by `broadcast_controller_status` and `ControllersController#show`, so a region added to a broadcast is in the catch-up too. The streams sent and the answers stay as they are (the catch-up leaving `start_button` to `board`, which holds it).
- 2026-12-29, from 272: bring up to date the two notes left from when `resize` (`spec/support/system/window.rb`) resized the real window, which 02358fb stopped: remove the 2026-12-24 entry from 254 in `docs/tidy-backlog.md`, whose 50 ms sleep and under-500px comment are gone, and reword the comment at `spec/support/system/play_area_fit.rb:149`, which says a resize takes most of a sweep's time.
- 2026-12-29, from 272: Flaw: `spec/system/tv_screen/band_clock_spec.rb:139` (the fades do not start again on a swap) failed once in three full runs on 2026-12-29: the fade's start had moved 109 ms, with 50 ms allowed. Find out whether the TV's clock estimate moves under load or the check is too tight, before changing either.
