# 271: Exit the current game from the big screen and go back to the initial screen

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

On the "big screen" there should be a way to exit the current game and go back to the "initial screen".

What exists today, checked at filing: the big screen (`/games/:code`) links to the landing only once the game has ended (**Back to the main screen**, SPEC.md, Leaving after the game), with nothing while the room waits or plays. The TV screen (`/tv/:code`) has no link or control in any state (SPEC.md, TV screen, What it shows), so nothing on it leads back to its start page, `/tv`.

Left to triage: the request does not say whether it means the big screen, the TV screen or both, nor what exiting does to the room for the people still in it.

## Comments
