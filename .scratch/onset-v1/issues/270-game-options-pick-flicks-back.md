# 270: A pick in the Game options sheet never flicks back to its old choice

Status: held
Kind: behavioural
Blocked by:
Priority:
Hold: surplus
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 267.

In the Game options sheet, a pick the server has just taken can show its old choice again for a moment. Every room update puts all four options on the sheet (`buttonTargetConnected` in `game_options_controller.js`), so one sent before the pick, by a join or by another pick just before it, that lands after the pick's `204` shows the option as it was, until the pick's own update. Solid Cable polls every 0.1 s in production, so an update can come after a later answer. The room itself is right. First reproduce it with a system spec that holds an earlier update back until after the pick's answer.

## Comments
