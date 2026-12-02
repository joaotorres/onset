# 110: Game option: show the deck as three levels instead of a card count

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

Game option: hide the number of cards left in the deck and show one of three deck levels instead, so players only know roughly whether the game is at the beginning, middle or end, as with a real deck on the table.

Raised by the owner while shaping 109 (hide scores), as a game option of its own.

## Comments

Decided: the option is chosen when the room is created, beside the standard or quick Game mode choice, and holds for the room, as for 109, because Game mode is the room's one game option today and is chosen there. Instead of: a per-screen setting in the settings menu.

Design gap: SPEC has no deck-levels option (§4 Game holds `mode` alone, §8 Landing has the Standard and First to 5 toggle only), and no sentence says where the three levels start and end, what they are called or where they replace the count. The count shows today as "N cards left in the deck" top right on the big screen (§8 Big screen, Playing) and under the board on every player screen (§8 Player screen, Deck). Triage settles each in SPEC (§4 Game, §5 Routes, §8 Landing, §8 Big screen, §8 Player screen) before the design pass.

**Where the levels start and end.** The deck holds 69 cards after the first deal of 12. The game ends when it empties (§2 Round flow, Game end).

**1.** Equal thirds of those 69: beginning is 47 to 69 cards left, middle 24 to 46, end 0 to 23 (recommended: simple, and the end level covers the last stretch before the game ends)

**2.** Other cut-offs, which triage names

**What it says.** The words are what players read at the table.

**3.** "Deck: beginning", "Deck: middle" and "Deck: end", with a three-step marker beside the words (recommended: plain words keep it readable at 2 m and for a screen reader, the marker gives the glance)

**4.** The marker alone, with an accessible name

**Where it replaces the count.** The big screen's top-right line and every player screen's deck line.

**5.** Both, in every layout, nowhere showing the number while the option is on (recommended: one number anywhere gives the count away)

**6.** The big screen only

**Together with the other options.** It would sit beside Hide scores (109) and the mode toggle on the landing, each off by default.

**7.** Independent of the mode and of Hide scores, any mix allowed (recommended)

**8.** Not with First to 5

**Telling the players.** The waiting screens could say the deck is shown as levels.

**9.** The waiting screens say "The deck shows as beginning, middle or end", nothing extra while playing (recommended: the line itself is the explanation once play starts)

**10.** No mention before play

Decided: the levels are equal thirds of the 69 cards left after the first deal, beginning 47 to 69, middle 24 to 46, end 0 to 23, cut at `Game::DECK_BEGINNING_MIN` and `Game::DECK_MIDDLE_MIN` in `Game#deck_level` (SPEC Deck levels, The levels), because they are simple and the end level covers the last stretch before the game ends (option 1). Instead of: other cut-offs.

Decided: the words are "Deck: beginning", "Deck: middle" and "Deck: end" with a three-step marker beside them, the marker decorative and skipped by a screen reader (SPEC Deck levels, What it says), because plain words read at 2 m and to a screen reader and the marker gives the glance (option 3). Instead of: the marker alone with an accessible name.

Decided: the level replaces the count on both lines, the big screen's top right and the player screen's Deck line in every layout, and no screen shows the number while the option is on (SPEC Deck levels, Where it replaces the count; §8 Big screen Playing, §8 Player screen Deck), because one number anywhere gives the count away (option 5). Instead of: the big screen only.

Decided: the option is independent of the mode and of Hide scores, any mix allowed, and a First to 5 room ends on points at whatever level it has reached (SPEC Deck levels, The choice), because no rule of either option needs the other (option 7). Instead of: not with First to 5.

Decided: the waiting screens, the big screen's hero and the player screen's Waiting, say "The deck shows as beginning, middle or end", and nothing extra is said while playing (SPEC Deck levels, Telling the players), because the deck line is its own explanation once play starts (option 9). Instead of: no mention before play.

Decided: the option is a second plain checkbox on the landing, right under Hide scores, unchecked by default, in the same form, submitting `deck_levels=1` (SPEC §8 Landing, §5 `POST /games`), because it is an on and off like Hide scores. Its label and look are the design pass's. Instead of: a three-way toggle with the mode.

Decided: the schema change is additive: `games.deck_levels`, boolean, default `false`, not null, one migration with no backfill, so rooms from before have it off (SPEC §4 Game). Instead of: a column on a new table.

Decided: the server renders no number of cards left while the option is on, in the markup, an attribute, an accessible name or a hidden element, and every view that shows the count asks `Game#deck_count_visible?` (SPEC Deck levels, Never in the page), because the count would give the level's precision away. Instead of: hiding the number with CSS.

Decided: no telemetry event of its own: `deck_levels` joins the properties of `game_created` and of every event that carries `mode` (SPEC §17 Custom events), because the option is part of creating the room, as `hide_scores` is. Instead of: a separate event.

Decided: a "Deck levels" entry in GLOSSARY.md, because the spec adds the term. The marker's form, the steps' colors and the label's wording and look are the design pass's.

Decided: 109 (hide scores) is another game option on the same landing form with its own column, so the two do not conflict, and the spec text for each stands on its own. Instead of: one ticket for both options.

Decided: held for the next design round, over the 6-board round (brief 20261202-104-105 took 104 and 105 first, in number order, and its six boards are full; 109 is next in line), because this ticket alone needs more than six boards: the landing's second checkbox on phone and desktop, the big screen's deck line and waiting hero, the player screen's deck line in three layouts and its Waiting screen. Instead of: a brief of more than six boards.
