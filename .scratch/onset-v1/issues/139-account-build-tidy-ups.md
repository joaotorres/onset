# 139: Account build tidy-ups

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 133. tidy-ups left by the account builds. In `app/controllers/players_controller.rb` the comment "SPEC.md, §8 Join page: the host browser's newest player is the host player..." is glued onto the end of the `current_user&.update!(last_player_name: ...)` line; it goes back on a line of its own above the host line. GLOSSARY.md's Account and Stats entries list `_Avoid_: Profile` while SPEC Accounts has a `### Claim profile` heading: the glossary and SPEC agree on one word.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
