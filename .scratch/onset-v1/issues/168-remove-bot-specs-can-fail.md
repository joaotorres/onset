# 168: Remove-bot specs that can fail

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 153. Make the remove-bot specs from ticket 153 able to fail. In `spec/system/big_screen_fit/waiting_remove_controls_spec.rb` (truncated bot name), the check takes the pill's last part as the remove control without checking it is one, so a missing control passes as long as the check mark sits inside the pill: find the control by its own selector and assert it exists. In `spec/system/bots/remove_bot_focus_spec.rb`, the "target disabled" example passes with or without the guard in `remove_bot_controller.js`, since a browser ignores `focus()` on a disabled button: drive the branch so the example fails when the guard is removed (for example by spying on the target's `focus` call). Check the other examples in both files for the same kind of assertion that holds whatever the code does.

## Comments
