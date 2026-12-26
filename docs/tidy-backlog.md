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
