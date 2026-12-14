# 175: Remove-bot focus example names match what they assert

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 153. Rename the example in `spec/system/bots/remove_bot_focus_spec.rb` called "moves nothing when the bot goes within 3 seconds, to confirm the lapse is what held it back": it asserts the opposite, that the focus moves to the next bot's remove control when the bot goes within 3 seconds. Check the file's other example names against what each asserts.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
