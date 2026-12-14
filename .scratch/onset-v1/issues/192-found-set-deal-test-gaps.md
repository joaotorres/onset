# 192: Close the test gaps 189's deal left and fix its comment

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 189. Close the test gaps 189's deal left and fix its comment: add an 18-card board example to `spec/jobs/clear_claim_flash_job_spec.rb` asserting the other 15 keep their order after a found Set (189's criteria name it; only the 15-card case is tested), add an assertion to the `#resolve_no_set!` specs in `spec/models/game_spec.rb` that the drawn cards land at the end of `board` (189's last criterion; today only sizes, deck and `last_dealt` are checked), and reword the comment above the board rebuild in `Game#deal_found_set!` so it does not say "No other card moves" where, on a 15 or 18-card board, cards after a closed-up slot do shift.

## Comments

Closed 2026-12-14: merged into 227.
