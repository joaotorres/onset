# 167: One script helper each for the inside-the-play-area and no-page-overflow checks

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 161. Behind the scenes: the inside-the-play-area check is written three times in `spec/support/system/play_area_fit.rb` (`expect_inside_board` in Ruby, and the loops in `waiting_misfits` and `ended_misfits` in JavaScript), and the no-page-overflow check twice (`card_misfits` there and `spec/support/system/window.rb`). Give each one script helper the others call. No behaviour change.

## Comments
