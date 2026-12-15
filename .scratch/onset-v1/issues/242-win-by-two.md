# 242: Win by two points in first-to-5 games

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

On a "first to 5" game, add the option that a win must be by at least 2 points. Meaning if 2 players are drawing at 4-4, to win a player would need to score two points and win 6-4. And if they draw again at 5-5, the same applies again.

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
