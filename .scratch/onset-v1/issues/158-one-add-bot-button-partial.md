# 158: One add-bot button partial

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 70. Behind the scenes: the add-bot button (its ids, accessible name, `aria-describedby`, `add-bot#track`, disabled look and "Room full" state) is written in both `app/views/games/_add_bot.html.erb` and `app/views/players/controller/_add_bot.html.erb`, while ticket 48 gave the remove control one shared partial. Extract one button partial that both screens render, and check every other place the two screens repeat a bot control's markup (the roster rows and the bot pills). No behaviour change on either screen.

## Comments
