# 157: One host-player check in the views

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: one method decides which player screen shows the bot controls.

## Request

Deferred from 70. Behind the scenes: "is this the host player" is written as `game.host_player_id == player.id` in `app/views/players/_controller_status.html.erb:43` and `app/views/players/controller/_roster.html.erb:3`, while `Player#host?` (`app/models/player.rb:53`) says the same and only its own spec calls it. It also shares its name with `ApplicationController#host?(game)`, the cookie check, which means something else, and GLOSSARY.md (about line 53) says to avoid "host player". Make the views call one method on the player, rename it so the two checks cannot be confused, and search `app/` for any other copy of the comparison. No behaviour change.

## Spec references

No behaviour change. SPEC.md, Shared: 4. Data Model, `Player` **Methods**: `host?` now reads `shows_bot_controls?`, with what it means, committed with this triage. The behaviour stays as SPEC.md has it: 4. Data Model, `host_player_id`; 8. Player screen (1. Waiting); AI opponent > Adding a bot, Removing a bot. GLOSSARY.md, Host (avoid "host player"): unchanged.

## Scope

- `app/models/player.rb`: rename `Player#host?` to `shows_bot_controls?`, the same comparison (`game.host_player_id == id`), with a one-line comment saying it only picks the player screen that shows the bot controls and is not `ApplicationController#host?(game)`
- `app/views/players/_controller_status.html.erb` (the add-bot row's `render ... if`) and `app/views/players/controller/_roster.html.erb` (`remove = ...`): call `player.shows_bot_controls?` instead of comparing `game.host_player_id == player.id`; update the comments above each that say "found through host_player_id" to name the method
- `spec/models/player_spec.rb`: the `#host?` examples become `#shows_bot_controls?`, same two cases
- Before finishing, grep `app/` for `host_player_id` and `host_player`: outside the model method, only the `belongs_to`, the write in `PlayersController#create` and comments may remain. Grep `app/` and `spec/` for `.host?` with no argument: none
- Must not touch: `ApplicationController#host?(game)` and its callers, `PlayersController`'s `host_player_id` write, the `is_creator` event property, `Game`'s `host_player` association, any markup or what any screen shows, and the `_add_bot` partials beyond the one `render` line (ticket 158's)

## Acceptance criteria

- `Player#host?` no longer exists; `Player#shows_bot_controls?` is true exactly for the player `game.host_player_id` names
- No view under `app/views/` compares `host_player_id` with a player's id; both the add-bot row and the roster's remove controls are decided by `player.shows_bot_controls?`
- The comparison `host_player_id == ` appears once under `app/`, in `Player#shows_bot_controls?`
- The host player screen, add bot and remove bot specs pass unchanged (same examples, none edited): the host's own player screen still shows the add-bot control and remove controls, other player screens still do not
- `spec/models/player_spec.rb` covers `shows_bot_controls?` true and false

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: rename the two `#host?` examples in `spec/models/player_spec.rb` to `#shows_bot_controls?` and see them fail, then rename the method. The existing request and system specs for the add-bot row and the remove control are the check that the views behave as before.

## Out of scope

- Renaming `ApplicationController#host?(game)`, the `host_player_id` column or the `host_player` association
- Any change to who sees the bot controls, or to the host cookie check
- The shared add-bot button partial (ticket 158)

## Comments

Decided: the method is named `Player#shows_bot_controls?`, because SPEC 4 says `host_player_id` "only tells which player screen shows the bot control" and the glossary says to avoid "host player", so the name says what it decides and cannot be read as the cookie's `host?(game)`. Instead of: `host_player?` or `joined_from_host_browser?`.

Decided: SPEC.md 4. Data Model's `Player` methods list renames `host?` to `shows_bot_controls?` with a line on what it means, because that list names every public method. Instead of: leaving the spec naming a method that no longer exists.

Decided: the search of `app/` found only the two view comparisons the request names; `app/javascript`, models, jobs and controllers hold no other copy (`PlayersController` only writes the column, `ApplicationController#host?(game)` is the cookie). Instead of: a wider scope.

Decided: not blocked by 158, because 158 changes the `_add_bot` partials' contents and this changes only the line that renders the host player screen's one. Instead of: ordering them.

Decided: Priority low, because nothing is broken for a user. Instead of: normal.

Decided: Feature AI opponent, ticket 70's, which this is deferred from. Instead of: a new feature name.
