# 266: Create a room from the TV screen with one press, hosted by the first person to join

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Create a room from the TV screen with one press, hosted by the first person to join. The user tried `/tv` in the TV's browser version and finds typing a code with the remote clumsy: the aim is as little typing on the TV as possible.

Settled with the user on 2026-12-25:

- `/tv` opens with a **Create a room** button already focused, so one press of the remote's OK creates the room and shows its QR and code. The code form stays below it, for rooms created elsewhere. This replaces 257's decision that Room code takes focus as `/tv` opens; after "Room not found" the field may still take it.
- It works in Chromium 69, as the rest of the TV screen does, so creating a room from there is open to old browsers. Opening `/tv` alone creates nothing.
- The TV is not the host. The first person to join the room becomes its host, on their own device, with the host's controls. Today the host is the browser that created the room (its `host_game` cookie).
- Starting stays as it is: the ready vote starts the game and the Play again vote restarts it. No Start game on the TV.
- The game options (Standard or First to 5, Win by 2, Hide scores, Deck levels) are picked by the host on their own phone while the room is waiting. Changing them after the room is created is new. The TV has no option controls. Chosen over two buttons on the TV (Standard, First to 5) and over a room that is always Standard.
- SPEC's TV screen section says the screen "shows a room and controls nothing": this changes that for creating a room only.

## Comments
