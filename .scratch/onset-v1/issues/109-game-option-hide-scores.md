# 109: Game option: hide scores until the game ends

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Game options
Model:
Effort:
Changelog: A new "Hide scores until the end" option when starting a game keeps every score off the screens until the game ends.

## Request

Game options: hide scores.

Settled with the owner: while playing, only the points are hidden. The scoreboards still list each player with their color. The scores are revealed when the game ends, in the final standings as today.

## Spec references

- SPEC §4 Data Model, `Game` (`hide_scores`, `scores_visible?`)
- SPEC §5 Routes, `POST /games` (`hide_scores=1`)
- SPEC §8 Landing (the "Hide scores until the end" checkbox)
- SPEC §8 Big screen (Scoreboard, Waiting, the Correct and Wrong panels)
- SPEC §8 Player screen (Waiting, Scoreboard, Locked out, Found-set banner)
- SPEC Hide scores (the whole section)
- SPEC §17 Custom events (`hide_scores` on every event that carries `mode`; Game state events come from one player screen, the reporter)
- GLOSSARY.md, Hide scores
- DESIGN v13: Components > Hide scores checkbox, Hidden score, Scores hidden note, Hide scores line, games/_scoreboard, games/_announcement, players/controller/_header, _scoreboard, _status_panel, _found_banner; Shared: Rules added in v13; Screens > Landing, Big screen, Player screen (Waiting and during play). Boards `hide-landing-d-dark`, `hide-landing-p-light`, `hide-big-waiting-light`, `hide-big-correct-dark`, `hide-waiting-p8-dark`, `hide-play-p8-light`, `hide-play-l-dark-found`, `hide-play-c-light`

## Scope

- One additive migration: `games.hide_scores`, boolean, default `false`, not null, no backfill. `Game#scores_visible?` is true when the option is off or the room has ended. Play again keeps the option
- `GamesController#create` reads `hide_scores=1` (anything else or none is off). The landing form (`lobbies/new`) gets the checkbox between the mode toggle and Start a game, as DESIGN v13 draws it on desktop and phone
- Every view that shows points asks `scores_visible?` and renders the hidden-score mark (an inline eye-off SVG, accessible name "Score hidden") in the same slot and the number's size, and never renders the number, a score-based order or a `penalized` sign while hidden:
  - the big screen's rail (`games/_scoreboard`), waiting and playing, in join order while hidden
  - the player screen's play scoreboard (`players/controller/_scoreboard`) in join order while hidden, and the header's score on Waiting (`players/controller/_header`, and the header spans in `players/_controller_status`)
  - the "+1" of the found-set banner (`_found_banner`) and the big screen's Correct panel, the "−1" of the big screen's Wrong and Time's up panels (`games/_announcement`) and the locked-out panel (`players/controller/_status_panel`), which keep their words and leave the number's space empty as DESIGN v13 draws
  - the final standings, the podium and the Game over header show points as in every room once the room has ended
- The "Scores hidden" note on both scoreboards and the waiting line "Scores are hidden until the game ends" on the big screen's waiting hero and the player screen's Waiting, in the places and sizes DESIGN v13 draws. The big screen's waiting hero steps its text lines after the code to 16px on a 22px line only in a room with an option line; a room without one keeps the built hero
- The telemetry reporter flag (`TrackingHelper#game_events_tag`) is the first non-bot player in join order while scores are hidden, and the top of the standings once the room has ended. Today it is a boolean on the score leader, which would give the lead away in the page source
- `hide_scores` joins the properties of `game_created`, `player_joined`, `game_started`, `game_restarted` and `game_finished`
- Does not touch: the lockout length, the claim and No Set rules, deck count (`cards left`), `stream_version`, the settings menu, SET!, the pill slot or the board's size and place

## Acceptance criteria

- `games.hide_scores` exists, boolean, default false, not null; `POST /games` with `hide_scores=1` creates a Hide scores room, and any other value or none creates one with it off; the option holds across Play again
- `Game#scores_visible?` is true with the option off in any status, and with it on only when the room has `ended`
- In a Hide scores room that is waiting or playing, every page and broadcast for the big screen and each player screen contains no points number, no score-based order and no `−1`/`+1` of a claim, not in text, an attribute, an accessible name or a hidden element; scoreboards list every player in join order, each score replaced by the hidden-score mark with the accessible name "Score hidden"
- The same room once ended shows every score and the score order, the standings, podium and winner line as in any other room
- The Correct, Wrong, Time's up and locked-out panels and the found-set banner read the same words without a number, in the layout DESIGN v13 draws; a claiming player's row is still solid yellow and a locked player still shows the Locked tag with the lockout's usual length
- The telemetry reporter flag in a hidden room is the first non-bot player by join order and does not change as scores change; once the room has ended it is the top of the standings
- The landing checkbox reads "Hide scores until the end", is unchecked by default, has the focus, checked and unchecked looks of DESIGN v13 in both themes, and the form works with no JavaScript
- The note "Scores hidden" shows on the big screen's rail (waiting and playing) and the player screen's play scoreboard, and "Scores are hidden until the game ends" on the big screen's waiting hero and the player screen's Waiting, all inside the no-scroll and Fit rules at the windows DESIGN v13 names: nothing moves SET!, the pill slot or the board, and no screen scrolls
- A room with the option off renders exactly as before, including the waiting hero's text sizes
- The five events named in Scope carry `hide_scores`

## Verification

`bin/test-all && bundle exec standardrb`

Write first: model specs for `scores_visible?` and the default (with Play again); a request spec for `POST /games` and for the page source of both screens in a hidden, waiting, playing and ended room (no score digit, no `penalized` sign, the reporter flag by join order); view or system specs for the join-order scoreboard, the note, the waiting lines, the Correct, Wrong and locked-out panels, and the landing checkbox; a telemetry spec for the property on the five events; a system spec at 1280×800 for the waiting hero's fit with 8 players and the option line and for a room with none.

## Out of scope

- Deck levels (ticket 110): its checkbox, its second hero line, its `deck_levels` property and its column. Keep room for its second checkbox row and second option line as DESIGN v13 does
- A per-player or settings-menu way to turn the option on or off, and any way to change it after the room is created
- Hiding anything but points: the lockout's length, who is claiming, who is locked out and the cards left stay
- A rule of its own for First to 5, or a new telemetry event
- Redrawing the claiming boards, the Locked out boards or any built screen on the canvas

## Comments

Decided: the option is chosen when the room is created, beside the standard or quick Game mode choice, and holds for the room, because Game mode is the room's one game option today and is chosen there. Instead of: a per-screen setting in the settings menu.

Design gap settled: the gap SPEC had (no hide-scores option, and no sentence on what a hidden score looks like) is closed by commit b53818e, SPEC §4 Game, §5 Routes, §8 Landing, §8 Big screen, §8 Player screen and the Hide scores section, under gates 1 and 5. The brief writer of 20261202-104-105 judged SPEC covers it, and it does: what hides, when, the order, the options and the words are all in SPEC, and the placeholder's form, where the notes sit and the checkbox's look are the design pass's. Each question the gap paragraph put is answered by a Decided line below.

Decided: the option is one checkbox on the landing, "Hide scores until the end", unchecked by default, in the same form as the mode toggle (SPEC §8 Landing, §5 `POST /games` `hide_scores=1`), because a plain on and off needs no toggle styling of its own and the words say what it does. Instead of: a second two-option toggle.

Decided: every points number hides while the game runs: the scoreboard scores on both screens, the player screen's header score on Waiting, and the "+1" and "−1" of the found-set banner, the big screen's Correct and Wrong panels and the locked-out panel, which keep their words (SPEC Hide scores, What hides), because a "+1" or "−1" would let players count the scores back. Instead of: hiding the scoreboards' totals only.

Decided: scoreboards run in join order while scores are hidden and in score order once the game ends (SPEC Hide scores, The order; §8 Big screen Scoreboard, §8 Player screen Scoreboard), because score order alone would show who leads and the final standings are the reveal. Instead of: keeping score order.

Decided: the option works with both modes, and First to 5 still ends at 5 points (SPEC Hide scores, The choice), because the choice is independent and the final standings still reveal. Instead of: Standard only.

Decided: players are told in two places, "Scores are hidden until the game ends" on the big screen's waiting hero and the player screen's Waiting, and a short "Scores hidden" note on each scoreboard while the game runs (SPEC Hide scores, Telling the players), because a placeholder alone would look broken to anyone who missed the checkbox. Instead of: the placeholder with no words.

Decided: points show only when `Game#scores_visible?` holds (option off, or the room has ended), so Waiting also shows the placeholder, and the server never renders a hidden number, order or `penalized` sign into the page, not even hidden by CSS (SPEC Hide scores, When points show, Never in the page), because the page source would otherwise give every score away. Instead of: hiding with CSS.

Decided: the lockout's length stays 3 or 15 seconds by the same rule, so a watcher can tell from how long a Locked tag lasts that a player had a point to lose (SPEC Hide scores, What stays), because the lockout is a game rule that holds in every room and the owner settled that only the points hide. Instead of: one lockout length in Hide scores rooms.

Decided: the schema change is additive: `games.hide_scores`, boolean, default `false`, not null, one migration with no backfill, so rooms from before have it off (SPEC §4 Game). Instead of: a third `mode` value, which would exclude First to 5.

Decided: no event of its own: `hide_scores` joins the properties of every telemetry event that carries `mode` (SPEC §17 Custom events), because the option is part of creating the room, not a tap of its own. Instead of: a separate `hide_scores_chosen` event.

Decided: a "Hide scores" entry in GLOSSARY.md, because the spec adds the term. The placeholder's form, where the notes sit and the checkbox's look are the design pass's.

Decided: 110 (deck levels) is another game option on the same landing form with its own column, so the two do not conflict, and each adds its checkbox beside the toggle. Instead of: one ticket for both options.

Decided: held for the next design round, over the 6-board round (brief 20261202-104-105 took 104 and 105 first, in number order, and its six boards are full), because this ticket alone needs more than six boards: the landing's checkbox on phone and desktop, the big screen waiting, playing and Correct and Wrong states, the player screen's Waiting, scoreboard and found-set banner in three layouts. It is briefed in the next round, which touches the big screen and player screen states 104 and 105 just drew. Instead of: a brief of more than six boards.

Design held released: the return of brief 20261202-104-105 landed (design-entry 104, 105: v12, commit 2b280d7), so the `Design held:` line is gone and the next design round can take this ticket.

Still waits for the design pass: DESIGN commits checked since the ticket was filed (2a670f5): 6f354cb (design-brief 104, 105: v11) and 2b280d7 (design-entry 104, 105: v12). Neither covers hide scores: that brief said to draw no placeholder and no "Scores hidden" note, and v12 has no entry for either. Gate 2 fails, so the ticket stays `needs-triage` until a design entry covers it. The brief must draw the landing's checkbox, the placeholder for a hidden score on the big screen rail and the player screen's scoreboard and header, the "Scores hidden" note and the waiting line, against v12's boards for 104 and 105.

Decided: briefed alone in brief 20261203-109 with 8 boards (landing desktop and phone, big screen waiting and playing, player screen Waiting, and play in portrait, landscape and computer), because a ticket alone over 6 boards still goes alone and 110 would add more than 6 of its own; 110 is held on that brief. Instead of: trimming 109 to 6 boards, or drawing 109 and 110 in one brief.

Decided: no existing board is redrawn, and the built screens are the code's truth for the parts this ticket does not touch (the big screen's rail and hero fit from tickets 67, 71, 72, 73, the locked entry from 76, 91, claiming from 104, 105, lockout from 106, card grid from 107, deck end from 108), because the brief adds new states of the landing, the big screen and the player screen beside their boards, and what changed since overlaps nothing it draws. The `claim-*` boards are `exploring` in the handoff doc and stay untouched, so nobody is asked. Instead of: redrawing the built boards first.

Decided: design entry 109 (v13) changes one existing rule, the big screen waiting hero's text sizes at 1280×800 and shorter windows (20px on 28px for the rules line alone becomes 16px on 22px for the rules line and each option line, in a room with an option line only; Screens > Big screen, Shared: Rules added in v13), because the brief asked the design pass to find the Hide scores line room in the hero's arithmetic and "a shorter hero text step" was one of the ways it named; the hero's height, room code, QR, pills and Start game are unchanged, and a room without an option line keeps the built hero. Instead of: a smaller room code or a one-line note under the QR.

Decided: the design question on the waiting hero is answered: the rules line steps from 20px to 16px only in a room with an option line, as v13 draws it, and SPEC §8 Big screen, Waiting says so, with the DESIGN Open question marked answered, because it is the smaller change and rooms without a game option keep today's hero exactly. Instead of: 16px in every room on windows under 820px tall.

Decided: SPEC now says the "Scores hidden" note shows on the big screen's rail while waiting as well as playing, and not on the player screen's Waiting (it has no scoreboard), because v13 draws it so and the waiting rail is a scoreboard of placeholders (SPEC Hide scores, Telling the players). Instead of: the note while playing only.

Decided: the telemetry reporter flag (`TrackingHelper#game_events_tag`, today true for the score leader) is the first non-bot player in join order while scores are hidden, and the top of the standings once the room has ended, and SPEC §17 and Hide scores, Never in the page, say so, because a flag on the leader in the page source would give away who leads, and the search of the code for places that render a score-derived value found it as the one beyond the views. Instead of: leaving the reporter by standings, or dropping the flag.

Decided: `hide_scores` joins the properties of the five events that carry `mode` today (`game_created`, `player_joined`, `game_started`, `game_restarted`, `game_finished`) and `deck_levels` is added by 110 alone, because 110 is a separate option with its own column. Instead of: adding `deck_levels` here.

Decided: the check lives in one place, `Game#scores_visible?`, and request specs read the page source of each screen in each hidden state, because the spec says never in the page and a forgotten view would show a score. Instead of: a view helper per partial.

Decided: one ticket, not a split, because the migration, the one query and the views all share the one `scores_visible?` check and the design is drawn as one, and a half-built option would show scores in a Hide scores room. Instead of: a ticket for the data and one for the screens.

Decided: the big screen rail's "Scores hidden" note is an absolutely placed first item of the rail's list (over the "Players" heading's line), because the heading sits outside the broadcast target and the note must vanish when the room ends. Instead of: a note in the heading, which no broadcast replaces.

Decided: `Game#scoreboard_players` (join order while hidden, standings otherwise) is the one list both scoreboards and the telemetry reporter flag read, next to `scores_visible?`. Instead of: each view choosing its own order.

Decided: the migration `games.hide_scores` (boolean, default false, not null) is additive and as the ticket names it, with no backfill.

Deferred: Behind the scenes: SPEC §4 Data Model, `Game` Methods lists `scores_visible?`, `deck_level` and `deck_count_visible?` but not `Game#scoreboard_players` (join order while scores are hidden, standings otherwise; the one list both scoreboards and the telemetry reporter flag read, 109) or `Game#broadcast_picks` (redraws the big screen's `#board` and every other player's `#controller_status` when the current claim's picks change, 104); add both to that list, and check the rest of the `Game` methods the range added against it. Filed as 122.

Decided: the SPEC §4 methods list is left to a follow-up, because the quick review found the two methods missing after the builds closed and a review changes no spec. Instead of: editing SPEC in the review's commit.
