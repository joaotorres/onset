# Spec reviewer notes, deep review 20261228-224311

Range: 50719fe9ce717168b1a558a7a73ffa080751a91d..HEAD

Ticket 183:
Read the whole diff (bin/test-all, bin/screens). All four steps capture output, print it on failure with one line naming the step, exit with the step's status; guards and pipefail kept; header comments updated. Criteria 1-4 met by reading; no spec covers bash (ticket says so). Changelog starts `Behind the scenes:` and matches. No glossary term. Nothing to report.
Done: 183

Ticket 191:
Read the whole diff. Migration additive (`last_dealt_at`), both deals stamp it (app/models/game.rb `resolve_no_set!`, `deal_found_set!`), helper clamps future stamps and returns nil for nil, applied to exactly the five elements the Scope lists (Correct panel only when correct). Tests: helper on 8 inputs incl. future and nil; found panels at 0.2/1.0/2.5 s; wrong panel carries none; arrival with and without `last_dealt_at`; system spec reads the fade's clock after a rebroadcast. Locked panel and arrival each tested on one delay, but both only pass the stamp to the helper, which is tested on many. Changelog matches. No glossary term. Nothing to report.
Done: 191

Ticket 234:
Read the whole diff. The four labels (landing Standard, A bot, settings Theme, Card colors) move `has-checked:bg-gray-700` to `gray-500`, nothing else on them changes; comments aligned to v26. System spec covers both landing widths, a second A bot choice, both settings groups, light, First to 5 in both themes, and no `has-checked:bg-gray-700` left (Grep at HEAD: none). Pressed criterion rides the unchanged `tap_feedback/pressed_*` specs. Changelog matches, in user words. No glossary term. Nothing to report. (A later segmented control, 267's Game options sheet, is checked against the same SPEC rule under 267.)
Done: 234

Ticket 235:
Read the whole diff. Only the two `--card-colorblind-*` values change (`#4F7BF7`, `#D96800`), comment names v26, spec helper and hex list updated, old hexes asserted absent under app/, and a new example computes WCAG contrast of all six palette colors against `--card-face` (varied input: six colors, fails on the old two). Changelog matches. Glossary Card colors entry still matches SPEC §10 (words blue, orange, magenta kept). Nothing to report. (Whether the TV screen's own stylesheet repeats the palette is checked under 262.)
Done: 235

Ticket 236:
Read the whole diff. One `prefers-reduced-motion: reduce` rule sets `animation: none` on `.animate-shake`; markup untouched; design-system lines updated; `reduce_motion!`/`allow_motion!` moved to `spec/support/system/motion_preference.rb`, one copy. System spec covers both wrong and expired, with motion and without, text and red panel kept. Changelog matches. No glossary term. Nothing to report.
Done: 236

Ticket 237:
Read the whole diff (app/views/players/new.html.erb, two new specs). Fieldset `aria-describedby` names the error or the hint, whichever renders, none otherwise; free radios get `aria-invalid` only with a color error; free labels take the name and colors page's focus classes. Request spec covers the five criteria cases (hint, fresh, lost race, name error, full room). Changelog matches. No glossary term.
- (d) Criterion 6 says "a 2px solid blue-500 outline" and Verification "accept the oklch or rgb form of blue-500"; `spec/system/keyboard_focus/join_swatches_spec.rb:9-11,19` reads only `outlineStyle` and `outlineWidth`, never the colour, so an outline in the wrong colour passes.
Deferred (park) on 237: In `spec/system/keyboard_focus/join_swatches_spec.rb`, also read the focused swatch label's computed `outline-color` and expect blue-500 (as `keyboard_focus/main_screen_link_spec.rb` reads its link's), since the criterion asks for a blue-500 outline and the spec checks only style and width.
Done: 237

Ticket 238:
Read the whole diff (helper, announcer controller, both hook roots, request and system specs). `data-announce-status` on both roots in every state; waiting sentences ("Waiting for more players to join" alone, "N players in the room" counting `game.players`, "Ready, waiting for n more" from `ready_waiting_count`), game-over sentences on both screens, and the controller's start rule (playing after waiting or ended, recorded not written on connect) match Scope and SPEC Announcements. The "unchanged after that player's Play again vote" criterion was superseded on purpose by 239. Tests vary room sizes (2, 3, 4, a bot), scores (0, 5, 12, 27), winner, own win, tie, bot winner, Hide scores; the system spec walks join, votes, start, end, restart and the empty region on open. Changelog matches. No glossary term. Nothing to report.
Done: 238

Ticket 239:
Read the whole diff. `game_over_announcement` returns "Ready, waiting for n more" from `play_again_waiting_count` only once the player's own id is in `start_voters`, else 238's sentence; big screen untouched; controller untouched, as Scope says. Request spec checks 3, 2, 1 left against the visible line, another's vote first, Hide scores, the big screen. Changelog matches. No glossary term.
- (d) Criterion 5 ends "a page opened on game over after voting has its region empty"; `spec/system/announcements_start_end_spec.rb:89-94` opens only the big screen on game over and never reopens the player screen after the vote. The controller's connect records without writing, so the behaviour holds by reading; only the case is unproven. Line 96's comment "Play again votes leave the sentence" is 238's and now wrong.
Deferred (park) on 239: In `spec/system/announcements_start_end_spec.rb`, after the player's own Play again vote reload the player screen and expect the live region empty (the last clause of 239's browser criterion, which no spec checks), and drop the stale line 96 comment "Play again votes leave the sentence; the restart reads the start again".
Done: 239

Ticket 242:
Read the whole app diff, the migration and the new specs. Migration additive, both columns boolean default false not null; `Game#quick_win?` is the one rule (quick, 5 or more, with Win by 2 a lead of `WIN_BY_MARGIN` over every other `players` row), called by `deal_found_set!` on the reloaded finder; `GamesController#create` takes `win_by_two=1` only with `mode=quick`; `restart!` untouched; landing row hidden by `:has()` with `display: none`; last options read leniently; `game_results` copies it; both waiting lines last of the option lines with the aria-hidden mark; How to play line as Scope 8 (reworded later by 253); `win_by_two` on `game_created`, `player_joined` and `game_event_props`. Tests vary scores (5-4, 6-5, 6-4, 7-5, 5-3, 4-2, a bot third, a forfeited third over 0..8 from 250), four big screen sizes and three player sizes. The model spec's "does not end when a penalty opened the lead" example makes no wrong claim, but `spec/helpers/tracking_helper_spec.rb:49-58` (249) does, at 6-5 to 6-4, and expects the room playing, so criterion 4 is covered at HEAD. Follow-ups 249 and 250 already filed. Changelog matches. Glossary Win by 2 matches SPEC Win by 2. Nothing to report.
Done: 242

Ticket 243:
Read the whole diff. `Game::FOUND_SET_TIME = 3` beside an unchanged `RESULT_TIME = 5`; only `Claim#resolve_correct!` moved to it, `lock_out!` keeps `RESULT_TIME` (`app/models/claim.rb:84,101`); `.found-set-flash` 3s opaque to 66.7%; SPEC diagram, `flash_claim_id` row, §10 and §11 all say 3 seconds for a found Set and 5 for a wrong one; design-system's token row, v19 rule, Visual system line, Claim border, Set found panel and the Set found screen line updated. Specs split into the correct case (by submit and by the timer) at `FOUND_SET_TIME` and the wrong and expired cases at `RESULT_TIME`, each asserting the constant's value. The v19 history line was filed as 252. Changelog matches. Glossary Found Set says 3 seconds, as SPEC §2. Nothing to report.
Done: 243

Ticket 244:
Read the whole diff. Two `@theme` tokens (`--color-arrive: #67E8F9`, `--color-arrive-light: #155E75`), the keyframes' fallback and the three class swaps on each board, nothing else; width, offset, extent and timing untouched. No `outline-green` or green `--arrive-outline` left in `app/views` or the stylesheets (searched). SPEC §11 Arrival outline and §8 Big screen say its own colour. Specs read the computed outline at the animation's start: dark player screen (#67E8F9), light big screen at 1280x800 (#155E75, 4px) and light player screen. Criterion 2 (same after a No Set draw) holds by construction: both deals go through `Game#last_dealt` and the specs set that field. Changelog matches. No glossary term. Nothing to report.
Done: 244

Ticket 245:
Read the whole app diff and the spec files' example lists. `Game#forfeit_notice` (playing only, latest `forfeited_at` inside `RESULT_TIME`, read from the clock); `ClearForfeitNoticeJob` enqueued only in `forfeit!`'s playing branch and redrawing with no write; `.forfeit-notice-fade` 5s opaque to 80% with keyframes of its own and no reduced-motion rule; the band's `data-band-panel="forfeited"` branch sits after every other panel and before the idle text; the player screen's `:forfeit_notice` variant is passed only by the idle call, after `:refused`, never to the forfeiter (`notice != player`), and a forfeited viewer's panel carries no sentence (`_status_panel.html.erb:6`); both panels take 191's clock from `forfeited_at`. Tests vary the age (0 to 4.9 s shown, 5 to 600 s nil), two forfeits, ended and waiting rooms, every panel that keeps the place, Hide scores, six window sizes, both themes, reduced motion. The SPEC wording on a forfeited viewer hearing the notice is filed in 252; the duplicated `later` helper in 251. Changelog matches. Glossary Forfeit unchanged by this ticket and still true. Nothing to report.
Done: 245

Ticket 246:
Read the whole of 640b91f (app, routes, migration) and its four spec files against Scope 1-10, the 14 criteria and SPEC Forfeit. (a) nothing missing: `forfeit!` (app/models/game.rb:381-407) does what Scope 2 lists, the four actions and `can_refuse_no_set?` refuse a forfeiter (the three writes re-read `forfeited_at` inside the lock), every No Set count uses `active_players_in_play`, Play again's two counts (game.rb:239, 245) are untouched as Scope 3 asks. (b) no scope creep: nothing outside the listed files, "Must not touch" kept. (c) nothing wrong found. (e) Changelog fine. (f) Forfeit glossary entry matches SPEC.
- (d) Criterion 10 "in every playing state and layout" and criterion 13 "the forfeiter's board has no card-tap form in any state" are checked on idle only (spec/requests/players/forfeit_screen_spec.rb:18-23, 33-42). The No Set state has its own tap branch (`mode: (:tap unless locked || forfeited)` in app/views/players/_controller_status.html.erb) and line 44-51 renders that state for a forfeiter but checks only `data-announce`. The server refuses the tap anyway (`try_claim!`), so a slip would show as a dead tap, not a wrong claim.
- (d) Criterion 11 "in a two-player room the other player's screen goes to game over": spec/system/forfeit/forfeit_spec.rb:57-65 opens only the forfeiter's screen and reads the room's status; no spec opens the other player's.
- Tidy: the rule "fewer than two in play, or no person" is written three times: app/models/game.rb:397, app/helpers/tracking_helper.rb:40 and :48.
Deferred (park) on 246: In spec/requests/players/forfeit_screen_spec.rb, render the player screen in each playing state (idle, a No Set call, someone else claiming, a found Set, the viewer locked out) and expect `#forfeit_button` for a player in play, and for a forfeiter no form posting to `game_claims_path` and no `#set_button`; in spec/system/forfeit/forfeit_spec.rb's two-player example open the other player's screen in a second session and expect its Play again button.
Deferred (park) on 246: Give `Game` one method for "fewer than two players in play, or no person in play" (taking an optional player to leave out) and call it from `Game#forfeit!` (app/models/game.rb:397), `TrackingHelper#end_reason` and `TrackingHelper#game_forfeited_props` (app/helpers/tracking_helper.rb:40, 48), which each spell the rule out today. No behaviour change.
Done: 246

Ticket 247:
Read the whole of a34db03 against Scope 1-5 and SPEC Forfeit, Everyone else's screens. (b) no scope creep: three partials and specs only. (e) Changelog fine. (f) no glossary term changed. The play scoreboards (big screen and player screen) do what Scope 1-3 ask at 1280 and above, and spec/requests/games/forfeited_tag_spec.rb varies the scores and join orders.
- (a) partial, Scope 1 and 2: the game over standings row of a forfeited player is not greyed. Ticket: "A forfeited player's entry ... is greyed as a locked entry is (v9: the dot at 45%, name and score in muted text on a plain entry, secondary on the own entry)" for all three partials; SPEC Forfeit: "greyed with a **Forfeited** tag ... during play and in the game over standings"; docs/design-system.md `players/controller/_standings`: "a forfeited row keeps its rank by score, greyed as a locked entry". app/views/players/controller/_standings.html.erb:9-16 adds the tag and nothing else: the dot, name and score keep their full colours. Read at HEAD, not run.
- (a) partial, Scope 3: the small big screen's Forfeited tag is not sized. Ticket: "the gray Forfeited pill in the Locked pill's place, size and scale ... at 1280, 1920 and the small big screen's 10px uppercase tag". app/assets/tailwind/application.css:417-423 (inside `@media (width < 1280px) or (height < 720px)`) sizes only `[data-big-screen] [data-locked-tag]` (10px, uppercase, padding 1px 6px); app/views/games/_scoreboard.html.erb:23 `data-forfeited-tag` gets no such rule, so below 1280×720 it stays `text-lg` with `px-3 py-1`, taller than the compact row. Read from the CSS, not seen in a browser.
- (d) Neither is tested: forfeited_tag_spec.rb's standings examples check the tag only, and no `spec/system/big_screen_small` spec has a forfeited player (the `rail fit` context adds one for 1280×720 and up only).
Deferred on 247: Finish the Forfeited look ticket 247 asked for in two places. In app/views/players/controller/_standings.html.erb grey a forfeited player's game over row as a locked scoreboard entry is (dot at 45% opacity, name and score in muted text on a plain row, secondary text on the viewer's own row; docs/design-system.md, players/controller/_standings, v27). In app/assets/tailwind/application.css give `[data-big-screen] [data-forfeited-tag]` the small big screen rule `[data-locked-tag]` has (line 417: 10px uppercase, 700, padding 1px 6px), so the pill fits the compact rows below 1280×720. Add a request example for the greyed standings row to spec/requests/games/forfeited_tag_spec.rb and a forfeited player to one small big screen fit spec under spec/system/big_screen_small.
Done: 247

Ticket 248:
Read 33346ce (spec/models/login_spec.rb only) against the ticket: the joined-digest search for "ada" is gone, every `key_digest` must match 64 hex characters and none may hold the email, the email's own digest is still expected. No app code touched. Changelog starts `Behind the scenes:` and says what changed. Nothing to report.
Done: 248

Ticket 249:
Read 2345a2a (app/helpers/tracking_helper.rb, spec/support/deck_end.rb) and the helper spec at HEAD. `end_reason` (tracking_helper.rb:46-55) is the Scope's order: forfeit, else `quick?` with cards left in the deck, else `deck_exhausted`; it no longer reads `winner` or `quick_win?`. The three places a room ends (app/models/game.rb:398, 492, 520) are the only ones, so a First to 5 room that ended with cards left and two in play can only be a quick win. The helper spec drives all nine criteria through the game's own paths, with a win_by_two × five score pairs product at a No Set deal. No rule of how a room ends touched. Changelog starts `Behind the scenes:` and is right. The SPEC Win by 2 Telemetry wording and the played-on-after-forfeit quick win example are already parked. Nothing to report.
Done: 249

Ticket 250:
68bfe97 changes spec/models/win_by_two_spec.rb only (read at HEAD): the three examples the Scope lists are there, each forfeit through `Game#forfeit!` (a forfeited third player's score swept 0 to 8 in `#quick_win?`, plays on at 6 against a forfeited 5 and ends at 7, the finder forfeiting during their own showing). No app code touched. Changelog starts `Behind the scenes:` and is right. Nothing to report.
Done: 250

Ticket 253:
Read the whole of f2bb49f. The three strings are exactly the ticket's (how_to_play.html.erb:158, players/controller/_forfeited.html.erb, players/new.html.erb:73), the confirm's sentence keeps its full stop, and each spec compares the new text (the Forfeited line by exact text, "quick game" expected gone). SPEC Win by 2 (line 1038), Forfeit (1091) and Join page (824) quote the new wording. No other string, class or layout changed. Changelog names two of the three changes; the dropped full stop is too small to need a word. The scores-shown `include` check is already parked. Nothing to report.
Done: 253

Ticket 254:
Read 4f64ba3: spec/support/system/window.rb only, `resize` re-reads the viewport until it is the target (10 s limit, raising past it). No retry, no skipped or loosened assertion, no app code. Changelog starts `Behind the scenes:` and is right. The 50 ms sleep and the comment are already parked. Nothing to report.
Done: 254

Ticket 256:
Read the whole of b6513fc. One user-visible change, recorded as `Decided for you` in the ticket: with three option lines the big screen's scan line is 20px on windows 1280px wide and up, 720 to 899px tall (app/assets/tailwind/application.css, the rule moved from the under-800px block to the under-900px one), with the design-system figures corrected; it is the code the failing spec tests, so inside Scope. The rest is spec infrastructure: `resize` emulates widths under 500px and pads only once the window and viewport agree; the portrait top row spec now checks three names at the real 375px ("Ada" whole, two long names cut) where it checked one at macOS's 500px, which is a truer assertion, not a loosened one; a new example sweeps three hosts at four windows. Changelog says the visible change in user words. Nothing to report.
Done: 256

Ticket 258:
Read the whole of 18592c8 (CSS, spec/support/system/play_area_fit.rb, five new spec files). The CSS is the Scope's: two option lines take the 20px scan line under 900px tall; from 900px tall the narrower windows take the 1280×800 hero text sizes in a room with an option line (under 1680px wide to 1079px tall, under 1440px from 1080px, under 1680px with three lines), the marks at 18px; landscape phones with three lines save their room in margins and line heights, no text smaller. Every new rule is keyed on `[data-option-lines]`, so a room with none takes none, and 1920×1080 is outside every query (waiting_option_lines_sizes_spec.rb checks both). The wider scope and the smaller text are recorded as `Decided for you`. SPEC §8 Big screen, Fit (line 775) says the fit holds "with any of the option lines on, up to all three, and with the address players really open". Tests sweep every height at four widths with both addresses for one, two (three pairs) and three lines, and the small windows with three. Changelog fine. Criterion 2's "on CI's Linux" cannot be checked from here. Nothing to report.
Done: 258

Ticket 260:
Read the whole of a7233bc. The gate is the Scope's: `ApplicationController#open_to_old_browsers?` is false, true only in `TvsController` and `ClocksController` (tvs_spec.rb checks an old TV, an old desktop Chrome and a current one on `/tv`, `/tv/:code`, `/clock`, `/` and `/games/:code`). The `card_colors` cookie is written in one place (`RenewsDisplayCookies#choose_display_preference`), the settings menu's request unchanged in behaviour. Code stripped and upcased; blank, spaces and unknown codes each tested with both colors; cookie left alone with no code, no choice, an unknown choice and an array. `/tv/NOPE` shows the message once. Layout has no Tailwind, importmap, Turbo, Stimulus or telemetry. The "No one yet" row is the big screen's own (`games/_scoreboard.html.erb:35`), not an addition. The banned features spec has an example per item and the passes the ticket names. Changelog fine. GLOSSARY TV screen matches SPEC at HEAD. Nothing to report.
Done: 260
Stopped: the week's pace, all models at 88%, the week 88% gone

