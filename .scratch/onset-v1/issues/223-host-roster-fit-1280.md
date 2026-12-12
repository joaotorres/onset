# 223: All 8 host roster rows fit at 1280x800

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 213. On the host's player screen Waiting at 1280×800, with 8 players (the host and 3 bots among them) and both option lines, all 8 roster rows show with no scroll inside the roster, as 213's criterion and DESIGN v23's fit ask; 213 left it until 214's top row and 218's 36px add-bot row were built, and both now are, but no spec checks it (`spec/system/waiting_invite/qr_on_screen_fit_spec.rb` checks only the invite, `eight_players_tall_spec.rb` a guest's room). Add the check beside `eight_players_tall_spec.rb` and, if the roster still falls short, trim the roster column's parts within DESIGN v23 until it fits, keeping no page scroll at 1024×720 and 1280×800.

## Comments
