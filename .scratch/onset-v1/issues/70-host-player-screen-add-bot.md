# 70: The host adds bots from their own player screen

Status: done
Kind: visual
Blocked by: 68, 90
Priority: normal
Feature: AI opponent
Model:
Security: yes
Effort:
Changelog: The host can add an Easy, Medium or Hard bot from their own phone's waiting screen, with no big screen needed.

## Request

Split from 47 (AI opponent the host can add from the lobby): the add-bot control on the host's own waiting player screen, so a person alone can add a bot with no big screen, found through `host_player_id`.

## Spec references

- SPEC.md, AI opponent > Adding a bot (Who, Levels, Accessible names, Telemetry)
- SPEC.md, Shared: 4. Data Model > `Game` (`host_player_id`), `Player` Methods (`host?`)
- SPEC.md, 8. Join page (joining from the host browser records `host_player_id`, granting nothing else)
- SPEC.md, 8. Player screen (1. Waiting: the add-bot control on the host's own screen, the no-page-scroll sizes)
- SPEC.md, Shared: 7. Realtime > Hooks that must survive any markup change (`#controller_status`)
- SPEC.md, Shared: 17. Telemetry > Custom events (`bot_added` from the host's player screen)
- docs/design-system.md v8: Components > Add-bot control (Player screen, Focus, Disabled); Screens > Player screen, Waiting (Host's screen, Host alone)
- Boards (canvas in docs/design-handoff.md, row "11 · Bots"): bot-waiting-p-alone-light, bot-waiting-p8-dark, bot-waiting-l7-dark, bot-waiting-c7-light

## Scope

- **`host_player_id`**: set when a player joins from the browser holding the room's `host_game` cookie; a later join from that browser points it at the newer player. It only decides which player screen shows the control: `POST /games/:code/bots` still checks the cookie (ticket 68). This replaces ticket 08's "the creator is not the host player" expectation, which SPEC §4 and §8 Join page now reverse
- **The control on the host's waiting screen**: one row right under the roster, before the invite, as DESIGN v8 draws it in portrait, landscape (in the roster column) and computer (inside the roster panel): "Add a bot" in a fixed label column, then Easy, Medium and Hard. Each tap posts one add at that level (68's route) and sends `bot_added` with the level. Disabled with "Room full" under the label when every color is taken, tied by `aria-describedby`. Group and button accessible names per SPEC Adding a bot
- Rendered inside `#controller_status` from `host_player_id`, never from the viewer's cookie, since the partial is rendered for broadcasts with no request; so it appears, disables and goes with each room update and is gone once play starts
- Other players' screens show no add-bot row: the roster runs straight into the invite
- Must not touch: the add route and its rules (68), the bots' play (69), removing a bot (48), the big screen

## Acceptance criteria

- A player who joins from the host browser becomes the room's `host_player_id`; a player joining from any other browser does not change it
- The host's waiting player screen shows the add-bot row under the roster in portrait, landscape and computer; no other player's screen shows it
- Alone in the room, the host taps Easy and "Easy bot" appears in the roster with its mark and ✓, and I'm ready replaces "Waiting for more players to join…", with no reload and no big screen open
- With every color taken the three buttons are disabled and "Room full" shows under "Add a bot", with `aria-describedby` pointing to it
- Once play starts the row is gone
- A request to add a bot from a browser without the `host_game` cookie still answers `403`, even from the player that `host_player_id` names (the cookie is the check, not the column)
- With 8 players in portrait, and 7 in landscape and computer, the host's waiting screen has no page scroll at 375×667, 667×375 and 1024×640, with the invite and the add-bot row
- A tap sends `bot_added` with its level
- In both themes the row takes DESIGN v8's values (spot checks: the raised buttons, the disabled gray, the focus outline)

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Request specs for joining: from the host browser sets `host_player_id`, from another browser leaves it (replace the spec that expects the creator not to be the host player)
- View or request specs that `#controller_status` renders the row for the host player only, disabled at 8 players
- System specs: the host alone adds a bot from the player screen; the no-page-scroll sizes in the three layouts

## Out of scope

- Remove controls on roster rows (48)
- Any other host power on the player screen (Start game, Play again stay the big screen's)
- Changing the add route, its checks or its limits (68, 62)

## Comments

Decided: split from 47 as its third child, blocked by 68, because it reuses 68's route and rules and only adds the player screen's place for the control. Instead of: folding it into 68, which would not fit one session with the play rules.

Decided: Security yes, because it sets which player stands for the host browser, so who sees a host-only control, though the server's check stays the cookie. Instead of: no flag.

Decided: a later join from the host browser repoints `host_player_id` at the newer player, because the browser holds one player cookie, so its newest player is the screen the host is looking at. Instead of: keeping the first.

Triage 88, 2026-11-30: SPEC Shared: 7 Hooks now says every button inside a hook root carries a stable `id` so it keeps the keyboard focus through a redraw (Keyboard focus survives a redraw). The row's three buttons each take one, unique on the page; if ticket 88 is built first, its id spec over `#controller_status` fails until they have them.

Triage 90, 2026-11-30: blocked by 90, which puts the host check in one `ApplicationController#host?(game)` and the room's free colors in `Game#free_colors`. Setting `host_player_id` on a join from the host browser uses `host?`, not a sixth copy of the cookie comparison, and the row's Room full reads `Game#full?`.

Deferred: Behind the scenes: `spec/system/bots/host_player_screen_spec.rb` defines `expect_no_page_scroll`, a second copy of the helper in `spec/support/system/waiting_invite.rb` (same body), against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, never as a second copy". Move the helper to one module in `spec/support/system/` that both specs use (the page-scroll helpers beside `page_scroll` in `spec/support/system/window.rb` are the natural home), delete both copies, and check no other system spec defines it again. No behaviour change. The deep review 20261202-205336 found the same assertion written inline in four more places: `spec/system/bots/remove_bot_fit_spec.rb:22`, `spec/support/system/big_screen_theme.rb:29`, `spec/support/system/bots_play_fit.rb:38` and `spec/support/system/game_over_standings.rb:27`. Use the one helper in all six.

Decided: the duplicate helper is a Deferred follow-up from the quick review 20261202-204819 and widened by the deep review 20261202-205336 to its four inline copies, because it is a plain fix with no user-visible change. Instead of: a pending decision.

Deferred: Behind the scenes: "is this the host player" is written as `game.host_player_id == player.id` in `app/views/players/_controller_status.html.erb:43` and `app/views/players/controller/_roster.html.erb:3`, while `Player#host?` (`app/models/player.rb:53`) says the same and only its own spec calls it. It also shares its name with `ApplicationController#host?(game)`, the cookie check, which means something else, and GLOSSARY.md (about line 53) says to avoid "host player". Make the views call one method on the player, rename it so the two checks cannot be confused, and search `app/` for any other copy of the comparison. No behaviour change.

Decided: the host-player comparison is a Deferred follow-up from the deep review 20261202-205336, because it is a plain fix with no user-visible change. Instead of: a pending decision.

Deferred: Behind the scenes: the add-bot button (its ids, accessible name, `aria-describedby`, `add-bot#track`, disabled look and "Room full" state) is written in both `app/views/games/_add_bot.html.erb` and `app/views/players/controller/_add_bot.html.erb`, while ticket 48 gave the remove control one shared partial. Extract one button partial that both screens render, and check every other place the two screens repeat a bot control's markup (the roster rows and the bot pills). No behaviour change on either screen.

Decided: the doubled add-bot markup is a Deferred follow-up from the deep review 20261202-205336, because it is a plain fix with no user-visible change. Instead of: a pending decision.
