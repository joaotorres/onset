# 180: Add-bot buttons partial takes full: from its callers

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 158. The add-bot buttons partial (`app/views/players/_add_bot_buttons.html.erb`) takes `full:` from its callers (`app/views/games/_add_bot.html.erb`, `app/views/players/controller/_add_bot.html.erb`) instead of calling `game.full?` a second time per render, so the "Room full" note and the disabled buttons always come from one read; drop the `min-w-0 flex-1` the player-screen caller passes in `box:`, which the partial already puts on the form.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
