# 193: Skip the join form for a logged in player with a saved name and colors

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

Once a logged in player has already picked a name and color preference, can we skip the screen where you would enter the name and the color and hit "Join"? Instead it should go straight to the next screen and also allow the user to change name and color settings on the "Settings" menu.

## Comments

Design gap: SPEC (8. Join page; Accounts, Name and colors, Where an account shows) always shows the join form to a logged-in User without a Player in the room, prefilled; nothing decides a skip. Questions:
1. What counts as saved: `last_player_name` present and at least one preferred color, or a name alone (falling back to the first free color in preset order)?
2. Where does the skip happen: the join page's GET auto-joins and redirects to the player screen, or a one-tap "Join as NAME" in place of the form (as Continue as NAME is)? A GET that creates a Player changes state on a link or QR scan, prefetches included.
3. When the auto-join is refused (name already in the room, none of the preferred colors free, room full, game already started, join rate limit), what shows: the normal prefilled form with the error, or something else? With no preferred color free, does it join with the first free color in preset order or stop at the form?
4. The creator after **Start a game**: skip too? The **Use this screen as the big screen instead** link sits under Join on the join page; skipping the page would lose it. Does it move (and where), or does the creator's browser keep the form?
5. How does a player who wants a different name or color for this one room get the form back (a "Change" link on the player screen's Waiting state, or none)?
6. "Change name and color settings on the Settings menu": SPEC (8. Settings menu) defines that menu as per-browser display choices, "Stored per browser, never on the player" (GLOSSARY), and the name and colors page is reached from the stats page's **Change name and colors**. Is this a link in the settings menu to `/account/edit` (logged in only, on which screens, game screens included?), inline name and color fields in the menu, or should the account links gain it instead? Does a change made mid-room also change the Player already in the room, or only the next join?
7. Telemetry: a new event for an automatic join (e.g. `player_joined` with an `auto` property) and for opening the page from the menu, or none (§17)?
