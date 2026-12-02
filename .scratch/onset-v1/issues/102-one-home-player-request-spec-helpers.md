# 102: One home for the player-screen request spec helpers

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 100. Behind the scenes: finish one home for the player-screen request spec helpers. `spec/requests/players/no_set_refusal_spec.rb:13` and `spec/requests/players/no_set_countdown_spec.rb:11` each still define `let(:doc)`, a copy of `Screens#doc` (`spec/support/requests/screens.rb:5`), so drop both. Both files, and `spec/requests/players/controller_spec.rb:28`, define `let(:status)` reading `#controller_status` from the current response without a GET, which shadows the shared `Screens#status` (which GETs first) under the same name, against 100's own Decided line on shadowing names: give that reader one home in the "players" context (`spec/support/requests/players.rb`) under a name of its own and use it in all three. `agree_button` is defined in both no-Set files (`no_set_refusal_spec.rb:20`, `no_set_countdown_spec.rb:17`): one home in the same context. Search every request spec for any other `let`/`def` that repeats a `spec/support/` helper's body or shadows its name, and fold those in too. No example added, removed or weakened.

## Comments
