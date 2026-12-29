# Standards review notes: 50719fe..HEAD

Hard = breach of a documented standard (CLAUDE.md, SPEC.md). Smell = baseline judgement call.

Ticket 183:
Checked `bin/test-all` and `bin/screens` at HEAD against CLAUDE.md (Testing, guardrails): no hard breach.
- Smell (judgement), possible Duplicated Code: the "capture a preparation step's output, on failure print it, name the step, exit with its status" block is written out in full for each step: `bin/test-all:24-29`, `:31-36`, `:41-48` (the third added by 1dd66c4) and `bin/screens:18-23`, `:25-30`. Five copies of `prep=$(...) || { prep_status=$?; printf ...; echo "...did not run."; exit "$prep_status"; }` that differ only in the command and the step's name.
Deferred (park) on 183: In `bin/test-all` and `bin/screens`, write the "run a preparation step quietly, and on failure print its output, a line naming the step and exit with its status" block once per script as a shell function (e.g. `prep "the tailwind build" bin/rails tailwindcss:build`), called for the database, tailwind and Chrome for Testing steps, with the same messages and exit statuses as now.
Done: 183

Ticket 191:
Checked `app/helpers/animation_clock_helper.rb`, the migration (one, additive: CLAUDE.md Code style met), `app/models/game.rb` deals, `games/_board`, `games/_announcement`, `players/controller/_board_strip`, `_status_panel` at HEAD. No hard breach.
- Smell (judgement), possible Duplicated Code, small: a just-dealt card's arrival look is two halves each guarded by its own `game.just_dealt?(card.id)`: `app/views/games/_board.html.erb:129` asks it twice in one tag (style, then classes), and `app/views/players/controller/_board_strip.html.erb:10,12` has two lambdas `arrive` and `clock` with the same guard, called side by side three times (lines 24, 36-37, 49). One helper returning the classes and the style together would halve it. Not worth a ticket by itself; see the range note on the arrival length (the 3 s is written in `Game#resolve_no_set!`, `#deal_found_set!`, the CSS and, from 262, `tvs/_board`).
Done: 191

Ticket 234:
Checked `app/views/layouts/_settings.html.erb`, `app/views/lobbies/new.html.erb`, the new spec. No hard breach.
- Smell (judgement), possible Shotgun Surgery / Duplicated Code: the segmented control's label look is one long class string written out four times (`app/views/layouts/_settings.html.erb:45` Theme, `:60` Card colors; `app/views/lobbies/new.html.erb:33` Standard, `:50` A bot), so one fill change was four edits in two files, and the ticket added a spec that scans `app/views` for a leftover `has-checked:bg-gray-700` to guard it (`spec/system/dark_contrast/selected_segment_spec.rb:68`). The settings pair differ from the landing pair only in height, text size and outline-vs-ring.
Deferred (park) on 234: Give the segmented controls one home for their segment label look: the selected fill, label colors, focus and pressed classes shared by the landing's Standard and A bot segments (`app/views/lobbies/new.html.erb`) and the settings menu's Theme and Card colors segments (`app/views/layouts/_settings.html.erb`) written once (a component class in `app/assets/tailwind/application.css` or one local string per file), each control keeping its own height and text size, with no change to how any of them looks.
Done: 234

Ticket 235:
Checked `app/assets/tailwind/application.css` palette variables, `spec/requests/settings_sources_spec.rb`, `spec/support/system/card_colors.rb`. No hard breach: the luminance lambda in `settings_sources_spec.rb:53` computes from hex in a request spec, and the two existing luminance helpers (`spec/support/system/caller_shades.rb:100`, `locked_entry.rb:27`) are system-only and read rgb() strings or run in the browser, so it is not a second copy of a helper two files use.
- Smell (judgement), Duplicated Code, minor: WCAG relative luminance is now written three times in `spec/` (the two above and this one). No Deferred: the three take different inputs in different spec types.
Done: 235

Ticket 236:
Checked `application.css` reduced-motion rule, `spec/support/system/motion_preference.rb`, `pending_look.rb`, the new spec. No hard breach: the helper moved to `spec/support/` rather than being copied (ticket's Decided line).
- Smell (judgement), Duplicated Code, minor: `reduce_motion!` and `allow_motion!` (`spec/support/system/motion_preference.rb:5-11`) are the same CDP call but for the value. No Deferred.
Done: 236

Ticket 237:
Checked `app/views/players/new.html.erb` at HEAD. No hard breach. The swatch focus classes are copied from the name and colors page on purpose (ticket's `Decided:` line), so not a smell to report.
Done: 237

Ticket 238:
Checked `app/helpers/announcements_helper.rb`, `app/javascript/controllers/announcer_controller.js` (in `app/javascript/controllers/`, auto-registered: CLAUDE.md Rails 8 conventions met), `games/_announcement`, `players/_controller_status` at HEAD. No new user-facing action, so no `jtTrack` event owed. No hard breach beyond the spec-helper copies already filed as 251.
- Smell (judgement), possible Duplicated Code: each announcement sentence re-decides what its screen's visible line already decided, in a second place. `waiting_announcement` (`app/helpers/announcements_helper.rb:33-39`: `total < 2`, then `start_voters.include?(player.id)`) repeats the cascade at `app/views/players/_controller_status.html.erb:114-118`; `game_over_announcement` (`:43-50`) repeats the winner line at `_controller_status.html.erb:151` ("You win" / "NAME wins" / "Tied for first at"); `big_game_over_announcement` (`:53-56`) repeats the headline at `app/views/games/_board.html.erb:78` (and, from 264, `app/views/tvs/_ended.html.erb:9`). A change of wording or of the rule has to be made in both. No Deferred: the visible lines carry markup (bot mark, star) the sentences must not, and request specs pin both; noted for the range section.
Done: 238

Ticket 239:
Checked the one-branch change in `announcements_helper.rb:44`. No hard breach.
- Smell (judgement), Duplicated Code, small: "Ready, waiting for #{n} more" is built in `waiting_announcement` (`:36`) and `game_over_announcement` (`:44`), and each is a copy of a visible line (`_controller_status.html.erb:117`, `:165`). No Deferred.
Done: 239

Ticket 242:
Checked the migration (one, additive: CLAUDE.md Code style met), `Game#quick_win?`, `games_controller.rb`, `players_controller.rb`, `game_result.rb`, `user.rb`, `tracking_helper.rb`, `lobbies/new.html.erb`, `games/_win_by_two_mark.html.erb`, the `application.css` hunks. `win_by_two` is on every telemetry event this ticket touched and in SPEC §17. No hard breach. The two `Deferred` lines in its Comments (249, 250) are not repeated.
- Smell (judgement), possible Shotgun Surgery / Data Clumps: a room's four options travel as four separate values everywhere, so adding the fourth was one edit per carrier: `app/controllers/games_controller.rb:17` (create) and the `game_created` props (now `app/controllers/concerns/creates_rooms.rb:16`), `app/controllers/players_controller.rb:74` (`player_joined`), `app/helpers/tracking_helper.rb:29` (`game_event_props`), `app/models/game_result.rb:42`, `app/models/user.rb:25`, `:29`, `:37`. Each spells out `mode: game.mode, hide_scores: game.hide_scores, deck_levels: game.deck_levels, win_by_two: game.win_by_two`. Since 267 `Game#options` (`app/models/game.rb:187`) returns exactly that hash and none of these reads it. The clump is where 246's `game_forfeited_props` lost `win_by_two` (see 246).
Deferred (park) on 242: Have the places that copy a room's four options read `Game#options` (`app/models/game.rb`) instead of spelling out `mode`, `hide_scores`, `deck_levels` and `win_by_two` one by one: the `game_created` props in `app/controllers/concerns/creates_rooms.rb`, the `player_joined` props in `app/controllers/players_controller.rb`, `game_event_props` in `app/helpers/tracking_helper.rb`, `GameResult`'s row in `app/models/game_result.rb` and `User#remember_game_options!` in `app/models/user.rb`, with the same event properties and stored values as now, so the next option is added in one place.
- Smell (judgement), Duplicated Code, small: the third waiting option line was added by copying the line beside it, in `app/views/games/_board.html.erb:21-28` (three `<p data-hero-option>` with one class string, differing in mark and words) and in `app/views/players/_controller_status.html.erb:89-108` (three `<p data-option-line>`), and each screen counts its lines by hand (`option_lines`, `option_count`). No Deferred here: see the range section, where 260's TV waiting screen writes the same three lines a third time.
Done: 242

Ticket 243:
Checked `Game::FOUND_SET_TIME`, `Claim#resolve_correct!`, the `.found-set-flash` rule. No hard breach, no smell worth a line: the 3 s is one constant in Ruby, read by `claim.rb:84` and (from 263) `tvs/_band.html.erb:16`; the CSS copy names the constant in its comment. The `Deferred (batch records)` in its Comments (252) is not repeated.
Done: 243

Ticket 244:
Checked the two `@theme` tokens, the keyframes, `games/_board.html.erb:129`, `players/controller/_board_strip.html.erb:10`, `spec/system/pick_ring/arrival_color_spec.rb`. No hard breach.
- Smell (judgement), Duplicated Code, small: "pause the element's animations at their start" is a local helper in `spec/system/pick_ring/arrival_color_spec.rb:8-10` (`hold_at_start`) and the same script inline in `spec/system/player_screen_theme/light_play_spec.rb:29`, which this ticket also edited. Not a hard breach of CLAUDE.md Testing (one is a helper, the other a line), but the next spec to need it will copy it.
Deferred (batch spec-helpers) on 244: Move `hold_at_start(selector)`, which pauses an element's animations at their start, from `spec/system/pick_ring/arrival_color_spec.rb` into `spec/support/system/` and call it from `spec/system/player_screen_theme/light_play_spec.rb`, which runs the same script inline on `[data-board] .animate-arrive`.
- Smell (judgement), small: the arrival look names its color pair twice per screen (`outline-arrive ... light:outline-arrive-light light:[--arrive-outline:var(--color-arrive-light)]` in both views), so the color change was the same edit in two class strings. Falls under 191's note; no Deferred.
Done: 244

Ticket 245:
Checked `Game#forfeit_notice`, `ClearForfeitNoticeJob`, `games/_announcement`, `players/_controller_status`, `players/controller/_status_panel`, `announcements_helper.rb`, the `.forfeit-notice-fade` rule. No new user-facing action (the notice is shown, not tapped), so no `jtTrack` event owed. No hard breach. The `later` copy is already in 251, the SPEC wording in 252.
- Smell (judgement), possible Duplicated Code with a timing edge: `Game#forfeit_notice` reads the clock on every call, and one render of the player screen asks it up to four times: `app/views/players/_controller_status.html.erb:26` (through `timed_parts`), `:302` (`notice = game.forfeit_notice`, which picks the `:forfeit_notice` variant), then again in `app/views/players/controller/_status_panel.html.erb:73` (`forfeiter = game.forfeit_notice`, then `forfeiter.forfeited_at` and `forfeiter.color` with no nil guard) and in `app/helpers/announcements_helper.rb:24` (`game.forfeit_notice.name`, no guard). A render that starts just inside the 5 s and reaches the panel just past it raises NoMethodError on nil, in that player's broadcast or page load. The band was given one ask per render (`app/helpers/band_helper.rb:13`, "Asked once per render: the refusal and the forfeit notice end by the clock"); the player screen was not. Read, not reproduced: the window is the time between two lines of one render.
Deferred (low) on 245: On the player screen, ask `Game#forfeit_notice` once per render and pass the forfeiter along: `app/views/players/_controller_status.html.erb` already holds it as `notice`, but `app/views/players/controller/_status_panel.html.erb` (the `:forfeit_notice` panel) and `status_announcement` in `app/helpers/announcements_helper.rb` each call `game.forfeit_notice` again and use the result with no nil guard, so a render that straddles the end of the notice's 5 seconds raises on nil. Hand the forfeiter to the panel as a local and to `status_announcement`, as `band_panel` in `app/helpers/band_helper.rb` does for the band, with a spec that renders the panel when the second ask would return nil.
- Smell (judgement), Duplicated Code, small: `.forfeit-notice-fade` and its keyframes (`application.css:322-331`) repeat `.found-set-flash` as it was before 243 (opaque to 80%, 5 s). Deliberate per its comment ("An animation of its own, its length never following Game::FOUND_SET_TIME"), so not reported further.
Done: 245

Ticket 246:
Checked the migration (one, additive), `Game#forfeit!` and its guards, `Player#forfeited?`/`in_play?`, `GamesController#forfeit` (rate limited, no secret in the URL), `config/routes.rb`, `app/javascript/controllers/forfeit_controller.js` (in `controllers/`, auto-registered), `tracking_helper.rb`, the forfeit partials, the spec files' helper definitions. The new action has its `jtTrack` event (`game_forfeited`, snake_case, no navigation so no beacon) and its §17 row. The zero-argument `set_ids` is already in 251.
- Hard (SPEC §17 Custom events, `SPEC.md:674`: "every event below that carries `mode` carries `hide_scores`, `deck_levels` and `win_by_two` too"; CLAUDE.md Shared conventions points a new event at that table): `game_forfeited_props` (`app/helpers/tracking_helper.rb:39`) sends `mode`, `hide_scores`, `deck_levels`, `player_count`, `ends_game` and no `win_by_two`, though 242 had added the column an hour earlier. The ticket's `Decided:` line and criterion 14 list the properties without it, which reads as written before 242 landed rather than as a decision to leave it out; every other event with `mode` has it.
Deferred (low) on 246: Send `win_by_two` with the `game_forfeited` event, as SPEC §17 asks of every event that carries `mode`: add it to `game_forfeited_props` in `app/helpers/tracking_helper.rb` (reading the four options from `Game#options` keeps the next option from being missed again) and to the expected properties in `spec/helpers/tracking_helper_spec.rb` and the forfeit system spec.
- Hard (CLAUDE.md Testing: "A helper two spec files use lives in `spec/support/` ... never as a second copy"): `spec/requests/games/forfeit_spec.rb:9-21` defines `join(name, color)`, `token_of(name)` and `play!`, each the same as the one in `spec/requests/in_game_rate_limits_spec.rb:16-29` (join: `open_session` then post the join form; token_of: the player's `session_token`; play!: the same `game.update!(status: :playing, board: (0..11).to_a, deck: (12..80).to_a, discard: [])`). The `join` family is parked as tidy-backlog 171, which does not name this file or `token_of`/`play!`.
Deferred (batch spec-helpers) on 246: Move `join(name, color)` (a session of its own that posts the join form), `token_of(name)` and `play!`, written the same in `spec/requests/games/forfeit_spec.rb` and `spec/requests/in_game_rate_limits_spec.rb`, into one shared context under `spec/support/requests/` that both include (CLAUDE.md, Testing: never a second copy); the parked tidy-backlog item 171 folds the other request-spec join helpers into the same place.
- Hard, same standard, already covered: `focused_id` is redefined in `spec/system/forfeit/forfeit_spec.rb:17`, word for word the one every system spec already gets from `spec/support/system/page_helpers.rb:3`. Tidy-backlog 179 ("Use the shared game_result and focused_id helpers", grep `spec/` for others) covers it; no new Deferred. Also in: that item should name `spec/system/forfeit/forfeit_spec.rb`.
- Smell (judgement), possible Duplicated Code: "the room cannot go on: fewer than two in play, or no person" is written three times: `app/models/game.rb:397` (`remaining.size < 2 || remaining.none? { |p| !p.bot? }`), `app/helpers/tracking_helper.rb:40` (`others.size < 2 || others.none? { |p| !p.bot? }`, predicting it) and `:48` (`in_play.size < 2 || in_play.none? { |p| !p.bot? }`, reading it back). The helper re-derives a model rule twice; a change to the rule (say, two bots may play on) has three homes.
Deferred (park) on 246: Give `Game` (`app/models/game.rb`) one method for "these players cannot keep the room going" (fewer than two in play, or no person among them) and use it in `Game#forfeit!`, in `game_forfeited_props` (`ends_game`) and in `end_reason` in `app/helpers/tracking_helper.rb`, which each spell the rule out today, with no change in behaviour.
- Smell (judgement), possible Repeated Switches: `app/views/players/_controller_status.html.erb` asks `<% if forfeited %> render "players/controller/forfeited" <% else %> SET! slot and pill <% end %>` in five playing branches (`:186`, `:236`, `:262`, `:286`, `:304`), on top of the frame (body, scoreboard, board strip, action column, status panel) each branch already repeats. A sixth playing state must remember the switch. No Deferred here: see the range section on this file.
- Smell (judgement), small: `Game#forfeit!` (`game.rb:390-399`) builds `attrs` with the claim cleared when the forfeiter was claiming, then the ended branch merges `claim_player_id: nil, claim_started_at: nil` again along with the No Set fields; the "no claim" pair and the "no No Set call" triple are spelled out in `restart!`, `cancel_no_set!`, `resolve_no_set!`, `refuse_no_set!` and here, with only `CLEAR_REFUSAL` named. No Deferred.
Done: 246

Ticket 247:
Checked `games/_scoreboard.html.erb`, `players/controller/_scoreboard.html.erb`, `players/controller/_standings.html.erb`, the three `spec/support/system/` edits. No hard breach.
- Smell (judgement), possible Mysterious Name: both scoreboards now set `locked = !claiming && (forfeited || player.locked?)` (`app/views/games/_scoreboard.html.erb:15`, `app/views/players/controller/_scoreboard.html.erb:24`), so `locked` means "drawn dimmed", true for a forfeiter who is not locked, and the tag branch has to test `forfeited` first to undo it. A local named for the look (`dimmed`) with `locked` kept for the Locked tag would read true. No Deferred: two lines, no behaviour.
- Smell (judgement), Duplicated Code, small: each Forfeited tag is the Locked tag beside it with the colors changed (`games/_scoreboard.html.erb:23-25`, `players/controller/_scoreboard.html.erb:42-44`). No Deferred.
Done: 247

Ticket 248:
Checked the one changed example in `spec/models/login_spec.rb:127-133`: RSpec, no helper added, no secret printed. Nothing to report.
Done: 248

Ticket 249:
Checked `end_reason` (`app/helpers/tracking_helper.rb:46-55`) and the new `spec/support/deck_end.rb` (a module in `spec/support/`, included once, no second copy of `leave_in_deck!` or `end_by_no_set_deal!` found in `spec/`). No hard breach. `end_reason`'s first branch is the third copy of the forfeit-end rule noted and deferred under 246; nothing new. The two parked lines in its Comments are not repeated.
Done: 249

Ticket 250:
Checked `spec/models/win_by_two_spec.rb`: the `scores` helper was lifted to the file's top rather than copied, `find_set` split out of `find_set_as`, `set_ids(game)` comes from `spec/support/set_board.rb`. Spec only. Nothing to report.
Done: 250

Ticket 253:
Checked the three one-line wording changes (`lobbies/how_to_play.html.erb:158`, `players/controller/_forfeited.html.erb:9`, `players/new.html.erb:73`) and the spec edits. Wording only; nothing to report. Its parked line (forfeit_screen_spec exact compare) is not repeated.
Done: 253

Ticket 254:
Checked `spec/support/system/window.rb` at HEAD: this ticket's wait loop in `resize` is gone, replaced by 02358fb (other) with one emulated-viewport call. Nothing of 254 left to judge. Note: its parked line in `docs/tidy-backlog.md` ("in `resize` ... drop the 50 ms sleep ... reword the under-500px comment") now asks for a change to code that no longer exists; see other.
Done: 254

Ticket 256:
Checked the `application.css` hunk (one rule moved between two media blocks), `spec/system/big_screen_fit/waiting_win_by_two_spec.rb`, `spec/system/player_screen_top_row/portrait_spec.rb`; its `window.rb` change is superseded by 02358fb. The host-swapping script it wrote inline was moved to `show_real_address` in `spec/support/system/play_area_fit.rb` by 258, so no second copy stands. No hard breach, no smell. Its `Deferred` (258) is not repeated.
Done: 256

Ticket 258:
Checked the `application.css` hunks (`:1104-1113`, `:1335-1359`) and `spec/support/system/play_area_fit.rb` (`show_real_address`, `REAL_ADDRESS`, `OPTION_LINE_WIDTHS`, `option_line_misfits`, `hero_text_misfits`, all in the shared context its callers include). Tailwind only, no Sass. No hard breach.
- Smell (judgement), Duplicated Code, small: the "hero text at the sizes 1280x800 has" trio (scan 24px on 32px; rules and option lines 16px on 22px; the option mark 18px) is written twice, `app/assets/tailwind/application.css:1347-1349` for any option line and `:1352-1354` for three, the same declarations under two media conditions. Plain CSS cannot share them across media blocks without a custom property; no Deferred. The option-line fit now lives in three separate places of the file (the landscape-phone block at `:1105`, these blocks, and 242's compact rules); counted in the range section's note on `application.css`.
Done: 258

Ticket 260:
Checked `app/controllers/tvs_controller.rb`, `application_controller.rb` (`open_to_old_browsers?`), `clocks_controller.rb`, `concerns/renews_display_cookies.rb`, `display_preferences_controller.rb`, `app/views/layouts/tv.html.erb`, `tvs/new`, `tvs/_room`, `tvs/_scoreboard`, `app/assets/stylesheets/tv.css` (code form and rail), `config/routes.rb`, `spec/support/system/tv_screen.rb`. The TV pages stay noindex (the inherited `keep_out_of_search_results`, no skip, no `public/sitemap.xml` entry); no secret in a URL; plain CSS and no Tailwind, importmap, Stimulus or telemetry on this screen is SPEC's own rule (TV screen), so neither the Tailwind guardrail nor the `jtTrack` convention is broken. The cookie writing moved out of `DisplayPreferencesController` into `RenewsDisplayCookies#choose_display_preference` rather than being copied: good.
- Hard: `def end_game = game.update!(status: :ended, board: [], deck: [], discard: [])` at `spec/requests/tvs_spec.rb:287` is, word for word, the helper 247 wrote at `spec/requests/games/forfeited_tag_spec.rb:21` (CLAUDE.md, Testing: a helper two spec files use lives in `spec/support/`, never as a second copy). Not in 251, 265 or `docs/tidy-backlog.md`.
Deferred (batch tv-specs) on 260: keep one copy of `end_game`, the one-line helper that ends a room (`game.update!(status: :ended, board: [], deck: [], discard: [])`), now written the same in `spec/requests/tvs_spec.rb` and `spec/requests/games/forfeited_tag_spec.rb`: move it to a module in `spec/support/` that request specs include, and call it from both files. Also in: the same update written inline in `spec/requests/tvs_spec.rb:243`, `spec/requests/tv_ended_spec.rb:12`, `spec/requests/tv_state_spec.rb:47`, `spec/requests/games/main_screen_link_spec.rb:10`, `spec/system/tv_screen/end_and_replay_spec.rb:18` and `spec/system/tv_screen/leave_link_fit_spec.rb:58`.
- Smell (judgement), Duplicated Code, deliberate: `tvs/_scoreboard.html.erb` re-states `games/_scoreboard.html.erb` row by row (order, the claiming/forfeited/locked marks, the Bot and Away tags) in the TV's own classes, and `spec/requests/tvs_spec.rb` (`expect_same_as_the_big_screen`) pins the two together. The TV cannot use Tailwind classes, so the markup has to differ; what could be shared is the row's facts (claiming, forfeited, greyed, away), which each partial works out itself (`games/_scoreboard.html.erb:15`, `tvs/_scoreboard.html.erb:15`). Counted in the range section; no Deferred here.
- `css` in `spec/support/system/tv_screen.rb:34` against `style` in `spec/support/system/theme.rb` is already in 265; not repeated.
Done: 260

Ticket 261:
Checked `TvsController#state` (rate limit, `skip_before_action :resume_session`, `no-store`), `tvs/show.html.erb`, `tvs/_waiting.html.erb`, `app/assets/javascripts/tv.js` (poll, `changed`, `get`, `syncClock`), `config/routes.rb`, `spec/support/system/tv_polls.rb`. `tv.js` is plain ES5 outside importmap and Stimulus by SPEC's own rule for this screen, so no guardrail is broken; `/tv/:code/state` carries no secret and inherits noindex. No hard breach. `tv_polls.rb` is a shared context its callers include, and builds on "tv screen": good.
- Smell (judgement), Duplicated Code: the words a waiting room shows are written a second and third time. The start line's rule, `(total >= 2) ? "Need a person to play" : "Need at least 2 players"`, is at `app/views/games/_start_button.html.erb:12` and `app/views/tvs/_waiting.html.erb:43`; the three option lines ("Scores are hidden until the game ends", "The deck shows as beginning, middle or end", "First to 5, and a win needs a 2-point lead") at `games/_board.html.erb:20-29`, `tvs/_waiting.html.erb:11-20` and on the player screen. The partial's own comment says "they change together", and `spec/requests/tv_waiting_spec.rb` holds the TV to the big screen's words, so a drift fails a spec; the markup must differ (no Tailwind on the TV), the sentences need not. Deferred once, in the range section, where the third screen joins.
- Smell (judgement), Duplicated Code, deliberate: `syncClock` in `tv.js:120-131` re-does `app/javascript/server_clock.js` and `GIVE_UP_AFTER = 5000` is also `app/javascript/catch_up.js:7`; the TV page loads no module, the comments name the twin. No Deferred.
- `fill_room` in `spec/system/tv_screen/waiting_fit_spec.rb` is already in 251; not repeated.
Done: 261

Ticket 262:
Checked `app/views/tvs/_board.html.erb`, `tvs/_deck_line.html.erb`, `cards/_card.html.erb` and the new `cards/_drawing.html.erb`, `app/helpers/cards_helper.rb`, the `tv.js` fades, `spec/support/system/tv_polls.rb`. The card's drawing moved out of `cards/_card` into `cards/_drawing` so the page's card and the TV's board draw from one partial, and `card_name`/`card_label` share `card_words`: good, no second copy of the drawing. No hard breach. `rgb_of` in `spec/system/tv_screen/board_look_spec.rb` is already in 265; not repeated.
- Smell (judgement), Primitive Obsession / Duplicated Code: the arrival look's 3 seconds has no name. `app/views/tvs/_board.html.erb:19` writes `fade_for: 3000` beside `app/models/game.rb:495` and `:523` (`ClearLastDealtJob.set(wait: 3.seconds)`) and `app/assets/tailwind/application.css:299` (`--animate-arrive: arrive 3s`), while the band next door reads its lengths from the model (`tvs/_band.html.erb:16-17`, `Game::FOUND_SET_TIME * 1000`, `Game::RESULT_TIME * 1000`). The same line turns a time into ms by hand, `(dealt_at.to_r * 1000).to_i`, which `tvs/_band.html.erb:7` has as its `ms` lambda.
Deferred (park) on 262: name the arrival look's length once: add a constant to `app/models/game.rb` beside `FOUND_SET_TIME` and `RESULT_TIME` (3 seconds), use it for the two `ClearLastDealtJob.set(wait: 3.seconds)` calls there and for `fade_for: 3000` in `app/views/tvs/_board.html.erb`, and have that partial and `app/views/tvs/_band.html.erb` turn a time into the ms `tv.js` reads through one helper instead of `(dealt_at.to_r * 1000).to_i` in one and an `ms` lambda in the other. Nothing a user sees changes.
- Smell (judgement), Duplicated Code, small: `{beginning: 1, middle: 2, end: 3}[level]`, how many bars a deck level lights, is in `app/views/tvs/_deck_line.html.erb:7` and `app/views/games/_deck_marker.html.erb:7`, and the three hollow steps are drawn a third time inline at `tvs/_waiting.html.erb:16`. The TV cannot render the Tailwind marker; the level-to-count rule could live on `Game` beside `deck_level`. Counted in the range section; no Deferred.
Done: 262
Stopped: the week's pace, all models at 88%, the week 88% gone
