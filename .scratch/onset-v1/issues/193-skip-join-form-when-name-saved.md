# 193: Skip the join form for a logged in player with a saved name and colors

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: Logged in with a saved name and a preferred color, opening a room's link joins you straight in, and the settings menu has a Name and colors link to change them.

## Request

Once a logged in player has already picked a name and color preference, can we skip the screen where you would enter the name and the color and hit "Join"? Instead it should go straight to the next screen and also allow the user to change name and color settings on the "Settings" menu.

## Spec references

- SPEC, Accounts > Joining straight in (the whole section)
- SPEC, Accounts > Where an account shows (Join page, Settings menu bullets)
- SPEC, Accounts > Name and colors (The page: the new sub-line; Changing them later)
- SPEC, 8. Join page (the creator who joins straight in; the logged-in paragraph)
- SPEC, 8. Settings menu (Name and colors bullet)
- SPEC, §5 Routes (the join page GET row) and §5 Rate limits (Joining)
- SPEC, §17 Custom events (`player_joined` `auto`; `game_created` sent from the player screen on a straight-in join)
- GLOSSARY: Preferred colors, Settings menu
- DESIGN v20: Shared: Rules added in v20 (the settings menu bullet); Components > Settings menu (Name and colors link); Screens > Name and colors (sub-line); board `auto-menu-p-dark`

## Scope

- The join page's GET (`PlayersController#join`): for a logged-in User with `last_player_name` present and `preferred_colors` not empty, no Player of theirs in the room, and a request that is not a prefetch (`Sec-Purpose` or `X-Sec-Purpose` containing `prefetch`), make the same join `POST /games/:code/players` makes, with the account's name and the first of its preferred colors still free (the existing `preferred_free_color`), then redirect to the player screen. Share one join path with `create` rather than a second copy: the same validations and unique-index race handling, `user_id`, `last_player_name` write-back, `host_player_id` for the host browser, the `player_token` cookie
- Refused straight-in joins render the join page as SPEC, Joining straight in, says: name taken (name error under Your name), room full (the existing full state), game started ("This game has already started." in the red base box), no preferred color free in a room with free colors (no error, first free preset color selected). The rate limit: the GET counts toward the same per-IP join count as `create` and `continue` only when it attempts a straight-in join; over the limit it joins nothing and renders the join page with `RATE_LIMIT_MESSAGE`
- Telemetry: `player_joined` carries `auto` (true from the GET, false from `create`). The creator's `game_created`, riding the flash from `GamesController#create`, must still reach the player screen after the second redirect
- The settings menu partial (`layouts/_settings`): for a logged-in browser, under Card colors, the divider and the **Name and colors** link to `/account/edit?return_to=<the page's own GET address>`, as DESIGN v20 Components > Settings menu draws it. Shown on the landing, How to play, the join page, the stats page and the delete account page; not on the name and colors page, the big screen, the player screen, the login pages, nor for a guest
- Every Onset link to the join page (the big screen's **Join from this computer →**) carries `data-turbo-prefetch="false"`
- The name and colors page's sub-line becomes "With a name and a color, opening a room's link joins you straight in."
- Existing specs that open the join page logged in with a name and preferred colors and expect the form are updated to the new behaviour, not deleted
- Must not touch: the form `POST` behaviour for guests and Users without both a name and a preferred color, Continue as NAME, the landing form, the game screens' menu

## Acceptance criteria

- A logged-in User with a name and preferred colors opening `/games/:code/players/join` of a waiting room with their first preferred color free gets a redirect to the player screen; a Player exists with that name, that color and their `user_id`, the browser holds its `player_token`
- With their first preferred color taken and the second free, the Player gets the second
- The creator after **Start a game** (logged in, with a name and preferred colors) lands on the player screen with their Player as `host_player_id`, and the page there sends both `game_created` and `player_joined` with `auto: true` and `is_creator: true`
- A form join sends `player_joined` with `auto: false`
- A User with a name but no preferred colors, or preferred colors but no name, gets the prefilled form and no Player is created
- A User who already has a Player in the room gets **Continue as NAME**, and no second Player is created
- A request with `Sec-Purpose: prefetch` or `X-Sec-Purpose: prefetch` gets the join page and creates no Player
- A guest gets the form as before
- Refused straight-in: a name already in the room shows the name error under Your name; a full room shows "This room is full" with Join disabled; a started game shows "This game has already started." in the red box; none of the preferred colors free shows the page with no error and the first free preset color selected; none creates a Player
- After 20 join attempts from one IP in a minute (form POSTs, Continue and straight-in GETs together), a straight-in GET creates no Player and shows "Too many join attempts. Try again in a minute."; a GET that shows the form without attempting a join does not count
- Logged in, the settings menu on the landing, How to play, the join page, the stats page and the delete account page has a **Name and colors** link whose `href` is `/account/edit?return_to=` the page's own GET address; it is absent on the name and colors page, the big screen and the player screen, and for a guest
- From the join page, pressing **Name and colors**, saving a new name, lands back on the join page and joins straight in under the new name
- The big screen's **Join from this computer →** has `data-turbo-prefetch="false"`
- The name and colors page reads "With a name and a color, opening a room's link joins you straight in."
- Every spec file stays under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Write first: request specs for the straight-in GET (join, second preferred color, name-only and colors-only, existing Player, prefetch headers, each refusal, rate limit counting, `auto` on both paths, the creator's `game_created` and `player_joined` on the player screen), in a new file under `spec/requests/players/`; a request spec for the settings menu link's presence and `href` per page and per login state; one system spec for the round trip join page, Name and colors, Save, joined straight in.

## Out of scope

- `/games/:code/players/new`, which no page links to: it stays the form
- A per-room name or color override, a "Change" link on the player screen, or renaming a Player already in a room from the name and colors page
- The settings menu link on the game screens
- Any change to the bot color rules of ticket 194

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

Decided: gate 2 passes on design-entry v20 (6b03ed6), which covers the settings menu link and the new sub-line and leaves the join page unchanged; no Design proposes, conflicts or question on this ticket. Instead of: waiting for another design pass.

Decided: SPEC §17's `game_created` row now says it is sent from the creator's player screen, with `player_joined`, when they join straight in, because the second redirect moves it there. Instead of: leaving the row naming only the join page.

Decided: a straight-in GET counts toward the join rate limit only when it attempts a join, and over the limit renders the join page with the wait as a refused form join does; a GET that only shows the form counts nothing, because SPEC §5 counts "the join page's GET when it joins straight in". Instead of: counting every join page GET.

Decided: every Onset link to the join page carries `data-turbo-prefetch="false"`, because Turbo reuses a hover's prefetched response on the click, and the prefetch joins nothing, so the click would show the form. Instead of: relying on the prefetch headers alone.

Decided: `/games/:code/players/new`, unlinked and not in SPEC §5, stays the form, because SPEC names only `/players/join` for joining straight in. Instead of: straight-in there too.

Decided: Model fable and Security yes, because the build issues the `player_token` cookie and creates a Player under the logged-in account on a GET any website can send. Instead of: the default model with no security review.

Decided: build 193 counts a straight-in GET toward the join rate limit whenever the User qualifies (name, a preferred color, no Player in the room, not a prefetch), also when the room is full, started or has none of their colors free, because each is an attempt the page answers with a refusal. Instead of: counting only the GETs that reach the save.

Decided: build 193 answers a straight-in join refused for its name or a started game with 422 and the join page, as a refused form join does, and the page with no preferred color free or a full room with 200, because nothing was tried there. Instead of: 200 for every refusal.

Decided: build 193 found no advisor in the session, so the Security: yes change had no second read before the commit: the GET joins only with the session cookie (SameSite Lax, so a top-level visit from another site joins, as the owner chose, and an embedded request does not), and the return address in the menu link is built by the server. Instead of: parking for a review.

Deferred (minor): Move the `take(*hexes)` spec helper, now copied in both `spec/requests/players/straight_in_spec.rb` and `spec/requests/players/preferred_colors_spec.rb`, into one shared context under `spec/support/` that both include (CLAUDE.md, Testing); and make GLOSSARY's Settings menu entry say the Name and colors link shows on the pages that carry the account links except the name and colors page, as SPEC §8 Settings menu and the code do. From quick review 20261210-183841. Filed as 200.
