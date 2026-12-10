# 188: The Set found panel replaces the found-set banner; the Correct band loses its cards

Status: deployed
Kind: visual
Blocked by: 187
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: The found-set banner no longer covers the board: a green "found a Set" panel shows above SET! instead, and the big screen's "found a Set" panel no longer shows the cards.

## Request

Split from 185. Nothing covers the board when a Set is found: the player screen's found-set banner goes in every layout, and while the found Set shows, the status slot carries a green Set found panel, "Alex found a Set" and "+1" ("You found a Set" on the finder's screen), with no cards. The big screen's Correct panel keeps "Alex found a Set" and "+1" and drops its cards. Both hold 4 seconds and fade over the last 1.

## Spec references

- SPEC 8. Player screen > state 7 (Set found), Board; Shared by all three (no page scroll with 8 players and 18 cards)
- SPEC 8. Big screen > Announcement band (Correct)
- SPEC 11. Selection submission UX > The result on the board (Nothing covers the board)
- SPEC Hide scores > What hides
- SPEC AI opponent > Adding a bot (the bot mark in every announcement)
- Design system v19: Shared: Rules added in v13 (the v19 note), Shared: Rules added in v19 (the result panels' 4 s hold and 1 s fade; while a found Set shows), Components > Set found panel, players/controller/_status_panel, players/controller/_found_banner (retired), games/_announcement; Screens > Player screen, during play
- Boards: `result-p8-found-dark` (the panel at three sizes in both themes, the finder's and Hide scores variants, a locked viewer's SET! in its callout), `result-big-correct-light`

## Scope

- Remove `players/controller/_found_banner` and its render in `players/_controller_status`, with any CSS only it used (the banner's shadow)
- The Set found panel, a `_status_panel` variant, in the status slot of every player screen while the found Set shows (`Game#found_set_showing?`, 187), per Components > Set found panel: portrait one row filling the 64px slot, landscape a centred column in the 144×104 slot, computer one row in the 248×76 slot; dark `green-950` with a `green-500` border, light `green-50` with a `green-600` border; the finder's dot, the name bold, "found a Set", "+1" (Bricolage 800); `role="status"`; the bot mark after a bot's name. On the finder's own screen "You found a Set" with their own dot. In a Hide scores room no "+1", and none in the page (`scores_visible?`). It takes the status slot from the locked-out panel too, the locked-out viewer keeping SET!'s ring and countdown (187)
- The panel and the big screen's Correct panel carry `.found-set-flash` (5 s, 186): opaque 4 s, fading the last 1 s
- Big screen Correct panel: no cards; "Alex found a Set" (bot mark as built), "+1" as built
- Keep the no-page-scroll rules at 375×667, 667×375 and 1024×640 with 8 players and 18 cards, the panel in place
- Must not touch: the claim border and the deal (186, 187), the other status panel variants, the Wrong and Time's up panels

## Acceptance criteria

- While a found Set shows, no element covers the board on any player screen layout, and the status slot shows the green panel "Alex found a Set" with "+1"; the finder's screen reads "You found a Set"
- In a Hide scores room the panel shows no "+1" and the page source holds none
- A bot's find shows its bot mark in the panel, read as "bot"
- The panel is `role="status"` and fits the portrait, landscape and computer slots without moving SET!, the pill slot or the board
- A locked-out viewer sees the Set found panel with SET!'s lockout countdown still running
- The big screen's Correct panel shows no card, with "Alex found a Set" and "+1"
- With 8 players and 18 cards there is no page scroll at 375×667, 667×375 and 1024×640 while the panel shows
- The `_found_banner` partial no longer exists

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: request specs for the panel's words (finder, other player, bot, Hide scores with no "+1" in the body) and the Correct panel without cards; a system spec for the panel in the three layouts with no element over the board and no page scroll at the three sizes with 8 players and 18 cards; replace the specs that assert the found-set banner.

## Out of scope

- The green border, the frozen board and the deal (187)
- Telemetry: no new user action
- Redrawing or retiring canvas boards

## Comments

Deferred (minor): Keep the found panels' fade on the showing's clock when a screen redraws. Any room update during a found Set's 5 seconds (`UnlockBroadcastJob` ending another player's lockout, `ClearLastDealtJob` after a recent deal) re-renders the player screen's Set found panel and the big screen's Correct panel, which restarts their `.found-set-flash` animation, so the panel is cut off at full opacity when the showing ends instead of fading. Start the fade from the claim's `resolved_at` (for example a negative `animation-delay` the server renders) on both panels, and on any other element that uses `.found-set-flash`. Filed as 191.
