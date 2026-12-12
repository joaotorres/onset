# 209: The big screen's ended state on small windows

Status: deployed
Kind: visual
Blocked by: 206
Priority: high
Feature: Page layout
Model:
Effort:
Changelog: On a phone or a tablet the big screen's game over view fits: the winner's headline, the podium, Play again and Back to the main screen, with no scrolling.

## Request

Split from 205. On a phone or a tablet the big screen's game over view fits: "Game over", the winner's headline sized to the width with the name cut by an ellipsis only as a safeguard, the 2-1-3 podium with its bars, ranks, ★, names and points, Play again, and Back to the main screen under it, with the room tile and the scoreboard in score order in the landscape right column. The owner's sheet row it fixes: "Big screen: ended".

## Spec references

- SPEC 8. Big screen: Ended; Small windows (every part stays, no page scroll, names cut with an ellipsis, the 14rem podium columns being the wide layout's number); Fit (the podium's names on one line)
- SPEC Leaving after the game (Back to the main screen on every big screen)
- Design system v22: Shared: Rules added in v22 (names on one line, the ended headline's size `min(32px, (100vw − 24px) / 18)` in portrait and `min(32px, play width / 18)` on L1; the band's empty box); Screens > Big screen (Small windows, the parts: Ended; Small windows, Fit, ended); Components > Back to the main screen link, Bot mark
- Boards: `small-big-ended-p-light` (375×667, "MAXIMILIANO WOLFGANG wins", the winner's podium name cut)

## Scope

- The ended branch of `app/views/games/_board.html.erb`: on small windows (206's variants) "GAME OVER" 12px on 16px at 0.3em; the headline at weight 800 on a 1.05 line, the name on its own line then "wins", sized by width as above; the podium 2-1-3 with 8px gaps, bars 96, 72 and 56px in portrait (64, 48 and 36px on L1; L2 and L3 take the P2 sizes), rank 22px white, ★ 18px (16 on L1), name 16px bold (14px on L1) on one line with an ellipsis and the bot mark in full, "N pts" 13px (12px on L1); Play again 44px full width in portrait (40px on L1); "Back to the main screen" 15px on a 24px box, 4px under it
- A tie ("It's a tie", ranks #1 #1, no ★) and a bot winner (the bot mark) at the same sizes
- The same markup for every viewer (shared broadcast target): sizes by CSS only
- Must not touch: the ended view from 1280×720 up (every `spec/system/big_screen_fit/ended_*` spec stays green), the player screen's game over

## Acceptance criteria

- At 360×640, 375×667, 390×844, 640×800, 768×1024, 640×360, 667×375, 844×390, 1280×600 and 1024×768, in dark and light, ended with 8 players and a 20-character winner: no page scroll, nothing overlaps, "Game over", the headline, all three podium places, Play again and Back to the main screen show in full inside the state area
- The winner's headline takes at most two lines (the name, then "wins"); a podium name takes one line and ends in an ellipsis where it is wider than its column, the bot mark and points showing in full
- A tie and a bot winner fit the same way
- Play again restarts the room and Back to the main screen goes to `/`, as from 1280×720 up
- In landscape the right column shows the room tile and the scoreboard in score order

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: `spec/system/big_screen_small/ended_spec.rb`: no page scroll and every part inside the state area across the windows above with a 20-character winner, a tie and a bot winner; the headline's line count and the podium name's ellipsis. Then run `bin/screens` and look at every big screen row and the settings menu row at the four phone viewports in `tmp/screens/index.html`, the check the request asks for once 206 to 209 are built.

## Out of scope

- The layouts, the band's collapse and the room tile (206)
- The waiting view (208), the band panels (207)
- Any change from 1280×720 up

## Comments

Decided: Play again and the podium take the state area's full width but at most 42rem + 16px (the wide podium's three 14rem columns and gaps), so on L2 and L3 (932px of play area at 1280×600) the button is not a 932px bar; at every phone and tablet width the cap is not reached, so it is full width there. Instead of: the full play width on every small window.

Decided: the sizes v22 does not name: the headline 8px under "Game over", the podium and Play again 16px under what is above (4px and 12px on L1), from the Fit, ended arithmetic; the rank stays 22px on L1 with 6px over it in the 36px bar; the podium bot mark 14px (12px on L1); Play again 18px display bold, radius 12. Instead of: other gaps summing to the same fit.

Decided: the landscape scoreboard's grid column is `minmax(0, 1fr)`, because with an implicit auto column (build 206) a 20-character capitals name ("MAXIMILIANO WOLFGANG") pushed every row 3px past the right column at 640×360; the fix is in the shared landscape rule, so playing and waiting gain it too. Instead of: a ticket of its own.

Deferred (minor): SPEC §8 Big screen, Fit says the winner's name is never cut in the headline, with no window range, while the Small windows bullet and 209 cut it with an ellipsis there. Scope that Fit sentence to windows from 1280×720 up. Filed as 211.
