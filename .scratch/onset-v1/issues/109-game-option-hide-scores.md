# 109: Game option: hide scores until the game ends

Status: needs-triage
Kind: visual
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

Design question: the big screen's waiting hero, on 1280×800 and shorter windows, steps its rules line from 20px to 16px only in a room with an option line (v13 draws this). The alternative is one rule for every room on windows under 820px tall. Triage settles it under gates 1 and 5 (also in `docs/design-system.md` Open questions).

**1.** Step the rules line only in a room with an option line (recommended): the smaller change, and rooms without a game option keep today's hero exactly.

**2.** Step it to 16px in every room on windows under 820px tall: one rule that does not depend on the option, at the price of a smaller rules line in rooms without one.
