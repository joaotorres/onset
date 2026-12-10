# 157: One host-player check in the views

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 70. Behind the scenes: "is this the host player" is written as `game.host_player_id == player.id` in `app/views/players/_controller_status.html.erb:43` and `app/views/players/controller/_roster.html.erb:3`, while `Player#host?` (`app/models/player.rb:53`) says the same and only its own spec calls it. It also shares its name with `ApplicationController#host?(game)`, the cookie check, which means something else, and GLOSSARY.md (about line 53) says to avoid "host player". Make the views call one method on the player, rename it so the two checks cannot be confused, and search `app/` for any other copy of the comparison. No behaviour change.

## Comments
