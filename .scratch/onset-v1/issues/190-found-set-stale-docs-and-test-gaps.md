# 190: Tidy what 187 and 188 left stale and close three test gaps

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 187. Tidy what 187 and 188 left stale, and close three test gaps. The `RESULT_TIME` comment (`app/models/game.rb:7-8`) and `broadcast_picks`' comment (`game.rb:420-421`) still name the found-set banner; the `flash_claim:` local passed to `players/_controller_status` (`Player#broadcast_controller_status`, `Game` at `game.rb:416`, `controllers/show.html.erb:8`) is no longer read, so drop it there and in every caller; SPEC §10's `.found-set-flash` token line names only the big screen's Correct panel, where the player screen's Set found panel uses it too; GLOSSARY.md's Found Set entry says "before the deal replaces them", where on a 15 or 18-card board no cards replace them. Tests: `spec/system/pick_ring/miss_spec.rb:68`, titled "clears after 5 seconds", never checks the clear (check it, or retitle and check it elsewhere); nothing checks the arrival outline on the cards dealt at the end of a showing; nothing checks game over on the screens through the deal that ends the room (the job spec checks `ended` only).

## Comments

Closed 2026-12-14: merged into 227.
