# 242: Win by two points in first-to-5 games

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Game options
Model:
Effort:
Changelog: A First to 5 game can now need a 2-point lead to win, with a Win by 2 points option on the landing page.

## Request

On a "first to 5" game, add the option that a win must be by at least 2 points. Meaning if 2 players are drawing at 4-4, to win a player would need to score two points and win 6-4. And if they draw again at 5-5, the same applies again.

## Spec references

- SPEC Win by 2 (the whole section)
- SPEC `## Shared: 2. Game Rules` > Round flow, item 6 Game end
- SPEC `## Shared: 4. Data Model` > `Game` (`win_by_two`, `quick_win?(player)`, `WIN_BY_MARGIN`) and Account tables (`game_results.win_by_two`)
- SPEC `## Shared: 5. Routes`: `GET /` and `POST /games` (`win_by_two=1`, taken only with `mode=quick`)
- SPEC `## Shared: 6. Round State Machine` > Key invariants (the room ends at the deal that ends the winning Set's showing, `Game#quick_win?`)
- SPEC `## Shared: 17. Telemetry` > Custom events (`win_by_two` on `game_created` and every event that carries `mode`; `game_finished`'s `end_reason` `quick_win` from `Game#quick_win?`)
- SPEC 8. Landing (the Win by 2 points checkbox; a logged-in player's last choices), 8. Big screen (Waiting) and 8. Player screen (state 1 Waiting)
- SPEC Accounts > Last game options (Win by 2 as the room has it, off after a Standard room)
- SPEC Hide scores > The choice (a Hide scores room keeps the rule, the lead unseen) and Forfeit (a forfeiter's frozen score counts in the lead)
- GLOSSARY.md, Win by 2
- DESIGN v28: Shared: Rules added in v28; Components > Win by 2 checkbox, Win by 2 line (and Hide scores checkbox, Hide scores line, which they copy); Screens > Landing, Big screen, Player screen Waiting (the Win by 2 bullets). Boards `win-landing-d-light`, `win-landing-p-dark`, `win-big-wait720-dark`, `win-wait-p8-light`

## Scope

1. **Migration**: one additive migration, `games.win_by_two` and `game_results.win_by_two`, each boolean, default `false`, not null, no backfill
2. **The rule**: `Game::WIN_BY_MARGIN = 2` beside `QUICK_WIN_SCORE`, and `Game#quick_win?(player)`: the room is `quick`, the player has `QUICK_WIN_SCORE` or more and, with `win_by_two`, at least `WIN_BY_MARGIN` more than every other player in the room (bots and forfeited players included, every row of `players`). It is the one place the rule lives: `Game#deal_found_set!`'s `ended` (`app/models/game.rb`, today `quick? && claim.player.reload.score >= QUICK_WIN_SCORE`) calls it on the reloaded finder, and `TrackingHelper#end_reason` (`app/helpers/tracking_helper.rb`, today a second inline 5-point check on `standings.first`) calls it on the sole leader (`game.winner`, nil on a tie, so a tie is never `quick_win`). If 246 has built its `forfeit` branch by then, that branch stays first. The search for the 5-point check found only these two sites and the landing's "First to 5" label
3. **Creating a room**: `GamesController#create` sets `win_by_two` only when `params[:win_by_two] == "1"` and the mode is `quick`; anything else is off. Play again keeps it (`restart!` leaves the column alone, as for `hide_scores`)
4. **Landing** (`app/views/lobbies/new.html.erb`): the "Win by 2 points" checkbox, the v13 checkbox look unchanged (Components > Win by 2 checkbox), directly under the mode toggle with no gap, then the form's gap before A bot, on desktop and phone. It shows only while the First to 5 radio is checked, by a CSS `:has()` with no JS, and is absent (`display: none`, out of the tab order) with Standard. A logged-in User's last options check it when their last room had it
5. **Last game options** (`app/models/user.rb`): `DEFAULT_GAME_OPTIONS` and the reader gain `win_by_two`, read leniently (`stored["win_by_two"] == true`, so a stored hash without the key reads off); the writer stores the room's `win_by_two`, so it is off after a Standard room
6. **Stats** (`app/models/game_result.rb`): each row copies the room's `win_by_two`
7. **Waiting lines**: "First to 5, and a win needs a 2-point lead" with the double chevron-up mark (`M6 12l6-6 6 6` and `M6 19l6-6 6 6`, 24 grid, `currentColor`, round caps, `aria-hidden`), last after the Hide scores and Deck levels lines, only in a Win by 2 room: the big screen's waiting hero (`games/_board`, 16px on 22px semibold, 18px mark, 2.5 stroke; it counts in `option_lines`) and the player screen's Waiting (`players/_controller_status`, 13px on 18px portrait, 12px on 16px landscape, 16px on 22px computer, a 14px mark with a 2.75 stroke). Three lines take DESIGN v28's compact steps, and only then: big screen under 800px tall the scan line 20px on 24px, the code 52px, the rules line 6px and each option line 4px from the line above; at 1280×800 only the option lines' 4px; portrait Waiting the lines 2px apart, the first 4px under "You're in", the body gap 10px, the roster's scroll box giving up the rest. One mark partial if both screens draw it
8. **How to play** (`app/views/lobbies/how_to_play.html.erb`): the end-of-game line reads "The game ends when the deck runs out, or when someone reaches 5 points in a quick game (with Win by 2, 5 points and a 2-point lead). Most points wins."
9. **Telemetry**: `win_by_two` joins every event that carries `mode` today (`game_created` in `GamesController`, `player_joined` in `PlayersController`, and `TrackingHelper#game_event_props`), beside `hide_scores` and `deck_levels`
10. Does not touch: the claim, No Set and lockout rules, the found Set's showing and deal timing, Hide scores and Deck levels, the bots' play, the settings menu, the scoreboards and game over screens, `stream_version`, the announcements of 232 and 238, SET!, the pill slot and the board

## Acceptance criteria

1. `games.win_by_two` and `game_results.win_by_two` exist, boolean, default false, not null
2. `POST /games` with `mode=quick&win_by_two=1` creates a Win by 2 room; `win_by_two=1` with Standard, or any other value or none, creates one with it off; Play again keeps it; it mixes with Hide scores, Deck levels and a bot
3. `Game#quick_win?`: false in a Standard room at any score; in First to 5 without Win by 2 true at 5 whatever the others have; with Win by 2 false at 5-4 and 6-5, true at 6-4, 7-5 and 5-3, false at 6-5 when a third player (a bot, or a forfeited player once 246 is built) has 5, and false below 5 whatever the lead
4. A Win by 2 room at 4-4 plays on after the finder's correct Set takes them to 5-4, and ends at the deal after the Set that makes 6-4; at 5-5 it ends at 7-5. A lead opened by the runner-up's wrong claim or time's up does not end the room until the leader's next correct Set's deal. The deck running out still ends it, a tie included
5. A First to 5 room without Win by 2 ends at 5 as before
6. `game_finished`'s `end_reason` is `quick_win` when the sole leader meets `quick_win?` and `deck_exhausted` otherwise, so a Win by 2 room the deck ends at 6-5 reports `deck_exhausted`
7. The landing shows "Win by 2 points" unchecked under the toggle only while First to 5 is selected, with no JS (a rack test can submit it), in both themes with the v13 checkbox's focus, checked and unchecked looks; with Standard it is not shown and nothing else on the form moves. A logged-in User whose last room was First to 5 with Win by 2 gets First to 5 and the box checked; after a Standard room, unchecked; a stored hash without `win_by_two` reads off
8. The big screen's waiting hero and the player screen's Waiting say "First to 5, and a win needs a 2-point lead" with the decorative mark, after the other option lines, in a Win by 2 room only; a room without it renders as before
9. Fit, with 8 players, long names and all three option lines: the big screen hero at 1280×720, 1280×800, 1366×768 and 1920×1080 keeps the text column within the QR column and nothing scrolls; the player screen's Waiting at 375×667 portrait, 667×375 landscape and 1024×640 does not scroll, and SET!, the pill slot and the board never move. A room with one or two option lines keeps its built sizes
10. The landing phone at 375×667: with Standard, Start a game and its sub-line stay on the first screen as before; with First to 5 and Win by 2 they may fall below it (DESIGN v28), and the desktop landing at 1280×860 does not scroll
11. How to play's end-of-game line reads as Scope item 8
12. `game_created`, `player_joined` and the events built by `game_event_props` carry `win_by_two`; each `game_results` row copies it

## Verification

`bin/test-all && bundle exec standardrb`

Write first: model specs for `Game#quick_win?` at each case of criterion 3 and for `deal_found_set!` ending or not at 5-4, 6-4, 5-5 and 7-5 and after a penalty opens a lead (criterion 4); a request spec for `POST /games` (criterion 2); `spec/helpers/tracking_helper_spec.rb` for `end_reason` and the property (criteria 6 and 12); `spec/models/user_spec.rb` for the last options with and without the key; `spec/models/game_result_spec.rb` for the column; a request or system spec for the landing checkbox and its `:has()` show and hide; system specs for the waiting lines and the three-line fit beside `spec/system/big_screen_fit/waiting_deck_levels_spec.rb` and `spec/system/waiting_invite/deck_levels_spec.rb`, as new files so none passes 8 s. Put a helper two spec files use in `spec/support/`.

## Out of scope

- A cap on points, a margin other than 2, or Win by 2 in Standard rooms
- Ending the room at a wrong claim or time's up that opens a lead
- Anything shown during play about the rule: a band panel, a sentence, a scoreboard mark or a "needs 2 more" hint
- A way to change the option after the room is created, or in the settings menu
- Tightening the landing's spacing so Start a game stays on the phone's first screen with First to 5
- A new telemetry event, or a stats split by Win by 2
- Redrawing any built screen on the canvas

## Comments

Decided: Kind visual, because the landing's Win by 2 checkbox, shown only while First to 5 is selected, and a third option line in the big screen's waiting hero (with its Fit rules) and on the player screen's Waiting are layouts DESIGN does not have. Instead of: behavioural.

Decided: Win by 2 is a per-room option of First to 5 alone (SPEC Win by 2), a landing checkbox "Win by 2 points" shown only while First to 5 is selected, by a CSS `:has()` with no JS, and ignored by the server with Standard, because the request asks for an option on First to 5 games and the landing form has no JS. Instead of: changing every First to 5 game, or a checkbox that also shows with Standard and means nothing there.

Decided: the lead is 2 points over every other player in the room, bots and forfeited players included, so with three or more players it is over the runner-up, because a forfeiter's frozen score stays in the standings and may still win (SPEC Forfeit). Instead of: a lead over the players still in play only.

Decided: the win is checked only at the deal that ends a correct Set's showing, as First to 5 is today, so a lead opened by the runner-up's wrong claim or time's up waits for the leader's next correct Set, because the request says the winner must score the points and the room then still ends only in a deal's or a forfeit's update (SPEC §6 Key invariants). Instead of: also ending the game at a penalty that opens a 2-point lead.

Decided: no cap on points; the deck running out ends the game as now, a tie included, because the request repeats the rule at 5-5 with no limit and the deck already bounds the game. Instead of: a cap such as first to 7 wins outright.

Decided: an additive migration, one for the ticket, adding `games.win_by_two` (boolean, default false, not null) and `game_results.win_by_two` (boolean, default false, not null); `users.last_game_options` gains a `win_by_two` key with no migration, read leniently as off when missing, because Hide scores and Deck levels are stored the same way and the stats rows keep every option as a column. Instead of: no column on `game_results`.

Decided: both waiting screens say "First to 5, and a win needs a 2-point lead", after the Hide scores and Deck levels lines, and How to play's end-of-game line adds the rule; nothing extra during play, because players would otherwise wonder why 5-4 did not end the game, as the other options are told the same way. Instead of: no line, or a mark on the scoreboard during play.

Decided: the last game options keep the room's Win by 2, so it is off after a Standard room, because SPEC Last game options keeps the options of the last room started. Instead of: keeping the checkbox's own state across a Standard room.

Decided: `Game#quick_win?(player)` and `Game::WIN_BY_MARGIN` (2) hold the rule in one place, read by the found Set's deal and by telemetry's `end_reason`, because the tracking helper today repeats the 5-point check and would report `quick_win` for a Win by 2 game the deck ended at 6-5. Instead of: a second inline check in each.

Decided: `win_by_two` rides the telemetry events that carry `mode`, with no event of its own, as `hide_scores` and `deck_levels` do. Instead of: a `win_by_two` event.

Waits for the design pass: no DESIGN changelog entry after this ticket covers Win by 2 (checked through a2144b5, design-entry 241: v27). Missing: the landing's Win by 2 checkbox by the First to 5 toggle, shown only with First to 5, on phones and desktops; the Win by 2 line on the big screen's waiting hero, a room carrying up to three option lines within its Fit; the same line on the player screen's Waiting within its no-scroll rules.

Decided: brief 20261215-242-244 draws four new boards (landing desktop and phone, big screen waiting at 1280×720, player Waiting portrait) and leaves the built boards they start from as they are: `lvl-landing-d-light` and `lvl-landing-p-dark` (ticket 194, built since by 219's tap feedback and 228's corrected phone height), `cog-big-wait720-dark` and `deck-big-waiting-light` (tickets 110 and 215), `top-wait-p8-dark` and `roster-wait-*` (tickets 212 to 218 and 214), because what changed since sits in parts this ticket does not touch (pressed and pending looks, measured heights, the settings button, the roster), and the brief says the code is the truth for those parts. Instead of: redrawing those boards from the code first.

Decided: DESIGN v28 amends v20's rule "Start a game and its sub-line stay on the first screen" on the 375×667 landing phone: with First to 5 picked the sub-line, and logged in also Start a game, may fall below it (guest Start a game ends at 661, sub-line 693; logged in 705 and 737); with Standard the rule stands, because the brief asked the design pass where the 44px Win by 2 row's height goes and the row only shows with First to 5. Instead of: tightening the landing's spacing for every room to keep Start a game on the first screen.

Decided: DESIGN v28 retires v14's "A third line on any Waiting screen would not fit", because since v23 the roster scrolls inside itself and gives up the third line's height (portrait about 4.5 rows at 375×667), so no Waiting screen scrolls. Instead of: a compact layout for three lines on the player screen.

Design pass done: DESIGN v28 (994953e, design-entry 242, 244), committed after this ticket was filed, covers the landing row, both waiting lines and the three-line fit; no Design proposes, conflicts or question for this ticket. Gate 5: SPEC Win by 2 (62f3e51) checked against the undeployed SPEC commits since deploy-20261214-0046 and the open tickets' requests; Forfeit (246, 247) and the announcements (232, 238) sit beside it with no conflict.

Decided: one ticket, no split, because ticket 110 (Deck levels) built the same shape of option, migration, landing checkbox, waiting lines and fit, in one session. Instead of: splitting the rule from the landing and waiting screens.

Decided: `TrackingHelper#end_reason` asks `Game#quick_win?` of `game.winner`, the sole leader, nil on a tie, so a tie is never `quick_win`, and 246's `forfeit` branch, when built, stays checked first, because SPEC §17 defines `quick_win` as the sole leader meeting `quick_win?` and 246's brief puts `forfeit` first. Instead of: `standings.first`, which picks one of tied leaders.

Decided: no `Blocked by: 246`, because `quick_win?` counts every row of `players`, forfeited or not, and needs nothing 246 builds; whichever builds second keeps the other's branch in `end_reason`. Instead of: waiting for the forfeit build.

Decided: Priority normal and Feature Game options, because it is the owner's request for a new room option, the same feature as Hide scores and Deck levels (109, 110). Instead of: high, or a feature of its own.

Decided: additive migration `20261215120000_add_win_by_two_to_games_and_game_results`: `games.win_by_two` (boolean, default false, null false) holds the room option and `game_results.win_by_two` (same type) copies it so the stats row keeps which rule the game ran under, as the ticket's spec references name both.

Decided: the landing Win by 2 row shows only with First to 5 by CSS `:has()` on the checked mode radio plus a `data-win-by-two-row` attribute in application.css, no JS, so it follows the toggle with no flash and the server still ignores `win_by_two` unless the mode is quick.

Decided: the player Waiting lines count 1, 2 or 3 option lines and step the portrait body gap 14, 12 or 10px with the first line 4px under "You're in" and each next 2px under the one before; the big screen's three-line compact steps (4px line gaps, 20px scan, 52px code, 6px rules gap) apply on 1280px-wide windows 720 to 899px tall via `data-option-lines="3"`.

Deferred: game_finished's end_reason should say what ended the room, not read the final scores: in a Win by 2 room standing at 6-4 after a wrong claim (which ends nothing), a deck that then runs out at a No Set deal or another player's Set reports `quick_win` instead of `deck_exhausted` (app/helpers/tracking_helper.rb, end_reason). Report `quick_win` only when the deal after a found Set ended the room by `Game#quick_win?`, align SPEC §17's `quick_win` definition with SPEC Win by 2, and test every end path for real, not with a status set by hand: a quick win, a deck end with and without Win by 2, a forfeit end, and a deck end after a forfeit (spec/helpers/tracking_helper_spec.rb sets `ended` by hand today). Filed as 249.

Deferred: Test `Game#quick_win?` with a forfeited third player, as acceptance criterion 3 asks ("false at 6-5 when a third player (a bot, or a forfeited player once 246 is built) has 5"): spec/models/win_by_two_spec.rb covers the bot only, and no spec combines a forfeit with Win by 2. Filed as 250.

Deferred (park): Have the places that copy a room's four options read `Game#options` (`app/models/game.rb`) instead of spelling out `mode`, `hide_scores`, `deck_levels` and `win_by_two` one by one: the `game_created` props in `app/controllers/concerns/creates_rooms.rb`, the `player_joined` props in `app/controllers/players_controller.rb`, `game_event_props` in `app/helpers/tracking_helper.rb`, `GameResult`'s row in `app/models/game_result.rb` and `User#remember_game_options!` in `app/models/user.rb`, with the same event properties and stored values as now, so the next option is added in one place. Parked in docs/tidy-backlog.md.
