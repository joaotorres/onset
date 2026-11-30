# 88: Add-bot buttons keep the keyboard focus after the room redraws

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 68. On the big screen, the add-bot button a keyboard user pressed keeps the focus once the bot is added, so three bots take three presses and no walk back through the page. The add's own broadcast replaces `#room_tile`, and every join does too (`Game#broadcast_lobby_state`), and Turbo gives the focus back after a stream render only to an element with an `id`; the three buttons in `app/views/games/_add_bot.html.erb` have none, so the focus falls to the page and DESIGN v8's focused state is lost after one add. Give each button a stable `id`. The same holds for every control that sits in a region its own action replaces: the host's player screen add-bot row (ticket 70) and the remove control (ticket 48) get the same treatment by whichever is built last. Read from Turbo's source (`withPreservedFocus`), not seen in a browser: reproduce it in a system spec first, and close this as already covered if the focus stays.

Conflicts with: 48, 70

## Comments

Decided: file it on its own with `Conflicts with: 48, 70` (Both), because it asks the same focus treatment of controls those open tickets build, so triage settles which ticket carries each control. Instead of: merging it into 70 or 48, which would fold a deferral back into tickets it was left out of.
