# 153: Specs for ticket 48's uncovered remove-bot criteria

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 48. Behind the scenes: three of this ticket's criteria have no spec. (1) "on the big screen at 1280×800 and 1280×720 with 8 long-name players the pills, the remove controls and the add-bot control sit inside the play area, each remove control at least 24×24": `spec/system/bots/remove_bot_fit_spec.rb` covers only the host's player screen, and the big screen fit specs (`waiting_long_names_spec.rb`, `waiting_pills_spec.rb`) never look at `[id^=remove_bot_]`, so "the remove control always shows in full" (SPEC §8 Fit) is unasserted on a truncated pill. (2) "in both themes the control takes DESIGN v10's values": no spec reads the remove control's colors, as the add control and the host row have look specs. (3) `app/javascript/controllers/remove_bot_controller.js` has no test for its 3-second lapse, its "the user moved the focus" branch or its "target disabled" branch. Write the specs, one per criterion, on the big screen and the host's player screen, in both themes, and check the add-bot control's specs for any other criterion of the same kind with no assertion. No behaviour change.

## Comments
