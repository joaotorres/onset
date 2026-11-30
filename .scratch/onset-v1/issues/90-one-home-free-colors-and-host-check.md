# 90: One home for the room's free colors and for the host check

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 68. Behind the scenes: one home for the room's free colors and for the host check. The first free preset color and "every color taken" are worked out in `Game#add_bot!` and `Game#full?` (`app/models/game.rb`), again in `PlayersController` (`free?`, `first_free_color`, `color_for_rerender` and the room-full check) and a third time in `spec/support/create_player.rb`, which ticket 86 said would call a model method if the bot add brought one: one method on `Game` for the free preset colors, used by all of them, before removing a bot (ticket 48) adds another. `cookies.encrypted[:host_game] == game.code` is written five times (`BotsController#create`, `GamesController` three times, `PlayersController#creator?`): one `host?` beside `host_limit_key` in `ApplicationController`, used by all five, so the bots tickets still open (48, 62, 70) check the host one way. No behaviour changes. The host check touches security.

## Comments
