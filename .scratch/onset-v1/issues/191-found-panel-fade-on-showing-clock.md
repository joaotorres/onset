# 191: Found panels' fade keeps the showing's clock on redraw

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 188. Keep the found panels' fade on the showing's clock when a screen redraws. Any room update during a found Set's 5 seconds (`UnlockBroadcastJob` ending another player's lockout, `ClearLastDealtJob` after a recent deal) re-renders the player screen's Set found panel and the big screen's Correct panel, which restarts their `.found-set-flash` animation, so the panel is cut off at full opacity when the showing ends instead of fading. Start the fade from the claim's `resolved_at` (for example a negative `animation-delay` the server renders) on both panels, and on any other element that uses `.found-set-flash`.

## Comments
