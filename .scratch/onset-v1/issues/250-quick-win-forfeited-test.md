# 250: Test quick_win? with a forfeited third player

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 242. Test `Game#quick_win?` with a forfeited third player, as acceptance criterion 3 asks ("false at 6-5 when a third player (a bot, or a forfeited player once 246 is built) has 5"): spec/models/win_by_two_spec.rb covers the bot only, and no spec combines a forfeit with Win by 2.

## Comments
