# 145: Account name and preferred colors

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Logging in for the first time asks for a name (or alias) to play under and up to 3 preferred colors in order, and joining a room while logged in fills in that name and the first of those colors still free in the room.

Seen on the join page while logged in (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.23.45.png`): "Your name" is empty and the first free color is picked, though the page says "Playing as EMAIL". The owner wants registering to ask for the name and the colors once, so joining needs no typing.

The colors are an order of preference: when another player in the room already has the first, the second is picked, then the third, then the first free color as today.

This reverses ticket 128's decision that a first login creates the account silently with no sign-up step (SPEC Accounts). Accounts made before this ship have no name or colors yet; how they get them is for triage. The name and colors are presumably changeable later, from the stats page or elsewhere; also for triage.

## Comments
