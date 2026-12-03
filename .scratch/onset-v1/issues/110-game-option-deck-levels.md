# 110: Game option: show the deck as three levels instead of a card count

Status: needs-triage
Kind: visual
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

Design gap settled: the gap SPEC had (no deck-levels option, and no sentence on where the three levels start and end, what they are called or where they replace the count) is closed by commit a18484b, SPEC §4 Game, §5 Routes, §8 Landing, §8 Big screen, §8 Player screen, §17 Custom events and the Deck levels section, under gates 1 and 5. The brief writer of 20261202-104-105 judged SPEC covers deck levels, and it does: the cut-offs, the words, the marker's meaning, where it replaces the count and the waiting line are all in SPEC, and the marker's form, the steps' colors, the label's look and where the waiting line sits are the design pass's. Each question the gap paragraph put is answered by a Decided line below.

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

Design held released: the return of brief 20261202-104-105 landed (design-entry 104, 105: v12, commit 2b280d7), so the `Design held:` line is gone and the next design round can take this ticket.

Still waits for the design pass: DESIGN commits checked since the ticket was filed (e69182c): 6f354cb (design-brief 104, 105: v11) and 2b280d7 (design-entry 104, 105: v12). Neither covers deck levels: that brief said to draw no deck level, and v12 has no entry for one. Gate 2 fails, so the ticket stays `needs-triage` until a design entry covers it. The brief must draw the landing's second checkbox, the "Deck: beginning", "Deck: middle" and "Deck: end" line with its three-step marker on the big screen's top right and the player screen's deck line in portrait, landscape and computer layouts, and the "The deck shows as beginning, middle or end" line on the big screen's waiting hero and the player screen's Waiting, against v12's boards.

Decided: held for the next design round, over the 6-board round (brief 20261203-109 took 109 alone, in number order, because 109 alone needs 8 boards and a ticket alone over 6 still goes, and this ticket alone needs more than 6 too), so `Design held: 20261203-109` until that brief returns. The brief leaves room on the landing form and in the two waiting hero slots for this ticket's second checkbox and second line. Instead of: a brief of more than 6 boards, or 109 and 110 drawn together.

Design held released: the return of brief 20261203-109 landed (design-entry 109: v13, commit c34b4c2), so the `Design held:` line is gone and brief 20261203-110 takes this ticket.

Decided: brief 20261203-110 takes this ticket alone with 8 boards, over the 6-board round, because a ticket alone over 6 still goes: the landing on desktop and phone, the big screen's deck line while playing and its waiting hero, the player screen's Waiting and its deck line in portrait, landscape and computer. Instead of: splitting the ticket over two rounds.

Decided: no existing board is redrawn, the eight boards are new states beside the screens' boards, starting from the v13 `hide-*` boards (landing, big screen waiting, player Waiting, landscape and computer play), `claim-big-dark` with its claim removed (big screen playing) and `PlayPortraitTh` with the v9 and v11 entries applied (portrait play), because the changes since those boards (tickets 67, 71, 72, 73, 76, 91, 104, 105, 106, 107, 108) sit in parts this brief does not touch, and 109's boards are `exploring` and untouched. Instead of: redrawing the built screens' boards first.

Decided: design entry v14 extends two v13 rules to Deck levels and corrects one figure, each as the brief asked: the waiting hero's 16px on 22px option lines now cover a room with either option (Shared: Rules added in v13, hero bullet), the landing's "room kept for a second checkbox" is now that checkbox (Shared: Rules added in v13, Landing bullet; Components > Hide scores checkbox; Screens > Landing), and the v13 note that the desktop card grows 102px with both rows is corrected to 116px (Screens > Landing). No screen of ticket 109 breaks: 109 is not built, and a room without Deck levels draws as v13. The canvas matches the return (eight new boards and the title note "15 · Deck levels (ticket 110)", nothing moved). Instead of: leaving the v13 wording.

Design question: Landing phone, "Room not found" with both options on. With both checkboxes the phone's content is 686px against 667px, so the page grows 19px and the footer follows the content, as SPEC §8 Byline footer, Where says. Nothing is drawn for it (design system Open questions).

**1.** Build nothing special (recommended): the rule as written; only the fanned cards and the byline sit 19px lower, a scroll of at most 19px in a state a user is in for a moment.

**2.** Drop the fanned cards and their caption in that state only: no scroll (562px of 667px), but a state that hides decoration, which the spec does not name.
