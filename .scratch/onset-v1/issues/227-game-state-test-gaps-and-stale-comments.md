# 227: Game state tests: room end with a deleted User, found-set deal and bot level gaps, stale comments

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

One build for four held follow-ups that close test gaps around game state and drop what earlier builds left stale, combined by the owner's backlog triage on 2026-12-14. Each original ticket's `## Request` has the detail.

- 152: a room holding a Player whose User is deleted ends through the real paths (the deal that empties the deck, a quick-mode player reaching 5), plus a request spec for a join whose User is deleted after `current_user` loads. See 152-orphan-player-room-end-specs.md
- 190: drop the dead `flash_claim:` local and every caller's pass of it; fix the stale found-set banner comments in `app/models/game.rb`, SPEC §10's `.found-set-flash` line and GLOSSARY's Found Set entry; close three test gaps (the miss clear, the arrival outline after a showing, game over through the ending deal). See 190-found-set-stale-docs-and-test-gaps.md
- 192: an 18-card found-set deal example, an assertion that `#resolve_no_set!`'s drawn cards land at the end of `board`, and a corrected comment in `Game#deal_found_set!`. See 192-found-set-deal-test-gaps.md
- 201: a spec that changing a waiting bot's level leaves a logged-in User's saved `bot_level` unchanged. See 201-bot-level-change-keeps-saved-choice-spec.md

## Comments
