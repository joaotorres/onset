# 89: Render and broadcast no player screen for a bot

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 68. Behind the scenes: render and broadcast no player screen for a bot. `Game#broadcast_lobby_state` and `Game#broadcast_game_state` (`app/models/game.rb`) render `players/controller_status` for every player and send it to `player:<id>`, and `Player#broadcast_controller_status` does on every update of a player (a score, a lockout) and from `UnlockBroadcastJob`; a bot has no screen (SPEC §17), so each of its renders goes to a stream nobody holds, up to 7 a broadcast in a room of bots, and once the bots play (ticket 69) every bot's score write adds its own. Skip bots in each per-player broadcast, with a spec that a bot's stream gets nothing and a person's still gets everything.

## Comments
