# 129: Delete your account and its stats

Status: deployed
Kind: visual
Blocked by: 134, 144
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: You can delete your account and its stats from your stats page, after a confirm page, and the main screen then says it is done.

## Request

Deferred from 128. Let a logged-in player delete their account and its stats from the stats page

## Spec references

- SPEC Accounts, Deleting an account (the way there, the confirm page, what it deletes, this browser, after, not logged in)
- SPEC Accounts, Screens (Delete account), Stats (What the page shows: Log out, then Delete account), Telemetry
- SPEC Shared: 4. Data Model, Account tables and `Player#user_id`
- SPEC Shared: 5. Routes (`GET /account/delete`, `DELETE /account`)
- SPEC Shared: 10. Cards and visual system, Visual system (the red row)
- SPEC Shared: 17. Telemetry, Custom events (`account_deleted`) and Privacy
- SPEC Shared: 8. Views & UX, Width (the delete account page is a form page)
- DESIGN `docs/design-system.md` v17: Shared: Rules added in v17, Shared: Themes (v6) Notice row; Components > Form page shell (Destructive button, Text link block under a button), Delete account link, Landing notice; Screens > Delete account, Stats, Landing (Notice after deleting); Open questions (the desktop notice's clearance)

## Scope

- Routes: `GET /account/delete` (`accounts#delete`, `delete_account_path`) and `DELETE /account` (`accounts#destroy`), in the controller ticket 145 also uses for `edit` and `update` if it is built first, else a new `AccountsController` that 145 extends
- The confirm page: a form page in the form page shell, as the login steps and the name and colors page use it, with the destructive variant of the shell's primary button
- Deletion: one model method on `User` (or a small object beside it) that, in one transaction, deletes the user, every session, every `game_results` row, every `login_codes` row for its email, and sets `user_id` to nil on every Player that had it. Nothing in any room changes on screen, so the Players are updated without broadcasting
- The controller then clears this browser's session cookie, known-browser cookie and `session[:login]`, tracks `account_deleted` and redirects to `/` with the notice
- The stats page: the Delete account link right under Log out
- The landing: the notice, on phone and desktop, from the flash
- Must not touch: the game logic, broadcasts, `login_failures` and `login_requests`, the login flow, the stats page's layout beyond the link (ticket 144's), the name and colors page (ticket 145's)

## Acceptance criteria

- The stats page shows a **Delete account** link to `/account/delete` right under **Log out**, 14px in the link role, as wide as its text, left-aligned, 44px tall (DESIGN Components > Delete account link)
- `GET /account/delete` logged in renders "Delete your account?", the sub-line "This deletes the account for EMAIL and your stats for good. It can't be undone. Rooms you're playing in carry on, with you as a guest." with the email in weight 600 wrapping anywhere, a **Delete account** button that sends `DELETE /account`, and a **Keep my account** link to `/stats` right under it (DESIGN Screens > Delete account). Not logged in, it redirects to `/login?return_to=/account/delete`
- The Delete account button is filled `red-600` with white display text 22px weight 700, the same in both themes, with the primary button's focus outline (DESIGN Components > Form page shell, Destructive button). It is the one filled button on the page. The page carries the settings menu and the byline footer and fits 375×667 without scrolling
- `DELETE /account` logged in, in one transaction: the `users` row, all its `sessions` (a second browser logged in to it is logged out on its next request), its `game_results`, and the `login_codes` whose email is its email are gone; every Player with its `user_id` now has `user_id` nil and stays in its room with its name, color and score
- `login_failures` and `login_requests` rows for that email are unchanged
- After deleting, this browser's `session_id` and `known_browser` cookies are deleted and `session[:login]` is cleared; the browser lands on `/` (303) whose account line shows the guest line
- The landing then shows "Your account and your stats are deleted." in the Notice panel (panel fill, subtle border, radius 12, 12px 16px padding, 15px weight 500, values text color; never red or green), `role="status"`, no close button. Phone: its own row right under the tagline. Desktop: 448px wide, hanging 16px above the actions card, absolutely positioned so the card and the brand column do not move; if at 1280×800 it does not clear the window's top, it takes the account line's side instead, under the card, before the account line (DESIGN Open questions). Reloading the landing shows no notice
- A room in play with the deleted User's Player plays on: when it ends it writes no `game_results` row for that Player
- `DELETE /account` with no session changes nothing and redirects to `/login`
- `account_deleted` with no properties rides the flash and is sent from the landing; nothing it sends names the account
- A later login with the same email creates a new User with no stats
- The red row of SPEC §10 is already written; no other button turns red

## Verification

`bin/test-all && bundle exec standardrb`

Write first: a model spec for the deletion (rows deleted, Players nulled, login limit rows kept, other users' rows untouched); a request spec for both routes logged in and not (cookies and `session[:login]` cleared, redirects, the tracked event in the flash); a system spec that goes stats, Delete account, the confirm page, Delete account, the landing notice, and that a reload drops it.

## Out of scope

- An emailed code or typed confirmation before deleting (decided against by the owner)
- A rate limit on the delete routes
- Deleting or anonymising Players, Claims or rooms; any soft delete or migration
- Reaching other browsers' known-browser cookies
- The stats page's Back link and 944px box (ticket 144), the name and colors page and its link (ticket 145)
- A notice component for any other message

## Comments

Decided: held for the next design round, over the 6-board round: ticket 128 alone takes nine boards (the login steps, stats, the landing and join page account lines), and 129's delete control sits on 128's stats page, so it is briefed once brief 20261208-128 returns. SPEC has no sentence on account deletion yet, so that round will stop on a spec gap unless triage writes it first. Instead of: briefing 129 with 128 in one round.

Spec written 2026-12-08: SPEC Accounts, Deleting an account (new), with Accounts Screens, Stats and Telemetry, §4 Account tables and `Player#user_id`, §5 routes, §8 Width and Byline footer, §17 Custom events and Privacy, and GLOSSARY Form page to match.

Decided: deleting asks for no code, only a confirm page reached from a Delete account link under Log out on the stats page, by the owner (answer 1), because a logged-in browser is enough for every other account action and all it can lose is a stats record. Instead of: an emailed code to confirm.

Decided: deletion removes the `users` row, all its `sessions` (every browser logged out), its `game_results` and the `login_codes` for its email in one transaction, and sets its Players' `user_id` to nil so a live room plays on with them as a guest and writes no result for them, because the request asks for the account and its stats gone and a room in play must not lose a player. Instead of: deleting the Players too, or keeping anonymous results.

Decided: `login_failures` and `login_requests` rows are kept until the cleanup job deletes them, because they hold digests and no email, and deleting them would reset the login limits for that email. Instead of: deleting them with the account.

Decided: deleting clears this browser's session and known-browser cookies, the latter holding the email, and lands on `/` with "Your account and your stats are deleted."; other browsers' known-browser cookies expire on their own, because the server cannot reach them. Instead of: keeping the known-browser cookie as logout does.

Decided: the routes are `GET /account/delete` (the confirm page, a form page; not logged in goes to `/login?return_to=/account/delete`) and `DELETE /account` (not logged in changes nothing and goes to `/login`), with no rate limit of their own, because only the logged-in browser can act and the session is gone once it has. Instead of: a POST to `/stats` or a limit of its own.

Decided: a `jtTrack` event `account_deleted` with no properties, riding the flash to the landing, because it is a new user action (CLAUDE.md shared conventions) and no event may name an account. Instead of: no event.

Decided: no migration, because deletion only removes rows and nulls `players.user_id`, which is already nullable. Instead of: a soft-delete column.

Decided: Blocked by 134, which builds the stats page this link sits on, and so 130 and 133 before it. Model: fable and Security: yes, because the build deletes sessions and cookies and decides who can delete an account. Instead of: no model or security flag.

Design waits: no design pass covers this ticket yet. Checked `docs/design-system.md` through 435da1e (design-entry 128: v16), which draws the stats page with Log out at its foot but no Delete account link and no confirm page. The next design round needs both: the quieter link under Log out, and the confirm page with its danger button and Keep my account link.

Decided: briefed in 20261209-129-143-144-145 with 143, 144 and 145, the held line removed since brief 20261208-128 has returned, on six boards: the stats page at 1280 and 375, the name and colors page, the delete confirm page, the landing's deleted notice and the SettingsMenu component, with the desktop name and colors and delete pages derived from the form page shell. Instead of: a board per page per width, over the 6-board round.

Decided: the stats boards `acct-stats-p-dark` and `acct-stats-empty-d-light` are left as drawn, not redrawn from the code, because ticket 134 built them as drawn (the view matches DESIGN v16, Screens > Stats) and this brief draws the page anew on new `me-stats-*` boards; the brief says the code is the truth for the built page. Instead of: redrawing them first, which would ask about their `exploring` mark.

Design conflicts with SPEC §10 Visual system, the color table's red row ("wrong claim, timeout, lockout"): the confirm page's Delete account button is filled `red-600` with white text, the one red button in the app. The owner chose on 2026-12-09 to keep it red and add it to the row (answer 1 of the design entry's question), so triage writes the row as "wrong claim, timeout, lockout, and Delete account, the one destructive action".

Design proposes: the landing notice "Your account and your stats are deleted." is `role="status"`, so a screen reader reads it on arrival, has no close button, and shows on that one page load only, as the flash does.

Decided: design entry v17 changes existing rules in `docs/design-system.md` as the request and the brief asked: the Delete account button is a destructive variant of the form page shell's primary button in `red-600` (red's meaning extended, the owner's answer 1, not blue or an outlined red), Log out at the foot of stats is as wide as its text and left-aligned with the 14px Delete account link under it (was a full-width centred block), and a new Notice panel role for news after a redirect, never red or green, because SPEC asks for a quieter Delete account link, a confirm page with a danger button and the landing message. Instead of: asking again for each rule.

Decided: the design conflict settled as the owner answered: SPEC §10's red row now reads "wrong claim, timeout, lockout, and Delete account, the one destructive action", the purple row's "red now only means" and DESIGN's quote of both rows follow, and DESIGN's open question says it is written. Instead of: leaving SPEC and DESIGN apart.

Decided: the design proposal is taken into SPEC Accounts, Deleting an account, After: the notice is `role="status"`, has no close button and shows on that one page load only, as the flash does, because a screen reader should hear the result of the only irreversible action and the flash already lasts one load. Instead of: a dismissible notice that persists.

Decided: deleting also clears `session[:login]` (the email a code step in progress holds), written into SPEC, because the spec's intent is that this browser keeps no trace of the email and logout already clears it. Instead of: leaving it to expire in 10 minutes.

Decided: Blocked by 144 added (134 is deployed), because 144 makes stats the content page and moves Log out to the left-aligned text-width foot that the Delete account link sits under; the controller is shared with 145 in either order. Instead of: building 129 on the 448px stats page and restyling Log out here.

Decided: Players are nulled without broadcasting, because no game screen shows anything of accounts. Instead of: saving each Player through callbacks, which would redraw every screen in its room.

Deferred: A room must always be able to end, even when a player's account was deleted while the room was in play. A join, a Continue as NAME or a login claim from another browser that read the account just before the deletion committed can still write a Player with the deleted account's user_id (players.user_id has no foreign key), and when that room ends GameResult.write_for's create! breaks the game_results to users foreign key, so the end-of-game update fails. Make every place that writes a result for a Player (GameResult.write_for, at room end and at login claim) skip Players whose User no longer exists, and every place that sets a Player's user_id (join, Continue, Player.claim_for) do so only for a User that still exists, so no room's end depends on an account outliving it. Filed as 148.

Deferred (minor): The landing's deleted-account notice sits in the actions section's 24px gap on phones; DESIGN v17 Screens > Landing draws it with the column's 20px gap under the tagline. Match the design's gap, or correct the design to the built 24px. Filed as 149.
