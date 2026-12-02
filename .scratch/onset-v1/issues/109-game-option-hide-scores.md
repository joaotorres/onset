# 109: Game option: hide scores until the game ends

Status: needs-triage
Kind: visual
Design gap: yes
Blocked by:
Priority:
Feature:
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
