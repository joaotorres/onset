# 159: Game spec uses the shared presets helper

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the specs read the one shared presets helper instead of five copies of it.

## Request

Deferred from 90. Behind the scenes: `spec/models/game_spec.rb:68` still defines `let(:presets)`, which shadows the shared `presets` helper in `spec/support/presets.rb` that ticket 102 and this ticket's one-home rule left for every spec to use, against CLAUDE.md Testing, "never as a second copy". Delete the `let`, use the support helper, and check no other spec under `spec/` defines `presets` or lists `Player::PRESET_COLORS` again. No behaviour change.

## Spec references

No spec change: specs and spec support only, nothing a user would notice. The rule is CLAUDE.md, Testing ("a helper two spec files use lives in `spec/support/` ... never as a second copy"). The presets these specs read stay as SPEC.md has them: Shared: 4. Data Model (`Player`, The 8-player cap; `Game`, `free_colors`) and Shared: 10. Cards and visual system (Visual system, player colors).

## Scope

Specs only, under `spec/`. The one home is the `Presets` module in `spec/support/presets.rb`, included for every spec type. Every `let(:presets) { Player::PRESET_COLORS }` is a second copy of it that shadows it; delete each one, the callers then reading the module's `presets`:

- `spec/models/game_spec.rb`, in the `free_colors` group (the one the request names)
- `spec/models/user_spec.rb`, at the top of the file
- `spec/requests/players/swatch_names_spec.rb`, at the top of the file
- `spec/requests/name_and_colors_spec.rb`, at the top of the file
- `spec/support/system/name_and_colors.rb`, in the shared context, which every name and colors system spec includes

Must not touch: anything under `app/` or `config/`; `spec/support/presets.rb` itself; the specs that read `Player::PRESET_COLORS` directly or pass a single preset hex as a test value (see Out of scope).

## Acceptance criteria

- `let(:presets)` appears nowhere under `spec/`, and `def presets` only in `spec/support/presets.rb`
- `Player::PRESET_COLORS` is listed as its 8 hex values in one spec only, `spec/models/player_spec.rb`, the constant's own test
- Every changed spec passes with the same examples as before (no example removed, renamed or marked pending), and each changed spec file runs under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: none new, the existing specs are the check. Run each changed file with `bundle exec rspec <path>` before and after the deletion (for the shared context, the system specs under `spec/system/name_and_colors/`), and the whole suite at the end.

## Out of scope

- Rewriting the direct reads of `Player::PRESET_COLORS` in specs (pick ring, caller shades, dark contrast, bot and cookie specs and others) to `presets`: they read the constant, not a copy of it
- Single preset hex literals used as a test value, such as `"#E74C3C"` in `sign_in_player`
- The constant's own test in `spec/models/player_spec.rb`, which lists the 8 hex values on purpose
- New specs or new assertions; any change under `app/` or `config/`

## Comments

Decided: scope covers all five `let(:presets)` copies (game, user, swatch names, name and colors request specs and the name and colors system shared context), because each shadows the same support helper and the request asks to check every spec. Instead of: the game spec's copy only.

Decided: direct reads of `Player::PRESET_COLORS` and single hex test values stay, because they read the constant rather than copy it, and swapping ~20 files to `presets` is churn with nothing gained. Instead of: replacing every direct read with `presets`.

Decided: Priority low, because nothing is broken for a user. Instead of: normal.

Decided: Feature AI opponent, ticket 90's, which this is deferred from. Instead of: a new feature name for spec tidying.
