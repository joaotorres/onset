# 253: Copy fixes from quick review 20261217-031030

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: App copy
Model:
Effort:
Changelog: How to play's end-of-game rule now says First to 5 instead of quick game, and the join page's color hint says each faded color's letter shows who has it.

## Request

Copy fixes from quick review 20261217-031030 (copy pass `20261217-031030-copy.md`): How to play's game-end line, the Forfeited score line, the join page color hint.

The user chose the review's recommended option for each (2026-12-17); each line is pinned by SPEC and a spec, so both change with the copy:

- How to play, how the game ends: replace "...or when someone reaches 5 points in a quick game (with Win by 2, 5 points and a 2-point lead). Most points wins." with "The game ends when the deck runs out, or in First to 5 when someone reaches 5 points (with Win by 2, 5 points and a lead of 2). Most points wins."
- Forfeited state with scores hidden: drop the full stop from "Your score stays as it is." so it matches "Your score stays at 3".
- Join page hint under the colors: replace "Faded colors are taken. The letter shows by whom." with "Faded colors are taken; each one's letter shows who has it."

## Spec references

- SPEC Win by 2, Telling the players (How to play's game end line)
- SPEC Forfeit, The forfeiter's screen (the Forfeited state's Hide scores line)
- SPEC 8. Join page (`/games/:code/players/join`) (the hint under the colors)

## Scope

Three strings, each with the spec that pins it:

1. `app/views/lobbies/how_to_play.html.erb`, the End of the game card: the paragraph reads exactly "The game ends when the deck runs out, or in First to 5 when someone reaches 5 points (with Win by 2, 5 points and a lead of 2). Most points wins." `spec/requests/win_by_two_spec.rb`, describe "How to play", expects the new sentence
2. `app/views/players/controller/_forfeited.html.erb`: the Hide scores branch reads "Your score stays as it is", no full stop, as the scores-shown branch "Your score stays at P" has none. `spec/requests/players/forfeit_screen_spec.rb` ("never shows the number in a Hide scores room") and `spec/system/forfeit/forfeit_spec.rb` (the `[data-forfeited]` expectation) assert the Forfeited line's text is exactly "Your score stays as it is" with no full stop (an `include` of the old string would still pass, so compare the line's own text)
3. `app/views/players/new.html.erb`, `#player_color_hint`: "Faded colors are taken; each one's letter shows who has it." `spec/requests/players/color_description_spec.rb`'s `hint` takes the new text

Must not touch: the forfeit confirm (`_forfeit_sheet.html.erb`), whose "You stop playing. Your score stays as it is." keeps its full stop, nor the expectations on `#forfeit_sheet`; any other string, layout or class.

## Acceptance criteria

- GET How to play: the End of the game card's paragraph is "The game ends when the deck runs out, or in First to 5 when someone reaches 5 points (with Win by 2, 5 points and a lead of 2). Most points wins.", and the page no longer says "quick game"
- A forfeiter in a Hide scores room: the `[data-forfeited]` state's line is "Your score stays as it is" with no full stop, and no number shows
- A forfeiter in a room with scores shown: the line is still "Your score stays at P"
- The forfeit confirm in a Hide scores room still reads "You stop playing. Your score stays as it is."
- GET the join page of a room with a color taken: `#player_color_hint` is "Faded colors are taken; each one's letter shows who has it." and still describes the fieldset

## Verification

`bin/test-all && bundle exec standardrb`

Write first: change the three spec expectations above (the Forfeited line as an exact text match) and watch them fail, then the views.

## Out of scope

- Rewording any other copy the review did not flag, the confirm's sentence included
- Renaming the internal `quick` mode or `Game::QUICK_WIN_SCORE`
- `DESIGN` edits: its Forfeited state entry gives only the scores-shown line, and its Forfeit confirm entry stays right

## Comments

Decided: only the Forfeited state's line loses its full stop, the confirm's "You stop playing. Your score stays as it is." keeps it, because the confirm's line is body text whose scores-shown variant "Your score stays at P." ends with one too, and the request names the Forfeited state only. Instead of: dropping it from the confirm as well.

Decided: SPEC Win by 2, Forfeit and Join page quote the new wording, each marked ticket 253, and DESIGN is left as it is, because its Forfeited state entry quotes only the scores-shown line and its join hint wording lives in old briefs, not the design system. Instead of: a DESIGN changelog entry for a copy change.

Decided: no other place carries the same flaws, because a search of `app/` for "quick game", "by whom" and "Your score stays" finds only these lines and the confirm, and How to play is the one view saying "quick game"; the accounts name and colors page has its own hint, unaffected. Instead of: widening the scope.

Deferred (park): the forfeit screen request spec's scores-shown check (`spec/requests/players/forfeit_screen_spec.rb:38`) to compare the Forfeited line's own text exactly, "Your score stays at 0", as the Hide scores check does, instead of `include`. Parked in docs/tidy-backlog.md.
