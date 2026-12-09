# 131: Known browsers and per-IP login limits

Status: deployed
Kind: visual
Blocked by: 130
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: Your own browser keeps logging in even when strangers type wrong codes for your email. Each IP address is limited to 10 codes sent and 30 code tries in 10 minutes.

## Request

Split from 128. A browser that has logged in as an email keeps its own login counts for that email, so a stranger's wrong codes never hold up the owner's own browsers, and login codes are limited per IP address.

## Spec references

- SPEC Accounts, Login (The known-browser cookie), Codes and limits (Per email, the known browser's own counts; Per IP address; Over a limit)
- SPEC Shared: 4. Data Model, Account tables (`login_requests`, `login_failures`)
- SPEC Shared: 5. Routes, Rate limits (Login)
- SPEC Shared: 17. Telemetry, Privacy (the login cookies)
- `docs/design-system.md` v16: Components > Email field and Login code field (the wait message)
- jt-playbook `AUTH.md` (Lockout by someone who knows the email, Limits per IP address); dishapp's known-browser cookie and `Login` per-IP counts as a reference build

## Scope

- The known-browser cookie: encrypted, httponly, SameSite Lax, holding the email and a random browser id; lasts 1 year from last use; set at every login, renewed on each page a logged-in browser loads (set on the next page for a browser already logged in before this build), kept at logout
- A request from a known browser for its own email counts its codes sent and its failures under keys of its own (email and browser id), at the same numbers as the per-email counts; only its own requests add to them, and strangers' requests never do
- Per IP address, for every browser: 10 codes sent and 30 code tries in 10 minutes, in `login_requests`. Over either, the same "Try again in N minutes" as 130: on the email step for codes sent, on the code step for tries, the email or code kept
- No schema change: `login_requests` and `login_failures` from 130 hold the new keys
- Must not touch: the screens' words or look, the game

## Acceptance criteria

- A login sets the known-browser cookie (encrypted, httponly, SameSite Lax); logout keeps it; a logged-in page load renews it for a year
- With the email's shared count in a wait after 13 wrong codes from other browsers, a known browser for that email still gets a code and logs in with the right code
- A known browser's own wrong codes start its own waits at the same numbers, without adding to the shared count; a known browser for another email gets no benefit
- An eleventh code sent from one IP inside 10 minutes, across any emails, is refused on the email step with "Try again in N minutes"
- A thirty-first code try from one IP inside 10 minutes is refused on the code step with the wait, not checked and not counted against the code
- The wait reads the same whether the email has a User or not

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a model spec for the known browser's separate counts and the per-IP counts, a request spec for the cookie's flags and its lifetime across login and logout.

## Out of scope

- The login link (the login link ticket), and how its Log in counts per IP
- Codes for signed-in actions (Onset has none)
- Any new screen or message

## Comments

Design: v16 (design-entry 128, 435da1e); this ticket adds no screen, only the wait message 130 already draws.

Security: a known browser's code login also clears the email's shared failure count, since a right code proves the inbox. Decided: a known browser's right code clears the email's shared failures as well as its own, because only the inbox's owner can get a right code. Instead of: clearing its own count only, which would leave the owner's other browsers waiting after a stranger's guesses.

Decided: every code try that is checked counts toward the per-IP 30, a right code's included, because "30 code tries" and the login link's Log in counts the same way (SPEC, Codes and limits). Instead of: counting only wrong tries.
