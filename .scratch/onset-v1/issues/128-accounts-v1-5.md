# 128: Accounts v1.5: email code login, claim profile and stats

Status: split
Kind: visual
Blocked by:
Priority: normal
Feature: Accounts
Model:
Security: yes
Effort:
Changelog:
Split: yes

## Request

Build Accounts v1.5 now (SPEC §14 Accounts), with login by an emailed code instead of the outline's magic links.

Filed from jt-playbook handoff 0c24b7; the owner's decisions, 2026-12-08:

Login is by an emailed 6-digit code, per jt-playbook AUTH.md: the guess limit across codes, known-browser counts, per-IP limits, and signed-in codes per account. No Google sign-in.

The same email also carries a login link (AUTH.md "Login link beside the code", decided for every app; onset is the first to build it): single-use, with a digest-only token, expiring with the code. A GET shows a "Log in" button page, and sign-in happens only on the POST. Exempt from the wrong-code waits. The build gets a security review.

This replaces the §14 outline's magic links, passwordless gem and Resend. Keep "no auth gem" (docs/future-direction.md). Update §14 and docs/future-direction.md to match.

Keep the rest of §14: Player stays the in-game identity and game logic doesn't change. A "Claim profile" flow: an authenticated User joining a game finds or creates its Player and sets user_id; earlier guest Players can be claimed through a matching session cookie. Stats over Claim: sets found, win rate and fastest claim.

Mail follows jt-playbook MAIL.md "New app": MAIL_FROM in config/deploy.yml; the Keychain items, which the owner creates by hand (say when they are needed, never print values); a dmarc check after the first deploy.

Expected to split; the claim and stats screens likely go through the design pass.

## Comments

Design gap: SPEC has only the §14 Accounts (v1.5) outline (four lines, still magic links and Resend), so no screen this ticket needs can be briefed yet. AUTH.md settles code length, the waits, the known-browser cookie, the per-IP limits and the login link's behaviour, but not what any screen shows. The split the request expects should come first, so each screen's ticket carries its own spec. Questions, by screen: (1) Way in: where does "Log in" appear (landing actions card, the settings menu, the join page, the byline line, elsewhere), and on which pages does a signed-in player see they are signed in, as whom, and how they log out? (2) Email step: its URL and page type (a content page at the 672px reading width?), the field's validation errors (blank, malformed), and what the page says when the per-email (3 codes per 10 minutes) or per-IP (10 codes per 10 minutes) limit refuses a code; does a first login with a new email create the User silently, or is there a sign-up step (a display name, a confirm)? (3) Code step: what it shows (the email it went to, a way to change it, a resend and its cooldown), the wrong-code error, the wait message during the 1, 5, 30 and 60 minute waits (a time left, a countdown?), an expired code, and where a successful login lands (back to the page the player came from, the landing, the stats page)? (4) Login link page: its copy around the "Log in" button, and what an expired, used or replaced link shows; does the link page say which email it logs in? (5) The email itself: subject, body copy and whether it gets a designed look (the byline footer rule says emails have none). (6) Claim profile: is there any UI at all, or is it silent? When a signed-in User joins a game, is the join page changed (name or color prefilled from the User or their last Player)? For the retroactive claim through a matching cookie: which Players qualify (only the one in this browser's `player_token` cookie, or every guest Player with this browser's session), does it happen at login without asking, and is the player told? (7) Stats: its URL, who can see it (only its owner, or a public profile page), and exact definitions: "sets found" (correct claims, all games or finished only?), "win rate" (games won over games finished; does a tie count as a win; do games with bots, First to 5 and Hide scores rooms count?), "fastest claim" (from what moment to what: board dealt to Submit, SET! to Submit?); what a User with no finished games sees; any per-game history list; and how it is reached (from where, a link on Game over?). (8) Session: how long a login lasts (AUTH.md leaves it open; dishapp uses 1 year rolling). (9) Telemetry: which new actions get `jtTrack` events (§17).

Gap settled 2026-12-08: SPEC Accounts (Login, Codes and limits, Screens, The email, Where an account shows, Claim profile, Stats, Mail, Telemetry), with §1, §4 (Game `started_at`, Player `user_id`, Account tables), §5, §8 (Width, Landing, Join page, Byline footer, Settings menu), §10 Themes, §12, §13, §14 and §17 to match. Owner's answers: session lifetime 1 year from last use (option 1); stats kept as a per-game result row written when a room ends (option 3).

Decided: a login lasts 1 year from last use, by the owner (answer 1), because it matches dishapp and the known-browser cookie. Instead of: 30 days.

Decided: stats are a `game_results` row per logged-in player, written when the room ends, by the owner (answer 3), because rooms and their claims are deleted a day after their last action. Instead of: keeping rooms that had a logged-in player.

Decided: additive schema only. New tables `users` (email_address, last_player_name), `sessions` (user_id, ip_address, user_agent), `login_codes` (email_address, code_digest, link_token_digest, return_to, tries, expires_at, used_at, replaced_at), `login_failures` (key_digest, failed_count, last_failed_at) and `game_results` (user_id, mode, hide_scores, deck_levels, player_count, bot_count, sets_found, won, tied, fastest_claim_ms, finished_at); new column `games.started_at`; new unique index `players (game_id, user_id)` where user_id is not null; because each is a new table, column or index, with nothing dropped or backfilled. Instead of: stats read from rooms kept alive.

Decided: codes, limits, waits and the known-browser cookie as AUTH.md and dishapp (10-minute codes, 5 tries, one failure message, "Try again in N minutes", the same message for any email), the standard (AUTH.md, Login code length, Guess limit across codes, Lockout by someone who knows the email, Limits per IP address, Login link beside the code). Instead of: onset numbers of its own.

Decided: no sign-up step; a first login creates the User silently with only an email, because the request names no profile fields and the Player keeps the name per room. Instead of: a display-name step.

Decided: login screens are form pages at 448px (LAYOUT.md form class): /login, /login/code, /login/link/:token, plus /stats, because they are short single-task forms. Instead of: the 944px content box.

Decided: no resend button; "Use a different email" returns to the email step with the email filled in, where a new code runs under the same limits, because it is dishapp's pattern and needs no cooldown UI. Instead of: a resend button with a countdown.

Decided: the login link page shows "as EMAIL" above Log in, with one message for an expired, used, replaced or unknown link, because whoever holds the link already has the email, and one message reveals nothing about which case it was. Instead of: a page with no email, or a message per case.

Decided: after login the browser goes back to a validated return path (default /), stored with the code so the link returns there too. Instead of: always the landing or the stats page.

Decided: the email is plain text, its subject "123456 is your Onset login code", with no design pass, because the byline rule gives emails no look of their own and the code then shows in the notification. Instead of: a designed HTML email.

Decided: "Log in" lives in an account line under the landing's actions card and under Join on the join page; the logged-in line there shows the email, Your stats and Log out; game screens and How to play show nothing of accounts, because the game screens' fit rules leave no room and nothing in play needs it. Instead of: an entry in the settings menu or on the game screens.

Decided: claim profile is silent. At login, only the guest Player in this browser's player_token cookie is claimed (rooms vanish after a day, so no earlier one exists). A logged-in join prefills the last name. A User who already has a Player in the room gets "Continue as NAME" from any browser, in any status. One account is one player per room. Because §14 says find-or-create, and a browser holds one player cookie. Instead of: a prompt at login, or one Player per browser only.

Decided: stats definitions. Sets found counts correct claims. A win is being the sole winner, so a tie for first is not one. Fastest claim runs from SET! to a correct Set judged, shown in seconds to one decimal. Every finished room counts, bots, Hide scores, First to 5 and Deck levels included, and the rows keep those as columns so a later filter loses nothing. Because these are the plain readings of §14's three stats. Instead of: excluding rooms with bots, or counting a tie as a win.

Decided: stats are seen only by their owner at /stats, reached from the landing's account line, with no per-game list and no link on Game over, because the request names three numbers and no public profile. Instead of: a public profile page or a game history list.

Decided: telemetry events login_code_requested, logged_in (method code or link, new_account) and logged_out, all riding the flash, with no identify and no email or user id in any event, because they are the new user actions and accounts must not reach PostHog. Instead of: a stats_opened event (the pageview covers it) or identifying users.

Decided: /login/link/:token is declared in redact_paths, because its path carries a secret (CLAUDE.md shared conventions). Instead of: relying on the token being single-use.

Deferred: Let a logged-in player delete their account and its stats from the stats page. Filed as 129.

Decided: deleting an account is left out of this ticket and filed as its own request, because the request does not ask for it and it touches every account table. Instead of: building it here.

Decided: the join page boards (`Join`, `JoinTh`, `l-join-*`) are left as drawn, not redrawn from the code, because what changed since (tickets 46, 54, 90) is the v7 colors the design system already gives and server logic, apart from the account line and Continue this brief adds; the brief says the code is the truth for the rest. Instead of: redrawing them first.

Decided: the landing boards are left as drawn, the new account boards starting from `deck-landing-d-light` and `deck-landing-p-dark`, which match the code as built since tickets 109 and 110; the account line sits under the actions card, outside what changed. Instead of: redrawing the landing boards first.

Design proposes: a way back from every form page (the login steps, the login link page, stats): the "Onset" wordmark at the left of a nav row at the top of the box, a link to `/`, as How to play's nav row has the wordmark, and no "← Back" link, because the page that sent the player there varies (the landing, the join page, the stats redirect) and the return address already covers finishing the task.

Design proposes: the field labels "Email" on the email step and "Login code" on the code step, "Login code" being the glossary term.

Design proposes: Fastest claim, for an account with finished games but no correct Set yet, reads "None yet" in place of a time, so it never reads as one.

Design proposes: a wait on the code step ("Try again in N minutes") keeps the typed code in the field, as a failed code does, so the player can press Log in again once the wait ends. SPEC says only that a failed code keeps it.

Design proposes: the email form takes `novalidate`, so a malformed email shows "That doesn't look like an email." under the field instead of the browser's own bubble.

Design proposes: the code field does not submit on its sixth digit; the player presses Log in, so a mistyped code can be fixed first.

Decided: design entry v16 changes existing rules in `docs/design-system.md` as the brief asked: the phone landing no longer fits the first screen (v14 gave 660px of 667px; with the account line it is 724px for a guest and 744px logged in, the page grows and the footer follows), Screens > Settings button placement gains the form pages' place in the nav row, the v15 link rule extends to Log out as a button drawn in the link role, and Components > layouts/_byline_footer and Settings button name the form pages, because the brief asked for the account line under the actions card and allowed the phone landing to grow (SPEC §8 Byline footer, Where). Instead of: asking before changing them.

Design checked: design entry v16 (435da1e, design-entry 128), committed after this ticket was filed, covers every screen it needs: the form page shell, the email and code steps, the login link page, stats, and the landing and join page account lines with Continue as NAME. Gate 2 passes.

Decided: the six Design proposes are taken as drawn and written into SPEC Accounts (Screens, Stats): the "Onset" wordmark in each form page's nav row links to `/` with no Back link, the labels "Email" and "Login code", "None yet" for Fastest claim with no correct Set, a wait keeps the typed code, the email form takes `novalidate`, and the code field never submits itself on the sixth digit, because each fills a gap SPEC left open without changing what it says, and the wordmark link matches How to play. Instead of: a Back link, or the browser's own email bubble.

Decided: the login link's Log in counts toward the per-IP try limit while staying exempt from the wrong-code waits, written into SPEC Accounts, Codes and limits, because §5 Rate limits already lists `POST /login/link/:token` under the login limits and a script trying tokens should be bounded. Instead of: exempting the link from every limit.

Decided: §17's note that `Game` has no `started_at` column now names `Game#started_at` and says the `duration_seconds` event does not read it yet, because §4 adds that column for stats and the old sentence contradicted it. Instead of: leaving the stale sentence.

Decided: the request's split is five tickets, in build order: log in with an emailed code, with the per-email limits (the email and code steps, the email, sessions, log out, the landing account line, mail); known browsers and the per-IP limits; the login link; claim profile on the join page and at login; and stats. Each runs end to end on its own, and the per-email guess limit comes with the first, so no deployable state lets a code be guessed without waits. Instead of: one ticket, or the login and its limits apart.

Decided: the security review the request asks for is an acceptance criterion of the login link's ticket (the `security-review` skill on its diff, findings fixed or filed), and every child carries `Security: yes`, so the owner reviews each before it builds. Instead of: leaving the review to the deploy's review alone.

Decided: additive schema, one more table: `login_requests` (key_digest, kind, created_at, index on key_digest, kind and created_at), one row per code sent or tried, keyed by email, email and known browser, or IP, written into SPEC §4 Account tables, §5 Rate limits and §12, because the per-email, known-browser and per-IP 10-minute counts need a store that cannot fail open, as dishapp keeps them. Instead of: counts in the cache store, which fails open.

Split into 130, 131, 132, 133, 134.
