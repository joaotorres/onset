# 102: One home for the player-screen request spec helpers

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: spec helpers written twice, mostly in the player-screen request specs, now have one copy each.

## Request

Deferred from 100. Behind the scenes: finish one home for the player-screen request spec helpers. `spec/requests/players/no_set_refusal_spec.rb:13` and `spec/requests/players/no_set_countdown_spec.rb:11` each still define `let(:doc)`, a copy of `Screens#doc` (`spec/support/requests/screens.rb:5`), so drop both. Both files, and `spec/requests/players/controller_spec.rb:28`, define `let(:status)` reading `#controller_status` from the current response without a GET, which shadows the shared `Screens#status` (which GETs first) under the same name, against 100's own Decided line on shadowing names: give that reader one home in the "players" context (`spec/support/requests/players.rb`) under a name of its own and use it in all three. `agree_button` is defined in both no-Set files (`no_set_refusal_spec.rb:20`, `no_set_countdown_spec.rb:17`): one home in the same context. Search every request spec for any other `let`/`def` that repeats a `spec/support/` helper's body or shadows its name, and fold those in too. No example added, removed or weakened.

## Spec references

No spec change: specs and spec support only, nothing a user would notice. The specs keep checking what these already decide:

- SPEC.md, 8. Player screen (`/games/:code/controller`) and Shared: 2. Game Rules > Round flow (the No Set countdown and refusal)
- SPEC.md, Shared: 10. Cards and visual system > Palette and Themes, and Shared: 7. Realtime > Hooks that must survive any markup change (broadcast partials render the same whatever the viewer's cookies)
- SPEC.md, 8. Big screen and AI opponent > Adding a bot
- `CLAUDE.md`, Testing (a helper two spec files use lives in `spec/support/`; each file under 8 s)

## Scope

Only files under `spec/`. Each item ends with one definition in `spec/support/`, used by every caller, the file-local copies deleted. A module goes in `spec/support/` with `RSpec.configure { |config| config.include ... }`, as `Screens` and `HostRoom` do; a helper only the "players" shared context's files use lives in that context.

1. **`doc`.** The player-screen files' `let(:doc)` (no-Set refusal, no-Set countdown) and `green_buttons_spec`'s `def page` are copies of `Screens#doc`: they go and their calls use `doc`
2. **The status area of the response already fetched.** One `let` in the "players" context, under a name that is not `status` (such as `shown_status`): `doc.at_css("#controller_status")`, no GET. It must stay a memoized `let`, not a `def`: the countdown file's `pos(node)` finds a node's index by identity, so every node an example compares must come from one parse. Used by `controller_spec` (its board-strip context), `no_set_refusal_spec` and `no_set_countdown_spec`, whose `let(:status)` go and whose `status` calls and the lets built on it (`pill_slot`, `status_slot`, `nodes`, `card_svgs`, `button`, `set_button`, `text_node`, `expect_read_only_board`) read the new name
3. **`agree_button`.** One `def` in the "players" context (the "I agree, no Set" button in the status area read in item 2, matched on its stripped text). The two file-local ones go. The refusal file's `button(label)` and `refuse_button` stay
4. **Copies of `Screens#status` (GET the player screen, then read `#controller_status`).** `ended_spec`'s `end_with` ends with that body: it calls `status` instead. `ready_spec`'s two examples that GET the player screen then parse `#controller_status` inline call `status` once each and keep the node in a local not named `status` (Ruby makes `status = status` read the new, nil local)
5. **A broadcast partial's comparable HTML.** `card_colors_spec` (`normalised` and its `status_with`), `players/controller_theme_spec` (`status_with`) and `games/big_screen_theme_spec` (`targets_with`) each strip the card pattern ids (`/(stripes-\w+)-\h{8}/` to `\1`) and remove `input[name="authenticity_token"]` nodes before comparing renders. One home in `Screens` for each step (or one helper doing both, where every caller does both), used by all three files. `card_colors_spec`'s comparison of joined card SVGs keeps comparing the same SVGs
6. **Setting or deleting a cookie.** `card_colors_spec`'s `cookie!(name, value)` and the `theme ? cookies[:theme] = theme : cookies.delete(:theme)` lines in `controller_theme_spec` and `big_screen_theme_spec`: one `cookie!` in `Screens`, used by all three
7. **`presets`** (`Player::PRESET_COLORS`): defined in the "players" context and again as a `let` in `spec/requests/bots_spec.rb`, `spec/models/bot_spec.rb`, `spec/system/bots/add_bot_look_spec.rb` and `spec/spec_support/create_player_spec.rb`. One definition in `spec/support/`, included for every spec type; the five copies go

`controller_theme_spec`'s `status_with` GETs several times in one example, so it reads `doc.at_css("#controller_status")` fresh after each GET (its `show` call keeps the `200` check), never the memoized let of item 2.

Must not touch: what any example asserts or how many times it renders; the inline `post game_players_path(...)` joins in `before` blocks and examples; inline `Nokogiri::HTML(response.body)` calls inside helpers that read a different node (`byline`, `canonical`, `qr_svgs`, `room_tile`, `join_link`, `band`, `big_screen_link`, `version_of`); `lobbies_spec`'s `html` (it GETs How to play); `display_cookie_renewal_spec`'s `join!` and the rate-limits spec's `join` (ticket 94 kept them apart); `app/`, `config/` and `SPEC.md`.

## Acceptance criteria

- `let(:doc)`, `def page` and `let(:status)` appear nowhere under `spec/`; `def doc` and `def status` appear once each, in `spec/support/requests/screens.rb`
- The no-GET reader of `#controller_status` is one `let` in the "players" shared context, not named `status`, used by `controller_spec`, `no_set_refusal_spec` and `no_set_countdown_spec`
- `def agree_button` appears exactly once under `spec/`, in the "players" shared context
- `at_css("#controller_status")` appears under `spec/requests/` only in `card_colors_spec` and `controller_theme_spec`'s per-GET reads; `ended_spec` and `ready_spec` call `status`
- `stripes-\w+` and `authenticity_token` each appear once under `spec/`, in `spec/support/`
- `cookies.delete` appears under `spec/requests/` only in the one `cookie!` and `waiting_spec`'s `host_game` line
- `let(:presets)` appears nowhere under `spec/`, and `presets` is defined once, in `spec/support/`
- No `expect` is added, removed or loosened (the `200` checks in `show` and the theme specs' `status_with`/`targets_with` stay)
- `git diff --stat` for the build shows only files under `spec/`
- `bin/test-all` names no spec file over 8 s

## Verification

`bin/test-all && bundle exec standardrb`

A refactor of specs, so no new example. Before changing anything, run `bundle exec rspec spec/requests spec/models/bot_spec.rb spec/spec_support/create_player_spec.rb spec/system/bots/add_bot_look_spec.rb` and keep the example count: the same count must pass after.

## Out of scope

- Folding the inline join posts (`post game_players_path(...)` with Alice) into `sign_in_player`
- Replacing other inline `Nokogiri::HTML(response.body)` calls with `doc`
- One join helper for `join!`, `join` and `sign_in_player`
- Helpers written twice in system, model or job specs other than `presets`
- Any change to `app/`, `config/` or `SPEC.md`

## Comments

Decided: the no-GET status reader lives in the "players" context as a memoized `let` under its own name, because the countdown file compares nodes by identity, so they must come from one parse, and `Screens#status` already owns the name for GET-then-read. Instead of: a `def` in `Screens`, which would re-parse on every call.

Decided: `green_buttons_spec`'s `page`, `ended_spec`'s `end_with` tail and `ready_spec`'s two inline GET-then-read lines count as copies of `doc` and `status`, because each repeats a `Screens` body. Instead of: matching by name only.

Decided: the card-pattern-id and authenticity-token stripping in the three theme and card-colors specs, their set-or-delete cookie line, and `presets` (in five files, model and system specs included) are in scope, because the fix covers every helper written twice under the one-home rule in `CLAUDE.md`, Testing, and each is one small helper. Instead of: request-spec copies of `spec/support/` helpers only.

Decided: the inline `post game_players_path` joins (37 in 13 request spec files) stay as they are, because they are calls in `before` blocks and examples, not helpers, and ticket 100 already chose which callers use `sign_in_player`; folding them would change join order against the `let!` players. Instead of: `let!(:me) { sign_in_player }` in every player-screen file.
