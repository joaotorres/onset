# 241: Forfeit the game

Status: split
Kind: visual
Blocked by:
Priority: normal
Feature: Forfeit
Model: fable
Effort:
Changelog:
Split: yes

## Request

Let a player forfeit the game so it ends right away.

## Comments

Answered by the owner, 2026-12-14: "I'd say forfeiter drops out, if there's more than 1 player remaining the game continues and the forfeiter score is frozen but it doesn't necessarily place last if their score would place them higher." Option 2's drop-out, ranked by the frozen score, the game ending at once when one player is left.

Decided: a forfeit takes only the forfeiter out of play, their score frozen and ranked by score like everyone's (a leader who forfeits may still win), and the room ends at once when fewer than two players are left in play, by the owner (SPEC Forfeit). Instead of: ending the game for everyone, or placing the forfeiter last.

Decided: the room also ends when a forfeit leaves no person in play, bots alone, because a room of bots only is nobody's game. Instead of: letting bots play on to the deck's end.

Decided: an additive migration adding `players.forfeited_at` (datetime, nullable), cleared for every player by `restart!`, so a forfeit lasts one game; `Player#forfeited?` and `#in_play?`, `Game#forfeit!`. Instead of: a boolean column, or a status kept on the game.

Decided: the route is `POST /games/:code/forfeit`, answering `204` and ignored unless the room is playing and the player is a person in play, `404` from a browser that is no player of the room, with a rate limit of its own of 30 a minute per player, because it follows every in-game action's pattern (SPEC §5). Instead of: sharing the Ready or No Set count.

Decided: the Forfeit control is on the player screen only, during play, with a confirm step ("Forfeit this game?", Forfeit and Keep playing) that sends nothing until confirmed, because one tap stops the player for the rest of the game and in a two-player room ends it. Instead of: one tap with no confirm, or a control on the big screen, which holds no player.

Decided: forfeiting while holding the claim drops that claim unjudged, with no point lost and no lockout; any other claim, a found Set's showing and a No Set call run on, the call checked again at once against the active players still in play. A forfeit that ends the room clears the claim lock, the No Set call, the refusal and `flash_claim_id` in the same update, so no job acts on the ended room (SPEC §6 Key invariants), because the room's other end paths never leave a running timer behind. Instead of: refusing a forfeit while a claim runs or a found Set shows.

Decided: the forfeiter's screen keeps updating as a read-only watcher, a Forfeited state ("You forfeited", "Your score stays at P") in place of SET! and the pill slot, read out once by the live region; everyone else sees a Forfeited tag on that player's scoreboard rows and game over standings, never on the podium, and no band panel or sentence. Instead of: sending the forfeiter to the landing, or an announcement panel on every screen.

Decided: a forfeited game counts in stats like any finished game, the forfeiter's row written at the room's end with the sets found before forfeiting and a win only when they are the sole winner, because Stats counts every finished room (SPEC Accounts, Stats). Instead of: leaving forfeited games out of stats.

Decided: telemetry `game_forfeited` (`mode`, `player_count`, `ends_game`) on the confirm's Forfeit tap, and `game_finished`'s `end_reason` gains `forfeit`, because a new user action gets a `jtTrack` event (CLAUDE.md). Instead of: no event.

Decided: `Model: fable`, because the build changes the round state machine under the game lock (a new end path, claim and No Set handling) that every other game action depends on. No `Security:`: it changes no auth, session or permission. Instead of: no model flag.

Deferred: Announce a forfeit to the other players: a short "Alex forfeited" on the big screen's announcement band and the other player screens, read out by a screen reader through each screen's live region. Filed as 245.

Decided: the announcement of a forfeit to the others is left for a request of its own, because the Forfeited tag already shows it and the request asks only for the forfeit. Instead of: building it here.

Design waits: no design pass covers this ticket yet. Checked `docs/design-system.md` through 116f08e (design-entry 233, 234, 235: v26), which draws no Forfeit control, confirm step, Forfeited state or Forfeited tag. The next design round needs all four, on the player screen in portrait, landscape and computer, and the tag on the big screen's rail. SPEC Forfeit is written, so the round has no spec gap.

Decided: brief 20261214-241 leaves the built play, game over and big screen boards as drawn (`top-play-p8-dark`, `top-play-l-light`, `top-play-c-dark`, `top-over-p-dark`, `top-over-l-light`, `top-over-c-dark`, `cog-big-play720-light`, `cog-small-play-l-light`) and draws six new boards from them, because nothing shipped since them changes those screens' look (tickets 230, 231, 232, 236 and 238 add no visible part) and the Forfeit parts are new, so the code is the truth for every part the brief does not touch. Instead of: redrawing them from the code first.

Design proposes: in a Hide scores room the Forfeited state's second line reads "Your score stays as it is.", the confirm's wording, where SPEC Forfeit says only that it shows no number (board `forfeit-p8-out-dark`, callout).

Design proposes: Keep playing takes focus when the Forfeit confirm opens, so Enter or a stray tap on the focused button keeps the player in the game (boards `forfeit-p8-confirm-light`, `forfeit-c-dark`).

Decided: DESIGN v27 adds the Forfeited tag and the big screen's Forfeited pill, extends the v9 greyed-entry rule to forfeited entries and puts the Forfeit control at the left end of the v24 top row, keeping the v17 one-red-button rule, because ticket 241's Request and brief 20261214-241 asked for each and no built screen breaks them. Instead of: asking first.

Decided: `cog-big-play720-light`'s gray light Locked pill stays on the canvas as drawn and DESIGN's `red-100`/`red-700` Locked pill holds, because the Themes row is the truth and `forfeit-big-light` draws Locked red. Instead of: redrawing the older board now.

Design pass: DESIGN v27 (a2144b5, design-entry 241) covers this ticket; gate 2 passes.

Decided: in a Hide scores room the Forfeited state's second line reads "Your score stays as it is.", the confirm's words, as Design proposed, written into SPEC Forfeit, because one wording for both keeps the number out of the page and says the same thing. Instead of: dropping the line in a Hide scores room.

Decided: Keep playing takes the focus when the Forfeit confirm opens, Escape closes the confirm as Keep playing does, and closing it gives the focus back to the Forfeit control, as Design proposed, written into SPEC Forfeit, because a stray Enter or tap must never forfeit. Instead of: focusing the Forfeit button, or leaving the focus where it was.

Decided: `game_finished`'s `end_reason` is `forfeit` when the ended room has fewer than two players in play or no person in play, a state only a forfeit leaves, written into SPEC Forfeit, Telemetry, because it needs no column. Instead of: a column on the game recording why it ended.

Decided: `Game#forfeit!` writes the game's `updated_at` in its transaction, as removing a bot does, written into SPEC Forfeit, because a forfeit that changes only the player row would otherwise broadcast a `#board` and `#announcement` version no newer than the page's. Instead of: relying on the player's `updated_at` alone.

Decided: split into 246 (the rule, the route, the Forfeit control and confirm, the Forfeited state and the telemetry, `Model: fable`) and 247 (the Forfeited tag on every scoreboard and the standings, blocked by 246), published without asking, because the whole build (migration, state machine, route, dialog, Stimulus controller, three layouts of tags and their specs) is more than one fresh session holds and the second half only reads `forfeited?`. Instead of: one ticket.

Decided: 246 is blocked by 232 (the live region its "You forfeited" sentence goes through) and 240 (which makes the No Set countdown's board tappable, a board 246 keeps read-only for a forfeiter), because both change the same player screen paths first. Instead of: no blockers.

Split into 246, 247.
