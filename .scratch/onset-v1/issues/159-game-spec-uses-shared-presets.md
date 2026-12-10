# 159: Game spec uses the shared presets helper

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 90. Behind the scenes: `spec/models/game_spec.rb:68` still defines `let(:presets)`, which shadows the shared `presets` helper in `spec/support/presets.rb` that ticket 102 and this ticket's one-home rule left for every spec to use, against CLAUDE.md Testing, "never as a second copy". Delete the `let`, use the support helper, and check no other spec under `spec/` defines `presets` or lists `Player::PRESET_COLORS` again. No behaviour change.

## Comments
