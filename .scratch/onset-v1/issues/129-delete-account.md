# 129: Delete your account and its stats

Status: needs-triage
Kind: visual
Blocked by: 134
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog:

## Request

Deferred from 128. Let a logged-in player delete their account and its stats from the stats page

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
