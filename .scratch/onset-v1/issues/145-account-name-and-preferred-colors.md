# 145: Account name and preferred colors

Status: needs-triage
Kind: visual
Design gap: yes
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

Design gap: SPEC says the opposite of this request today (Accounts, Login: "No passwords and no sign-up step ... a User is an email and nothing more"), and no sentence decides the new screens, so the design pass cannot draw them until triage writes them. (1) The step: after a first right code or login link, is there a new form page (its route, its title and lines) before the return address, and can the player skip it? Does a login link land there too? (2) The name: the same rules as a Player's name (§4: required, max 20) or optional? Is it a new `users` column or `last_player_name` (§4 Account tables), and does a join with a changed name still write it back (Accounts, Claim profile)? (3) The colors: 0 to 3 or exactly 3 of the 8 preset colors (§10 Palette), no repeats? How is the order picked on the page (tap order with a 1, 2, 3 mark on each swatch, or three separate pickers), and how is a pick undone? Shown in the player's card colors setting (Classic or Color-blind)? (4) The join page: the name prefilled from it, and the color selected is the first preferred one free in the room, then the next, then the first free in preset order (§8 Join page). Does the preference also apply when the chosen color was taken between render and submit, which today selects the next free color after it? (5) Accounts made before this ship, with no name or colors: asked at their next login, on their next visit to any page, or never, the join page keeping today's prefill until they set them somewhere? (6) Changing them later: where (the stats page, a new account page), with what route and what words? (7) A guest Player claimed at the first login (Accounts, Claim profile, At login): does its name and color prefill the step?
