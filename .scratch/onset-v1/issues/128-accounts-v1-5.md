# 128: Accounts v1.5: email code login, claim profile and stats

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
