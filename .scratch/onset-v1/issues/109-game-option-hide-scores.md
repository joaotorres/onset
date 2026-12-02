# 109: Game option: hide scores until the game ends

Status: needs-triage
Kind: visual
Design held: 20261202-104-105
Blocked by:
Priority:
Feature: Game options
Model:
Effort:
Changelog:

## Request

Game options: hide scores.

Settled with the owner: while playing, only the points are hidden. The scoreboards still list each player with their color. The scores are revealed when the game ends, in the final standings as today.

## Comments

Decided: the option is chosen when the room is created, beside the standard or quick Game mode choice, and holds for the room, because Game mode is the room's one game option today and is chosen there. Instead of: a per-screen setting in the settings menu.

Design gap: SPEC has no hide-scores option (§4 Game holds `mode` alone, §8 Landing has the Standard and First to 5 toggle only), and none of its sentences says what a hidden score looks like where points show today, so the screens cannot be drawn. Triage settles each in SPEC (§4 Game, §5 Routes, §8 Landing, §8 Big screen, §8 Player screen) before the design pass. Points show today in the big screen rail and podium, the player screen's scoreboard chips and rows, the header's score on Waiting and Game over, the "+1" and "−1" of the found-set banner, the announcement band and the locked-out panel, and the standings.

**What the player chooses on the landing.** The option sits beside the Game mode toggle and is off by default.

**1.** One checkbox under the toggle, "Hide scores until the end" (recommended: a plain on and off needs no toggle styling of its own, and the words say what it does)

**2.** A second two-option toggle, "Show scores" and "Hide scores", in the toggle's style

**Which numbers hide while playing.** The settled rule hides the points on the scoreboards and keeps every player listed with their color.

**3.** Every point number: the scoreboards, the player screen header, and the "+1" and "−1" in the found-set banner, the band and the locked-out panel, which keep their words ("Alex found a Set", "Wrong!") (recommended: a "+1" or "−1" would let players count the scores back)

**4.** The scoreboards' totals only, "+1" and "−1" still show

**The order of the scoreboards.** They are sorted by score today, so the order alone would show who leads.

**5.** Join order while scores are hidden, then the standings in score order when the game ends (recommended: no leak, and the final standings are the reveal)

**6.** Keep score order

**The option with First to 5.** That mode ends at 5 points.

**7.** Allowed in both modes (recommended: the choice is independent and the final standings still reveal)

**8.** Only with Standard

**Telling the players.** Everyone in a room needs to know scores are hidden, or a blank looks broken.

**9.** The waiting screens (the big screen's hero, the player screen) say "Scores are hidden until the game ends", and each scoreboard carries a short "Scores hidden" note while playing (recommended)

**10.** Only the scoreboards' own placeholder, no extra words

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
