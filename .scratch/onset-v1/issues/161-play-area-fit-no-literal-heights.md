# 161: Play area fit helper reads the height steps from one place

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 112. Behind the scenes: ticket 101's criterion is "No literal list of height steps under spec/", yet `spec/support/system/play_area_fit.rb:128` (`join_link_style_misfits`) hard-codes the 1010, 900 and 768 steps (`height >= 1010 ? 32 : ...`) that `HeightSteps` already reads from the stylesheet, and the 13.8px tile cap is asserted in two places in the same file (about lines 109 and 164). Read the steps from `HeightSteps`, assert the cap once, and check every other `spec/support/system/` file for a literal height-step list or a repeated cap. No behaviour change.

## Comments
