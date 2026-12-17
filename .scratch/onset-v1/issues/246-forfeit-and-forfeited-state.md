# 246: Forfeit a game: the rule, the control, the confirm and the Forfeited state

Status: deployed
Kind: visual
Blocked by: 232, 240
Priority: normal
Feature: Forfeit
Model: fable
Effort:
Changelog: You can forfeit a game from your player screen: you stop playing, your score is kept, and the game ends if only one player is left.

## Request

Split from 241, "Let a player forfeit the game so it ends right away." This child builds the forfeit itself: the server rule, the route, the Forfeit control and its confirm on the player screen, the Forfeited state on the forfeiter's own screen, the game ending on a forfeit, and its telemetry. 247 builds the Forfeited tag on everyone's scoreboards.

## Spec references

- SPEC `## Forfeit`: every bullet but "Everyone else's screens", which is 247's
- SPEC `## Shared: 2. Game Rules` > Round flow, items 5 (a forfeiter is no longer counted) and 6 (the room ends at once when a forfeit leaves fewer than two players in play, or no person); Edge cases, the forfeit bullet
- SPEC `## Shared: 4. Data Model` > `Game` Methods (`forfeit!`, `can_refuse_no_set?`, `try_claim!`, `call_no_set!`, `join_no_set!`, `refuse_no_set!`), `Player` (`forfeited_at`, `forfeited?`, `in_play?`)
- SPEC `## Shared: 5. Routes`: `post :forfeit`, the `404` line, Rate limits > Forfeit (30 a minute, a count of its own), the `POST /games/:code/forfeit` row
- SPEC `## Shared: 6. Round State Machine`: the forfeit arrow, Key invariants (the forfeit end path and what it clears; the forfeiter's own claim dropped unjudged)
- SPEC `## Shared: 7. Realtime: Action Cable + Turbo Streams` > Actions answer 204 (Forfeit), Keyboard focus survives a redraw (stable ids)
- SPEC `## Shared: 17. Telemetry` > Custom events: `game_forfeited`, `game_finished`'s `end_reason` `forfeit`
- SPEC `## 8. Player screen`: the Forfeit paragraph, the Top row
- SPEC `## Hide scores` > Never in the page
- `docs/design-system.md` v27: Shared: Rules added in v27; Components > Forfeit control, Forfeit confirm, Forfeited state, players/controller/_status_panel (while the viewer has forfeited), players/controller/_qr_sheet, Pressed look, Pending look; Screens > Player screen, during play (Forfeit). Boards `forfeit-p8-dark`, `forfeit-p8-confirm-light`, `forfeit-p8-out-dark`, `forfeit-l-light`, `forfeit-c-dark`

## Scope

Server:

1. **Migration**, additive: `players.forfeited_at` (datetime, nullable). `Player#forfeited?`, `Player#in_play?` (not forfeited; a bot is always in play)
2. **`Game#forfeit!(player)`** under the game lock, returning nil unless the room is `playing` and the player is a person in play. Sets `forfeited_at`, writes the game's `updated_at` in the same transaction. Holding the current claim (§6), it clears `claim_player_id` and `claim_started_at`, the `Claim` left `pending` and unjudged, no score change, no lockout. A running No Set call is checked again at once: resolved when every active player still in play has agreed. When the forfeit leaves fewer than two players in play, or no person in play, the room ends in the same update (status `ended`, `ended_at`), clearing the claim lock, the No Set call (`no_set_caller_id`, `no_set_started_at`, `no_set_voters`), the refusal (`no_set_refuser_id`, `no_set_refused_at`) and `flash_claim_id`, so `ExpireClaimJob`, `ExpireNoSetJob`, `UnblockNoSetJob` and `ClearClaimFlashJob` find nothing to act on. The room's end writes results through the existing `just_ended?` path (`GameResult.write_for`), the forfeiter's row included, unchanged
3. **In play everywhere a person acts or is counted.** `try_claim!`, `call_no_set!`, `join_no_set!`, `refuse_no_set!` and `can_refuse_no_set?` refuse a forfeited player. Every count of active players for No Set counts active players in play: `all_active_players_voted?` in `Game`, the "n/m agreed" of `players/controller/_status_panel` and `games/_announcement`, the "waiting for n more" of `players/controller/_secondary_action`. Search for every other `select(&:active?)` on the No Set path and cover it. Play again's count (`vote_play_again!`, `play_again_waiting_count`) stays as it is: a forfeiter votes as any active player. `BotMoveJob` and bot draws need no change beyond what the ended status already stops; check it
4. **`restart!`** clears every player's `forfeited_at`, beside `score` and `locked_until`
5. **Route and action**: `post :forfeit` on the games member, `GamesController#forfeit` (or the controller the code's pattern suggests), `204` always, `404` from a browser that is no player of the room, `rate_limit to: 30, within: 1.minute, by: :player_limit_key, name: "forfeit"`, counted by IP without a player cookie as the other in-game limits do
6. **Telemetry**: `TrackingHelper#end_reason` returns `forfeit` when the ended room has fewer than two players in play or no person in play, checked first; otherwise as now

Player screen (`players/_controller_status` and its partials, `app/javascript/controllers/`):

7. **Forfeit control** in every playing state (idle, locked out, someone else claiming, the No Set countdown and its refusal block, claiming (mine), Set found), every layout, at the place v27 gives it (start of the top row in portrait and computer, top-left of the board column in landscape), inside `#controller_status` with a stable `id` (`forfeit_button`). None on Waiting, game over, for a forfeiter, or on the big screen. Pressed look, no pending look
8. **Forfeit confirm**: a `<dialog>` inside `#controller_status` in the `_qr_sheet`'s form per layout (bottom sheet, 320px card, 352px modal), "Forfeit this game?", "You stop playing. Your score stays at P." (Hide scores while scores are hidden: "You stop playing. Your score stays as it is.", no number anywhere in the page), **Forfeit** (gray bordered, a `button_to` posting to the forfeit route, the pending look) and **Keep playing** (`blue-600`). A small Stimulus controller opens it with `showModal()`, focuses Keep playing, closes it on Keep playing and Escape, and gives the focus back to the Forfeit control. A redraw closes it. The Forfeit tap fires `window.jtTrack?.("game_forfeited", {mode, hide_scores, deck_levels, player_count, ends_game})`, the props rendered by the server (`ends_game`: this forfeit would leave fewer than two players in play, or no person)
9. **Forfeited state** for a forfeiter: in place of SET! and the pill slot, the v27 circle with the flag, "You forfeited", "Your score stays at P" (Hide scores: "Your score stays as it is."), in every layout. The board read-only in every state (no card-tap form, no picks), no SET!, No Set, I agree, There's a Set or Submit. The status slot keeps every panel (someone else claiming, the No Set countdown, the refusal, Set found) without its actions. Its `data-announce` sentence is "You forfeited", so the live region of ticket 232 reads it once
10. The player's own scoreboard entry: 247 tags it. This ticket leaves every scoreboard and standings partial alone

Must not touch: the big screen's markup (only `games/_announcement`'s n/m count changes), the scoreboards and standings (247), the podium, `docs/design-system.md`, Play again's vote count, the claim race order and `near_tie` logging, the stats page.

## Acceptance criteria

1. `forfeit!` sets `forfeited_at` and returns the room for a person in play in a playing room; returns nil and changes nothing for a bot, an already forfeited player, and a waiting or ended room
2. A forfeit leaving two or more players in play, at least one a person, keeps the room playing; the forfeiter's score is unchanged
3. A forfeit leaving one player in play, or only bots in play, ends the room in the same update, with the claim lock, No Set call, refusal and `flash_claim_id` cleared; each of the four jobs, run afterwards, changes nothing; a logged-in forfeiter gets a `game_results` row with their sets and `won` true only as sole winner
4. Forfeiting while holding the claim clears the claim lock, leaves the `Claim` `pending`, costs no point and sets no lockout; forfeiting during someone else's claim or a found Set's showing leaves it running
5. During a No Set call, a forfeit by the last player who had not agreed resolves the call at once (cards dealt); the forfeiter can no longer call, agree or refuse, and "n/m agreed" and "waiting for n more" count active players in play
6. A forfeited player's SET! (`POST /claims`) changes nothing and logs no `near_tie`
7. `restart!` clears every `forfeited_at`; the forfeiter's Play again vote counts as before
8. `POST /games/:code/forfeit` answers `204` for a player (acted on or ignored), `404` for a browser with no player of the room, `429` past 30 a minute per player, counted apart from Ready and No Set
9. `game_finished` carries `end_reason: "forfeit"` for a room a forfeit ended, and `quick_win` or `deck_exhausted` as before otherwise, including a game that ends on the deck after an earlier forfeit
10. The player screen shows the Forfeit control in every playing state and layout, with id `forfeit_button`, and none on Waiting, game over or once forfeited
11. In a browser: tapping Forfeit opens the confirm with Keep playing focused; Keep playing and Escape close it, sending nothing, focus back on the Forfeit control; Forfeit sends the forfeit and the screen turns to the Forfeited state; in a two-player room the other player's screen goes to game over
12. In a Hide scores room, while playing, neither the confirm nor the Forfeited state renders the player's score in the page
13. The Forfeited state's `data-announce` reads "You forfeited"; the forfeiter's board has no card-tap form in any state
14. `game_forfeited` fires on the confirm's Forfeit tap with `mode`, `hide_scores`, `deck_levels`, `player_count` and `ends_game`

## Verification

```
bin/test-all && bundle exec standardrb
```

Tests first:

- `spec/models/forfeit_spec.rb` (new, split by `describe` group if over 8 s): criteria 1 to 7, plus `Player#forfeited?` and `#in_play?` in `spec/models/player_spec.rb`
- `spec/requests/games/forfeit_spec.rb` (new): criterion 8; the rate limit as the existing in-game limit specs drive it
- `spec/helpers/tracking_helper_spec.rb`: criterion 9
- `spec/requests/players/controller_spec.rb` or a new file beside it: criteria 10, 12, 13, in each layout's markup as the existing examples check it
- A system spec under `spec/system/forfeit/`: criteria 11 and 14 (stub `window.jtTrack` as other telemetry system specs do)

## Out of scope

- The Forfeited tag and greyed rows on the scoreboards, the standings and the big screen's rail (247)
- Announcing a forfeit to the others (245)
- A Forfeit on the big screen, or for a bot
- Undoing a forfeit, or rejoining play in the same game
- A column recording why a room ended
- Any change to stats beyond what `GameResult.write_for` already writes

## Comments

Design: `docs/design-system.md` v27 (design-entry 241, a2144b5) covers this ticket, filed as 241's child after it.

Decided: migration `20261215130000_add_forfeited_at_to_players` adds `players.forfeited_at` (datetime, null), additive, because Scope item 1 requires the column; `restart!` clears it with the score.

Decided: a forfeiter's status panels stay but carry no `data-announce` (the attribute is left off, never empty), and the Forfeited state carries `data-announce="You forfeited"`, so the screen's live region, which reads the first `[data-announce]`, says "You forfeited".

Decided: `game_forfeited` carries `mode`, `hide_scores`, `deck_levels`, `player_count` (all players in the room) and `ends_game` (true when the forfeit leaves fewer than two in play or no person); `end_reason` is "forfeit" for a room that ended that way.

Decided: in landscape the Forfeit control sits in a row floating over the board's top-left corner (absolute, so nothing moves) and the room code stays in the scores column; portrait and computer keep the row with the control left and the code right. Not checked against a screenshot of every viewport.

Decided: the confirm closes when its request fails or is refused (`turbo:submit-end` without success); a redraw of the player screen while it is open (any room change) replaces it, as the QR sheet does today.

Decided: a non-player posting to forfeit gets 404, as No Set does, and a forfeit the room ignores (waiting, ended, already forfeited, a bot) answers 204.

Deferred (batch spec-helpers): Drop the zero-argument `set_ids` in spec/models/forfeit_spec.rb, which shadows spec/support/set_board.rb's `set_ids(game)` with another signature, and call the support helper (with `game.reload` where the spec needs fresh cards) (CLAUDE.md, Testing: never a second copy). Filed as 251.
