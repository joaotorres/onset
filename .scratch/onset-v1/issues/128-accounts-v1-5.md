# 128: Accounts v1.5: email code login, claim profile and stats

Status: needs-triage
Kind: visual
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
