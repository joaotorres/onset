# 247: The Forfeited tag on every scoreboard and the standings

Status: deployed
Kind: visual
Blocked by: 246
Priority: normal
Feature: Forfeit
Model:
Effort:
Changelog: A player who forfeits shows grayed with a Forfeited tag on every scoreboard and the final standings, keeping their place by score.

## Request

Split from 241, "Let a player forfeit the game so it ends right away." This child shows a forfeit to everyone: the forfeiter's entry greyed with a Forfeited tag, keeping its place by score, on the big screen's scoreboard, every player screen's play scoreboard and the game over standings. 246 builds the forfeit itself.

## Spec references

- SPEC `## Forfeit` > Everyone else's screens
- SPEC `## 8. Big screen (`/games/:code`)` > Scoreboard (the Forfeited tag in place of any Locked tag)
- SPEC `## 8. Player screen (`/games/:code/controller`)` > Scoreboard under "Shared by all three during play", state 8 Game over (the standings' Forfeited tag)
- SPEC `## Hide scores` > The order (join order while hidden, unchanged by a forfeit)
- `docs/design-system.md` v27: Shared: Tokens and Themes (v6) rows for the Forfeited pill and tag; Shared: Rules added in v27 (greyed entries, the tag's sizes per layout, the big screen pill); Components > games/_scoreboard, players/controller/_scoreboard, Forfeited tag, players/controller/_standings; Screens > Big screen (Forfeited), Player screen, during play and Game over (Forfeited rows). Boards `forfeit-p8-dark`, `forfeit-p8-out-dark`, `forfeit-l-light`, `forfeit-c-dark`, `forfeit-big-light`

## Scope

`games/_scoreboard`, `players/controller/_scoreboard` and `players/controller/_standings`, with what CSS they need:

1. A forfeited player's entry (`Player#forfeited?`, from 246) is greyed as a locked entry is (v9: the dot at 45%, name and score in muted text on a plain entry, secondary on the own entry), with the Forfeited tag in place of any Locked tag: forfeited and locked shows Forfeited only. Its place stays by score (or join order while scores are hidden), unchanged
2. Player screen: the tag `gray-600` with white text in both themes; the portrait chip's badge where the Locked badge sits; inline before the score in the landscape and computer rows; in the game over standings before the score, 10px at 32px and 34px rows, 12px at 44px rows. In a landscape row the name's ellipsis goes first, the tag and score never truncate
3. Big screen: the gray Forfeited pill in the Locked pill's place, size and scale (light `gray-200`/`gray-700`, dark `gray-800`/`gray-300`), at 1280, 1920 and the small big screen's 10px uppercase tag, during play and in the ended rail
4. The podium and the player screen's game over centre block carry no tag
5. The tag's text is "Forfeited", read by a screen reader with the row

Must not touch: `Game`, `Player` or any server rule (246), the Forfeit control, confirm and Forfeited state (246), the podium, the scoreboards' order and fit rules, `docs/design-system.md`.

## Acceptance criteria

1. On the big screen, a forfeited player's row renders the Forfeited pill and no Locked pill, greyed, at its place by score, during play and once ended; a locked, not forfeited, row still renders Locked
2. On each player screen layout's play scoreboard, a forfeited entry renders the Forfeited tag and no Locked tag, greyed, own entry included
3. On the game over standings, a forfeited row renders the Forfeited tag, ranked by score; the big screen podium renders no tag
4. In a Hide scores room while playing, a forfeited entry keeps its join-order place and the hidden-score mark, with the Forfeited tag
5. The 8-player fit holds with a Forfeited tag on the longest name: no page scroll at 375×667, 667×375 and 1024×640, and the big screen rail's rows fit at 1280×720 as the existing fit specs check

## Verification

```
bin/test-all && bundle exec standardrb
```

Tests first:

- `spec/requests/games/playing_spec.rb` and `spec/requests/games/ended_spec.rb`: criteria 1 and 3 (big screen)
- `spec/requests/players/controller_spec.rb`: criteria 2, 3 and 4 (player screen)
- The existing fit system specs (`spec/system/player_screen`, `spec/system/big_screen_fit`, `spec/system/game_over_standings`): add a forfeited player to their 8-player rooms for criterion 5

## Out of scope

- Announcing a forfeit in the band or a sentence (245)
- A tag on the podium
- Any change to how a forfeit plays (246)

## Comments

Design: `docs/design-system.md` v27 (design-entry 241, a2144b5) covers this ticket, filed as 241's child after it.

Deferred: Finish the Forfeited look ticket 247 asked for in two places. In app/views/players/controller/_standings.html.erb grey a forfeited player's game over row as a locked scoreboard entry is (dot at 45% opacity, name and score in muted text on a plain row, secondary text on the viewer's own row; docs/design-system.md, players/controller/_standings, v27). In app/assets/tailwind/application.css give `[data-big-screen] [data-forfeited-tag]` the small big screen rule `[data-locked-tag]` has (line 417: 10px uppercase, 700, padding 1px 6px), so the pill fits the compact rows below 1280×720. Add a request example for the greyed standings row to spec/requests/games/forfeited_tag_spec.rb and a forfeited player to one small big screen fit spec under spec/system/big_screen_small.
