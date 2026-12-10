# 193: Skip the join form for a logged in player with a saved name and colors

Status: needs-triage
Kind: visual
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

Gap settled by triage, 2026-12-10, with the owner's answers 2, 4, 8: SPEC Accounts, Joining straight in (new); §5 Routes (join page GET, Rate limits, Joining); 8. Join page; 8. Settings menu; Accounts, Where an account shows and Name and colors; §17 Custom events (`player_joined`); GLOSSARY Settings menu and Preferred colors.

Decided: the join page joins straight in on every opening, links from other websites included, because the owner chose it (answer 2). Instead of: joining only when opened directly or from Onset, or a one-tap Join as NAME.

Decided: the creator after Start a game joins straight in too and loses the Use this screen as the big screen instead link, keeping the waiting screen's Show on a big screen, because the owner chose it (answer 4). Instead of: the creator keeping the form, or a big-screen start on the landing.

Decided: the settings menu gets a Name and colors link for a logged-in browser on the landing, How to play, the join page, the stats page and the delete account page, returning to the page it was pressed on, a change applying from the next join, because the owner chose it (answer 8). Instead of: the link on the game screens too, or a change that also renames the Player in the room.

Decided: saved means `last_player_name` set and at least one preferred color, because the request says "a name and color preference". Instead of: a name alone, with the first free preset color.

Decided: a prefetch (`Sec-Purpose: prefetch` or Turbo's `X-Sec-Purpose: prefetch`) gets the page and joins nothing, because a hover or a speculative load is no opening. Instead of: joining on any GET.

Decided: a refused straight-in join shows the prefilled join page with the error a refused Join gives (name taken, room full, game started, rate limit), and with none of the preferred colors free the page with no error and the first free preset color selected, because the preferences are the colors the player asked for. Instead of: joining with any free color.

Decided: a User who already has a Player in the room keeps the one-tap Continue as NAME, never taken on opening, because the request is about the name and color form, and Continue moves the player to this browser. Instead of: continuing on opening.

Decided: the straight-in join counts toward the join rate limit and writes `user_id`, the player cookie and `host_player_id` as a form join does, because it is the same join. Instead of: a separate count.

Decided: `player_joined` gains an `auto` boolean, and the menu link sends no event, as plain links (Back) send none. Instead of: a new event.

Decided: the name and colors page's intro becomes "With a name and a color, opening a room's link joins you straight in.", because "joining a room takes one tap" is no longer true. Instead of: keeping the old line.

Decided: design-brief 20261210-193-194 leaves the built boards top-landing-p-light, top-join-p-dark, acct-join-p-dark, SettingsMenu, me-settings-theme and me-name-p-dark as drawn, since no ticket after 143 and 165 changed the settings menu, the join page or the name and colors page; the code is the truth for parts the brief does not touch. Instead of: redrawing them from the code first.

Decided: design-brief draws no board for the refused straight-in join, the creator's join page or the name and colors page's new intro: each is a built state with a known error, a removed link or new copy, so the brief describes them and the code is the truth. Instead of: a board each, over the 6-board round.

Decided: design-entry v20 adds the settings menu's Name and colors link under Card colors (Components > Settings menu) and makes the logged-in menu 355px tall on the pages with the account links, changing the v6 menu size and v18's "the settings menu's popover is unchanged", because the Request asks to change name and colors from the settings menu and triage put the link there. Instead of: leaving name and colors on the stats page alone.
