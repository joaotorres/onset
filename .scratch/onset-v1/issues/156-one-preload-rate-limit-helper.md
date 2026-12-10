# 156: One preload helper for the rate limit specs

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Rate limits
Model:
Effort:
Changelog: Behind the scenes: the rate limit, join page, game result and redraw spec helpers each live in one shared place.

## Request

Deferred from 62. Behind the scenes: `spec/requests/bot_rate_limits_spec.rb:15` defines `preload(scope, name, by, n)`, a second copy of the one in `spec/requests/in_game_rate_limits_spec.rb:32`, against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy". Move it into the "rate limits" shared context (`spec/support/requests/rate_limits.rb`), delete both copies, and check no other request spec defines the same helper again, running ticket 101's check for `def` names defined in two spec files. No behaviour change.

## Spec references

No spec change: specs and spec support only, nothing a user would notice. The rule is CLAUDE.md, Testing ("a helper two spec files use lives in `spec/support/` ... never as a second copy"). The behaviour these specs assert stays as SPEC.md has it: Shared: 5. Routes (Rate limits); 8. Join page; Accounts > Claim profile, Stats, Deleting an account; Shared: 8. Views & UX (Player screen 3, Submit).

## Scope

Specs only, under `spec/`. Every helper the def-name check finds copied in two spec files with the same body, not already another ticket's:

- **`preload(scope, name, by, n)`** moves into the "rate limits" shared context (`spec/support/requests/rate_limits.rb`), with its one-line comment from the in-game spec. Delete the copies in the bot rate limits and in-game rate limits request specs. Both already include that context
- **`join_page(code = game.code)`** moves into the "players" shared context (`spec/support/requests/players.rb`). Delete the copies in the claim profile and preferred colors request specs, which both include that context
- **`game_result(user, **attrs)`**, creating a `GameResult` with `mode: "standard"`, `player_count: 2`, `finished_at: Time.current` merged with `attrs`, goes in one module under `spec/support/` included for model and request specs. It replaces `result` in the user deletion model spec and the stats request spec; rename their calls
- **`redraw!(room = game)`**, which marks the status area, clears the claim flash and waits for the redraw, moves to one home for system specs: the "claim submit" shared context's copy and the picks across redraw spec's copy become one module under `spec/support/system/` included for system specs, both callers using it
- Ticket 101's check, run at the end: `grep -rhoE "^ *def [a-z_?!]+" spec | sort | uniq -c | sort -rn` lists every `def` name defined twice or more. Each name left must be in the kept-apart list under Acceptance criteria; any other the build either moves (same body) or lists in Comments with why it stays
- A same-named helper a spec file defines itself would silently replace the included one: remove every local definition the moves replace
- Must not touch: anything under `app/` or `config/`; the layout measuring helpers `css` and `inner_height` (ticket 150)

## Acceptance criteria

- `def preload` appears exactly once under `spec/`, in `spec/support/requests/rate_limits.rb`
- `def join_page` appears exactly once under `spec/`, in `spec/support/requests/players.rb`
- `def game_result` appears exactly once under `spec/`, in `spec/support/`, and no spec file defines `result`
- `def redraw!` appears exactly once under `spec/`, in `spec/support/system/`
- No spec builds a `"rate-limit"` cache key inline: `rate-limit` appears under `spec/` only in the "rate limits" shared context
- After the check, every `def` name defined in two or more files under `spec/` is one kept apart on purpose, because the bodies differ: the 101 list (`join`, `card`, `entry`, `rows`, `pick`, `tile`, `state`, `agree_button`, `status_with`, `card_size`, `add_players`) plus `error`, `field`, `box`, `capture`, `targets`, `row`, `marks`, `names`, `band`, `version_of`, `join_as`, `cookie!`, `rects_now`, `paint`, `add_button`; `css` and `inner_height`, ticket 150's; `fail_claim`, twice in one file; and `self` (class methods, not helpers)
- Every changed spec passes with the same examples as before (no example removed, renamed or marked pending), and each changed spec file runs under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: none new, the existing specs are the check. Run each changed file with `bundle exec rspec <path>` before and after its move, and the whole suite at the end.

## Out of scope

- The layout measuring helpers `css` and `inner_height` (ticket 150, held), the bot room set-up helpers (ticket 154)
- Merging helpers whose bodies differ, such as the two `pick`s for the claim picks endpoint or the login pages' `error` and `field`
- New specs or new assertions
- Any change under `app/` or `config/`

## Comments

Decided: scope adds `join_page`, `result` and `redraw!` to `preload`, because the request asks to run 101's def-name check and these are the copies it finds with the same body that no other ticket covers. Instead of: `preload` only.

Decided: the stats and user deletion specs' `result` becomes `game_result` in a module included for model and request specs, because a bare `result` included for two spec types could be shadowed by a `let` or local of that name. Instead of: keeping the name `result`.

Decided: `redraw!` takes the room as an optional argument defaulting to `game`, so the picks across redraw spec keeps passing its game and the claim submit specs keep calling it bare. Instead of: changing every caller to one form.

Decided: `pick`, `error`, `field` and the other same-named helpers with different bodies stay apart, because each reads a different page or endpoint shape. Instead of: merging them behind options.

Decided: Priority low, because nothing is broken for a user. Instead of: normal.

Decided: Feature Rate limits, ticket 62's, which this is deferred from. Instead of: a new feature name for spec tidying.

Decided: `focused_id` (same body in the remove bot and remove bot focus system specs) moves with `redraw!` into `spec/support/system/page_helpers.rb`, because 101's check finds it copied and no other ticket covers it. Instead of: leaving a second copy.

Built: `panel`, `lock_email` and `classes` are also defined in two files but with different bodies (a CSS selector vs a text node lookup, different lock set-ups, different class collection), so they stay apart like the kept-apart list. `bin/test-all` still names 7 system spec files over 8 s, none one this ticket changed.

Deferred (minor): Use the shared helpers where their bodies are still inlined: `game_result` in `spec/requests/account_deletion_spec.rb` and `spec/system/stats_layout_spec.rb` (include `GameResults` for system specs too, with keyword options for the extra columns the stats spec sets), and `focused_id` in `spec/system/settings_menu/closing_spec.rb`. Grep `spec/` for any other inline `GameResult.create!` or `document.activeElement.id` read of the same shape. Filed as 179.
